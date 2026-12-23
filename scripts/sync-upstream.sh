#!/usr/bin/env bash
# 把自定义 UI 分支同步到官方 DBX 的新版本 tag 上（rebase 方式）。
#
# 用法：
#   scripts/sync-upstream.sh                # 自动取官方最新 vX.Y.Z tag
#   scripts/sync-upstream.sh v0.6.84        # 指定官方 tag
#   SKIP_BUILD=1 scripts/sync-upstream.sh   # 只 rebase 不跑构建
#
# 流程：
#   1. 检查工作区干净
#   2. 拉取 upstream (t8y2/dbx) 的 tags
#   3. 为当前 UI 分支打一个 backup/<branch>-before-<tag>-<时间> 备份分支
#   4. 将 UI 分支 rebase 到目标 tag
#   5. 将版本号同步为目标 tag 的版本（官方 tag 内版本文件可能滞后，以 tag 号为准）
#   6. 安装依赖并构建校验（可 SKIP_BUILD=1 跳过）
#   7. 提示后续 push / 打 release tag 命令
#
# 冲突处理：
#   rebase 冲突时 --ours 是官方新代码，--theirs 是你的 UI 提交。
#   常见冲突文件：
#     apps/desktop/src/components/layout/WelcomeScreen.vue  取官方新版，保留末尾 <WorkbenchHome v-else .../> 挂载点
#     apps/desktop/src/components/layout/AppToolbar.vue     取官方新版，把品牌行/侧栏开关/文字标签改动重新套回
#     apps/desktop/src/App.vue                              保留历史面板最大化与品牌行传参 2 处改动
#   解决后：git add <file> && git rebase --continue
#   放弃：  git rebase --abort 并 git checkout <backup 分支>

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

UPSTREAM_URL="${UPSTREAM_URL:-https://github.com/t8y2/dbx.git}"
UI_BRANCH="${UI_BRANCH:-feature/workbench-shell-redesign}"
TARGET_TAG="${1:-}"

log()  { printf '\033[36m[sync-upstream]\033[0m %s\n' "$*"; }
fail() { printf '\033[31m[sync-upstream]\033[0m %s\n' "$*" >&2; exit 1; }

# 1. 工作区必须干净（忽略未跟踪文件）
if [ -n "$(git status --porcelain --untracked-files=no)" ]; then
  fail "工作区有未提交改动，请先提交或暂存（git stash）后再同步。"
fi

# 2. upstream remote + tags
if ! git remote get-url upstream >/dev/null 2>&1; then
  log "添加 upstream remote: $UPSTREAM_URL"
  git remote add upstream "$UPSTREAM_URL"
fi
log "拉取 upstream tags ..."
git fetch upstream --tags --force --prune

# 3. 选目标 tag
if [ -z "$TARGET_TAG" ]; then
  TARGET_TAG="$(git tag -l 'v*' | grep -E '^v[0-9]+\.[0-9]+\.[0-9]+$' | sort -V | tail -n 1 || true)"
  [ -n "$TARGET_TAG" ] || fail "未找到官方版本 tag（vX.Y.Z），请手动传入，例如：$0 v0.6.84"
fi
git rev-parse -q --verify "refs/tags/${TARGET_TAG}^{commit}" >/dev/null 2>&1 || fail "tag 不存在：$TARGET_TAG（请确认 git fetch upstream --tags 成功）"
log "目标官方版本：$TARGET_TAG"

# 4. 切到 UI 分支并建备份
if ! git show-ref --verify --quiet "refs/heads/$UI_BRANCH"; then
  if git show-ref --verify --quiet "refs/remotes/origin/$UI_BRANCH"; then
    git checkout -b "$UI_BRANCH" "origin/$UI_BRANCH"
  else
    fail "本地不存在分支 $UI_BRANCH，请通过 UI_BRANCH=xxx 指定或先创建。"
  fi
else
  git checkout "$UI_BRANCH"
fi

STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_BRANCH="backup/$(printf '%s' "$UI_BRANCH" | tr '/' '-')-before-${TARGET_TAG}-${STAMP}"
git branch "$BACKUP_BRANCH"
log "已创建备份分支：$BACKUP_BRANCH"

# 5. rebase
log "开始 rebase：$UI_BRANCH -> $TARGET_TAG"
if ! git rebase "$TARGET_TAG"; then
  cat >&2 <<EOF

[sync-upstream] rebase 出现冲突，已暂停。
  当前状态：位于 rebase 中（HEAD 处于 $TARGET_TAG 的基底上）
  冲突提示：--ours = 官方新代码，--theirs = 你的 UI 提交
  解决冲突后： git add <files> && git rebase --continue
  放弃本次同步： git rebase --abort && git checkout $UI_BRANCH
  备份分支（同步前）： $BACKUP_BRANCH
EOF
  exit 1
fi

log "rebase 完成，当前提交："
git --no-pager log --oneline "${TARGET_TAG}..HEAD"

# 5. 版本号跟随目标 tag（官方 tag 内 package.json/tauri.conf.json/Cargo.toml 可能滞后，
#    例如 v0.6.84 里仍写 0.6.83；以 tag 号为准，保证每次同步主版本编译时版本号自动增加）
VERSION="${TARGET_TAG#v}"
sync_version_file() {
  local file="$1" pattern="$2"
  [ -f "$file" ] || return 0
  VERSION="$VERSION" python3 - "$file" "$pattern" <<'PY'
import os, re, sys
path, pattern = sys.argv[1], sys.argv[2]
version = os.environ["VERSION"]
s = open(path, encoding="utf-8").read()
n, c = re.subn(pattern, lambda m: m.group(1) + version + m.group(2), s, count=1, flags=re.M)
if c:
    open(path, "w", encoding="utf-8").write(n)
PY
}
sync_version_file package.json '("version":\s*")[0-9]+\.[0-9]+\.[0-9]+(")' || true
sync_version_file src-tauri/tauri.conf.json '("version":\s*")[0-9]+\.[0-9]+\.[0-9]+(")' || true
sync_version_file src-tauri/Cargo.toml '(^version\s*=\s*")[0-9]+\.[0-9]+\.[0-9]+(")' || true
if [ -n "$(git status --porcelain --untracked-files=no)" ]; then
  git add package.json src-tauri/tauri.conf.json src-tauri/Cargo.toml
  git commit -m "chore: sync version to ${VERSION} (from ${TARGET_TAG})"
  log "版本号已同步为 ${VERSION}（跟随 ${TARGET_TAG}）"
else
  log "版本号已是 ${VERSION}，无需改动"
fi

# 6. 安装依赖 + 构建校验
if [ "${SKIP_BUILD:-0}" != "1" ]; then
  if command -v pnpm >/dev/null 2>&1; then
    log "pnpm install --frozen-lockfile ..."
    pnpm install --frozen-lockfile
    log "pnpm build ..."
    pnpm build
  else
    log "未找到 pnpm，跳过 install/build（可手动执行 pnpm install && pnpm build）"
  fi
fi

cat <<EOF

[sync-upstream] 同步完成：$UI_BRANCH 已基于 $TARGET_TAG。
下一步（确认无误后）：
  git push --force-with-lease origin $UI_BRANCH
  git tag v${VERSION}-workbench-redesign
  git push origin v${VERSION}-workbench-redesign
  pnpm tauri build   # 按需重新打包 macOS / Linux / Windows
如回滚：
  git reset --hard $BACKUP_BRANCH
（可选）同步后删除备份分支： git branch -D $BACKUP_BRANCH
EOF