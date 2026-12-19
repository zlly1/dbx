<script setup lang="ts">
import { computed } from "vue";
import { useI18n } from "vue-i18n";
import { ArrowRight, ChevronRight, Code2, Database, DatabaseZap, Download, FilePlus2, History, Layers, LayoutGrid, Plus, Search, Settings2, ShieldCheck, Sparkles, Table2, Zap } from "@lucide/vue";
import DatabaseIcon from "@/components/icons/DatabaseIcon.vue";
import AppLogo from "@/components/icons/AppLogo.vue";
import LightDropdown from "@/components/ui/LightDropdown.vue";
import TruncatedTextTooltip from "@/components/ui/TruncatedTextTooltip.vue";
import { connectionDriverLabel, connectionIconType, connectionRedactedNameLabel, connectionRedactedOptionSubtitle } from "@/lib/connection/connectionPresentation";
import { displayAppVersion } from "@/lib/app/promotedBuild";
import type { WelcomePageMode } from "@/stores/settingsStore";
import type { ConnectionConfig } from "@/types/database";

export interface WelcomeSavedSqlHistoryItem {
  id: string;
  name: string;
  connectionName: string;
  database?: string;
  folderName?: string;
  openCount?: number;
}

defineProps<{
  connectionStats: { total: number; connected: number; types: number };
  recentConnections: ConnectionConfig[];
  savedSqlHistoryItems: WelcomeSavedSqlHistoryItem[];
  welcomePageMode: WelcomePageMode;
  appVersion: string;
  canNewQuery: boolean;
}>();

const emit = defineEmits<{
  "open-connection-query": [connectionId: string];
  "open-saved-sql": [fileId: string];
  "new-connection": [];
  "new-query": [];
  "show-history": [];
  "import-config": [source: ImportSource];
  "open-github": [];
  "open-mcp-guide": [];
  "open-website": [];
  "open-settings": [];
}>();

type ImportSource = "dbx" | "navicat" | "dbeaver" | "datagrip" | "sqlark" | "rdm" | "another-redis";

const { t } = useI18n();

const importSourceItems = computed(() => [
  { value: "dbx", label: t("sidebar.importDbx") },
  { value: "navicat", label: t("sidebar.importNavicat") },
  { value: "dbeaver", label: t("sidebar.importDbeaver") },
  { value: "datagrip", label: t("sidebar.importDatagrip") },
  { value: "sqlark", label: t("sidebar.importSqlark"), tooltip: "SQLark" },
  { value: "rdm", label: t("sidebar.importRdm"), tooltip: "RedisDesktopManager" },
  { value: "another-redis", label: t("sidebar.importAnotherRedis"), tooltip: "Another Redis Desktop Manager" },
]);

function selectImportSource(source: string) {
  emit("import-config", source as ImportSource);
}

function welcomeConnectionSubtitle(connection: ConnectionConfig): string {
  return connectionRedactedOptionSubtitle(connection) || connectionDriverLabel(connection);
}
</script>

<template>
  <div
    data-welcome-screen
    class="min-w-0 flex-1 overflow-x-hidden bg-background"
    :class="welcomePageMode === 'workspace' ? 'flex min-h-0 flex-col overflow-hidden' : 'overflow-y-auto'"
  >
    <div v-if="welcomePageMode !== 'workspace'" class="welcome-intro-shell flex min-h-full w-full min-w-0 flex-col @container">
      <div class="welcome-intro mx-auto flex w-full min-w-0 max-w-5xl flex-1 flex-col justify-center px-4 py-8 @3xs:px-6 @2xl:px-8 @2xl:py-10">
        <div class="welcome-intro-hero relative overflow-hidden rounded-2xl border px-4 py-7 @3xs:px-5 @2xl:px-10 @2xl:py-12 @4xl:py-14">
          <div class="welcome-intro-glow pointer-events-none absolute -right-24 -top-24 h-64 w-64 rounded-full bg-primary/15 blur-3xl" />
          <div class="relative max-w-2xl">
            <div class="flex flex-col items-start gap-2 @3xs:flex-row @3xs:items-center @3xs:gap-3">
              <div class="flex h-11 w-11 shrink-0 items-center justify-center rounded-xl border bg-background/80 p-0.5 shadow-sm"><AppLogo class="h-full w-full object-contain" /></div>
              <div class="text-[10px] font-medium uppercase tracking-[0.16em] text-muted-foreground @2xl:text-xs @2xl:tracking-[0.24em]">{{ t("welcome.introEyebrow") }}</div>
            </div>
            <h1 class="mt-5 text-xl font-semibold tracking-tight @3xs:mt-6 @2xl:text-3xl @4xl:text-4xl">{{ t("welcome.introTitle") }}</h1>
            <p class="mt-3 max-w-xl text-xs leading-5 text-muted-foreground @2xl:text-sm @2xl:leading-6 @4xl:text-base">{{ t("welcome.introDescription") }}</p>
            <div class="mt-5 flex flex-wrap items-center gap-2 @2xl:mt-7">
              <button type="button" class="inline-flex h-9 items-center gap-2 rounded-md bg-primary px-4 text-sm font-medium text-primary-foreground shadow-sm transition-colors hover:bg-primary/90" @click="emit('new-connection')">
                <Plus class="h-4 w-4" /> {{ t("welcome.introNewConnection") }} <ArrowRight class="h-3.5 w-3.5" />
              </button>
              <LightDropdown
                model-value=""
                :items="importSourceItems"
                :aria-label="t('welcome.introImport')"
                :trigger-title="t('welcome.introImport')"
                :trigger-icon="Download"
                :trigger-label="t('welcome.introImport')"
                trigger-class="inline-flex h-9 items-center gap-2 rounded-md border bg-background/70 px-4 text-sm font-medium transition-colors hover:bg-muted"
                trigger-icon-class="h-4 w-4"
                item-icon-class="h-4 w-4"
                content-class="w-56"
                :show-trigger-label="true"
                :show-chevron="true"
                :highlight-selected="false"
                check-position="none"
                align="start"
                @update:model-value="selectImportSource"
              />
            </div>
          </div>
        </div>

        <div class="mt-4 grid gap-3 @2xl:mt-5 @2xl:grid-cols-2 @4xl:grid-cols-4">
          <div class="rounded-xl border bg-muted/20 p-4">
            <DatabaseZap class="h-5 w-5 text-primary" />
            <div class="mt-3 text-sm font-medium">{{ t("welcome.introFeatureConnections") }}</div>
            <p class="mt-1 text-xs leading-5 text-muted-foreground">{{ t("welcome.introFeatureConnectionsDescription") }}</p>
          </div>
          <div class="rounded-xl border bg-muted/20 p-4">
            <Code2 class="h-5 w-5 text-primary" />
            <div class="mt-3 text-sm font-medium">{{ t("welcome.introFeatureSql") }}</div>
            <p class="mt-1 text-xs leading-5 text-muted-foreground">{{ t("welcome.introFeatureSqlDescription") }}</p>
          </div>
          <div class="rounded-xl border bg-muted/20 p-4">
            <Table2 class="h-5 w-5 text-primary" />
            <div class="mt-3 text-sm font-medium">{{ t("welcome.introFeatureData") }}</div>
            <p class="mt-1 text-xs leading-5 text-muted-foreground">{{ t("welcome.introFeatureDataDescription") }}</p>
          </div>
          <div class="rounded-xl border bg-muted/20 p-4">
            <Sparkles class="h-5 w-5 text-primary" />
            <div class="mt-3 text-sm font-medium">{{ t("welcome.introFeatureAi") }}</div>
            <p class="mt-1 text-xs leading-5 text-muted-foreground">{{ t("welcome.introFeatureAiDescription") }}</p>
          </div>
        </div>

        <div class="mt-4 flex flex-wrap items-center justify-between gap-3 rounded-xl border bg-muted/10 px-3 py-3 text-[11px] text-muted-foreground @2xl:mt-5 @2xl:px-4 @2xl:text-xs">
          <div class="flex items-center gap-2"><ShieldCheck class="h-4 w-4 text-primary" /> {{ t("welcome.introPrivacyHint") }}</div>
          <div class="flex flex-wrap items-center gap-3">
            <button type="button" class="inline-flex items-center gap-1.5 hover:text-foreground" @click="emit('show-history')"><History class="h-3.5 w-3.5" /> {{ t("history.title") }}</button>
            <button type="button" class="inline-flex items-center gap-1.5 hover:text-foreground" @click="emit('open-settings')"><Settings2 class="h-3.5 w-3.5" /> {{ t("welcome.introSettings") }}</button>
          </div>
        </div>

        <div class="mt-5 flex flex-wrap items-center justify-center gap-2 text-[10px] text-muted-foreground/60 @2xl:mt-6 @2xl:gap-3 @2xl:text-[11px]">
          <span>DBX {{ appVersion ? "v" + displayAppVersion(appVersion) : "" }}</span
          ><span>·</span>
          <a href="#" class="hover:text-foreground" @click.prevent="emit('open-github')">GitHub</a>
          <span>·</span><button type="button" class="hover:text-foreground" @click="emit('open-website')">{{ t("welcome.mcpLearnMore") }}</button>
        </div>
      </div>
    </div>

    <!-- ===== 工作台：新设计（左 1.5fr / 右 1fr 对齐） ===== -->
    <div v-else class="wb-root">
      <div class="wb-wrap">
        <section class="wb-panels">
          <!-- 左列 -->
          <div class="wb-col">
            <div class="wb-stat-row">
              <div class="wb-stat">
                <span class="wb-stat-ic"><Database :size="19" /></span>
                <span class="wb-stat-main">
                  <span class="wb-stat-label">{{ t("welcome.connections") }}</span>
                  <span class="wb-stat-num">{{ connectionStats.total }}</span>
                </span>
              </div>
              <div class="wb-stat is-green">
                <span class="wb-stat-ic"><ShieldCheck :size="19" /></span>
                <span class="wb-stat-main">
                  <span class="wb-stat-label">{{ t("welcome.connected") }}</span>
                  <span class="wb-stat-num">{{ connectionStats.connected }}</span>
                </span>
              </div>
            </div>

            <section class="wb-card">
              <header class="wb-card-head">
                <div class="wb-card-title">
                  <span class="wb-title-ic is-zap"><Zap :size="14" /></span>
                  <span>{{ t("welcome.quickConnections") }}</span>
                </div>
                <button type="button" class="wb-link" @click="emit('show-history')">
                  <span>{{ t("history.title") }}</span><ChevronRight :size="13" />
                </button>
              </header>
              <div class="wb-rows">
                <button v-for="connection in recentConnections" :key="connection.id" type="button" class="wb-row" @click="emit('open-connection-query', connection.id)">
                  <span class="wb-row-ic"><DatabaseIcon :db-type="connectionIconType(connection)" class="h-[18px] w-[18px]" /></span>
                  <span class="wb-row-main">
                    <TruncatedTextTooltip :text="connectionRedactedNameLabel(connection)" class="wb-row-name" />
                    <TruncatedTextTooltip :text="welcomeConnectionSubtitle(connection)" class="wb-row-sub" tooltip-class="max-w-[min(42rem,calc(100vw-2rem))] whitespace-pre-wrap break-all px-3 py-2 text-left leading-5" />
                  </span>
                  <span class="wb-row-act"><FilePlus2 :size="15" /></span>
                </button>
                <p v-if="recentConnections.length === 0" class="wb-empty">{{ t("sidebar.noConnections") }}</p>
              </div>
            </section>
          </div>

          <!-- 右列 -->
          <div class="wb-col">
            <div class="wb-stat is-purple">
              <span class="wb-stat-ic"><Layers :size="19" /></span>
              <span class="wb-stat-main">
                <span class="wb-stat-label">{{ t("welcome.databaseTypes") }}</span>
                <span class="wb-stat-num">{{ connectionStats.types }}</span>
              </span>
            </div>

            <section class="wb-card">
              <header class="wb-card-head">
                <div class="wb-card-title">
                  <span class="wb-title-ic"><LayoutGrid :size="14" /></span>
                  <span>{{ t("welcome.shortcuts") }}</span>
                </div>
              </header>
              <div class="wb-actions">
                <button type="button" class="wb-action is-primary" @click="emit('new-connection')">
                  <span class="wb-action-ic"><Plus :size="19" /></span><span>{{ t("toolbar.newConnection") }}</span>
                </button>
                <button v-if="canNewQuery" type="button" class="wb-action" @click="emit('new-query')">
                  <span class="wb-action-ic"><FilePlus2 :size="19" /></span><span>{{ t("toolbar.newQuery") }}</span>
                </button>
                <button type="button" class="wb-action" @click="emit('show-history')">
                  <span class="wb-action-ic"><History :size="19" /></span><span>{{ t("history.title") }}</span>
                </button>
                <button type="button" class="wb-action" @click="emit('import-config', 'dbx')">
                  <span class="wb-action-ic"><Download :size="19" /></span><span>{{ t("sidebar.import") }}</span>
                </button>
              </div>
              <div class="wb-tip">
                <Search :size="13" />
                <span>{{ t("welcome.tip") }}</span>
              </div>
            </section>
          </div>
        </section>

        <!-- 历史查询 -->
        <section class="wb-card wb-history">
          <header class="wb-card-head">
            <div class="wb-card-title">
              <span class="wb-title-ic"><History :size="14" /></span>
              <span>{{ t("welcome.sqlHistory") }}</span>
            </div>
            <button type="button" class="wb-link" @click="emit('show-history')">
              <span>{{ t("history.title") }}</span><ChevronRight :size="13" />
            </button>
          </header>
          <div class="wb-rows">
            <button v-for="item in savedSqlHistoryItems" :key="item.id" type="button" class="wb-row" @click="emit('open-saved-sql', item.id)">
              <span class="wb-file-ic"><History :size="16" /></span>
              <span class="wb-row-main">
                <span class="wb-row-name">{{ item.name }}</span>
                <span class="wb-row-sub">
                  <span>{{ item.connectionName }}</span>
                  <span v-if="item.database"> · {{ item.database }}</span>
                  <span v-if="item.folderName"> · {{ item.folderName }}</span>
                </span>
              </span>
              <span v-if="item.openCount" class="wb-count">{{ t("welcome.sqlHistoryOpenCount", { count: item.openCount }) }}</span>
              <span class="wb-open-btn"><ChevronRight :size="15" /></span>
            </button>
            <p v-if="savedSqlHistoryItems.length === 0" class="wb-empty">{{ t("welcome.sqlHistoryEmpty") }}</p>
          </div>
        </section>

        <footer class="wb-foot">
          <span>DBX {{ appVersion ? "v" + displayAppVersion(appVersion) : "" }}</span>
          <span>·</span>
          <a href="#" @click.prevent="emit('open-github')">GitHub</a>
          <span>·</span>
          <button type="button" @click="emit('open-mcp-guide')">{{ t("welcome.mcpLearnMore") }}</button>
          <span>·</span>
          <button type="button" @click="emit('open-settings')">{{ t("welcome.introSettings") }}</button>
        </footer>
      </div>
    </div>
  </div>
</template>

<style>
/* ===== 工作台设计（源自 db-client-redesign）=====
 * 全部颜色取自应用主题变量（--background / --card / --border / --foreground /
 * --muted-foreground / --primary / --success / --info ...），会随 设置 → 外观
 * 里的明暗模式与主题色统一变化。
 */
.wb-root {
  --wb-bg: var(--background);
  --wb-panel: color-mix(in srgb, var(--card) 82%, transparent);
  --wb-line: var(--border);
  --wb-text: var(--foreground);
  --wb-text-2: var(--muted-foreground);
  --wb-text-3: color-mix(in srgb, var(--muted-foreground) 78%, transparent);
  --wb-accent: var(--primary);
  --wb-accent-soft: color-mix(in srgb, var(--primary) 13%, transparent);
  --wb-accent-softer: color-mix(in srgb, var(--primary) 9%, transparent);
  --wb-accent-strong: color-mix(in srgb, var(--primary) 78%, var(--foreground));
  --wb-tint-1: color-mix(in srgb, var(--foreground) 2.5%, transparent);
  --wb-tint-2: color-mix(in srgb, var(--foreground) 5%, transparent);
  --wb-tint-3: color-mix(in srgb, var(--foreground) 8%, transparent);
  --wb-green: var(--success);
  --wb-blue: var(--info);
  --wb-purple: color-mix(in srgb, var(--primary) 55%, var(--info));
  --wb-shadow: 0 12px 32px rgba(0, 0, 0, 0.16);
  --wb-r: 14px;
  min-width: 0;
  flex: 1 1 0%;
  min-height: 0;
  /* 工作台固定为一屏：不出现纵向滚动条，高度不足时由历史列表裁剪 */
  display: flex;
  flex-direction: column;
  overflow: hidden;
  padding: 18px 34px 12px;
  background:
    radial-gradient(680px 380px at 78% -8%, color-mix(in srgb, var(--primary) 10%, transparent), transparent 70%),
    radial-gradient(560px 320px at 8% 4%, color-mix(in srgb, var(--success) 6%, transparent), transparent 70%),
    var(--wb-bg);
  color: var(--wb-text);
  font-size: 13px;
  line-height: 1.5;
}

.wb-wrap {
  width: 100%;
  max-width: 1180px;
  margin: 0 auto;
  flex: 1 1 0%;
  min-height: 0;
  display: flex;
  flex-direction: column;
}

.wb-panels { display: grid; grid-template-columns: 1.5fr 1fr; gap: 14px; margin-bottom: 12px; flex: none; }
.wb-col { display: flex; flex-direction: column; gap: 14px; min-width: 0; }
.wb-stat-row { display: grid; grid-template-columns: 1fr 1fr; gap: 14px; }

.wb-stat {
  display: flex;
  align-items: center;
  gap: 13px;
  height: 90px;
  padding: 16px 17px;
  border-radius: var(--wb-r);
  background: var(--wb-panel);
  border: 1px solid var(--wb-line);
  box-shadow: var(--wb-shadow);
  transition: 0.2s;
  min-width: 0;
}
.wb-stat:hover { border-color: color-mix(in srgb, var(--primary) 40%, transparent); transform: translateY(-2px); }
.wb-stat-ic {
  width: 40px;
  height: 40px;
  border-radius: 11px;
  display: grid;
  place-items: center;
  flex: none;
  background: var(--wb-accent-soft);
  color: var(--wb-accent-strong);
}
.wb-stat.is-green .wb-stat-ic { background: color-mix(in srgb, var(--wb-green) 13%, transparent); color: var(--wb-green); }
.wb-stat.is-purple .wb-stat-ic { background: color-mix(in srgb, var(--wb-purple) 13%, transparent); color: var(--wb-purple); }
.wb-stat-main { display: flex; flex-direction: column; min-width: 0; }
.wb-stat-label {
  color: var(--wb-text-3);
  font-size: 11.5px;
  font-weight: 550;
  margin-bottom: 2px;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}
.wb-stat-num { font-size: 22px; font-weight: 700; letter-spacing: -0.5px; line-height: 1.1; font-variant-numeric: tabular-nums; }

.wb-card {
  border-radius: var(--wb-r);
  border: 1px solid var(--wb-line);
  background: var(--wb-panel);
  box-shadow: var(--wb-shadow);
  overflow: hidden;
  display: flex;
  flex-direction: column;
  flex: 1 1 auto;
  min-width: 0;
}
.wb-history { flex: 1 1 0%; min-height: 0; overflow: hidden; }

.wb-card-head {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 12px;
  padding: 15px 17px;
  border-bottom: 1px solid var(--wb-line);
  flex: none;
}
.wb-card-title { display: flex; align-items: center; gap: 9px; font-size: 13px; font-weight: 650; min-width: 0; }
.wb-title-ic {
  width: 24px;
  height: 24px;
  border-radius: 7px;
  display: grid;
  place-items: center;
  flex: none;
  background: var(--wb-accent-soft);
  color: var(--wb-accent-strong);
}
.wb-title-ic.is-zap { background: color-mix(in srgb, var(--wb-blue) 16%, transparent); color: var(--wb-blue); }
.wb-link {
  display: flex;
  align-items: center;
  gap: 4px;
  flex: none;
  color: var(--wb-text-3);
  font-size: 11.5px;
  cursor: pointer;
  background: none;
  border: 0;
  padding: 0;
  transition: color 0.15s ease;
}
.wb-link:hover { color: var(--wb-text); }

.wb-rows { padding: 14px; display: grid; grid-template-columns: 1fr 1fr; gap: 12px; align-content: start; flex: 1 1 auto; }
.wb-row {
  display: flex;
  align-items: center;
  gap: 11px;
  padding: 13px 14px;
  border-radius: 12px;
  background: var(--wb-tint-1);
  border: 1px solid var(--wb-line);
  transition: 0.16s;
  cursor: pointer;
  position: relative;
  min-width: 0;
  text-align: left;
}
.wb-row:hover { background: var(--wb-tint-2); border-color: color-mix(in srgb, var(--primary) 32%, transparent); }
.wb-row-ic {
  width: 38px;
  height: 38px;
  border-radius: 10px;
  display: grid;
  place-items: center;
  flex: none;
  background: color-mix(in srgb, var(--wb-blue) 12%, transparent);
  color: var(--wb-blue);
  border: 1px solid color-mix(in srgb, var(--wb-blue) 18%, transparent);
}
.wb-row-main { min-width: 0; flex: 1 1 auto; display: flex; flex-direction: column; }
.wb-row-name {
  display: block;
  font-size: 13px;
  font-weight: 600;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}
.wb-row-sub {
  display: block;
  color: var(--wb-text-3);
  font-size: 11px;
  margin-top: 3px;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}
.wb-row-sub b,
.wb-row-sub .wb-db-type { color: var(--wb-blue); font-weight: 600; }
.wb-row-act {
  width: 26px;
  height: 26px;
  display: grid;
  place-items: center;
  border-radius: 7px;
  color: var(--wb-text-3);
  opacity: 0;
  transition: 0.15s;
  flex: none;
}
.wb-row:hover .wb-row-act { opacity: 1; color: var(--wb-blue); }

.wb-actions { padding: 14px; display: grid; grid-template-columns: 1fr 1fr; gap: 12px; flex: 1 1 auto; align-content: stretch; }
.wb-action {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 9px;
  min-height: 96px;
  padding: 14px;
  border-radius: 12px;
  cursor: pointer;
  transition: 0.16s;
  background: var(--wb-tint-1);
  border: 1px solid var(--wb-line);
  font-size: 12px;
  font-weight: 600;
  color: var(--wb-text);
}
.wb-action:hover { background: var(--wb-accent-softer); border-color: color-mix(in srgb, var(--primary) 35%, transparent); }
.wb-action-ic {
  width: 40px;
  height: 40px;
  border-radius: 11px;
  display: grid;
  place-items: center;
  flex: none;
  background: color-mix(in srgb, var(--foreground) 6%, transparent);
  color: var(--wb-text-2);
}
.wb-action:hover .wb-action-ic { background: color-mix(in srgb, var(--primary) 18%, transparent); color: var(--primary); }

.wb-tip {
  margin: 0 14px 14px;
  padding: 11px 12px;
  border-radius: 10px;
  display: flex;
  gap: 8px;
  align-items: flex-start;
  background: color-mix(in srgb, var(--foreground) 2%, transparent);
  border: 1px solid var(--wb-line);
  color: var(--wb-text-3);
  font-size: 11px;
  line-height: 1.6;
  flex: none;
}
.wb-tip > svg { margin-top: 1px; flex: none; }

.wb-history .wb-rows { grid-template-columns: 1fr; gap: 6px; padding: 8px; min-height: 0; overflow: hidden; align-content: start; }
.wb-history .wb-row { padding: 10px 12px; background: transparent; border-color: transparent; }
.wb-history .wb-row:hover { background: color-mix(in srgb, var(--foreground) 4%, transparent); border-color: transparent; }
.wb-file-ic {
  width: 32px;
  height: 32px;
  border-radius: 9px;
  display: grid;
  place-items: center;
  flex: none;
  background: var(--wb-tint-2);
  color: var(--wb-text-2);
}
.wb-count {
  font-size: 10px;
  color: var(--wb-text-3);
  padding: 2px 7px;
  border-radius: 6px;
  background: var(--wb-tint-2);
  white-space: nowrap;
  flex: none;
}
.wb-open-btn {
  width: 26px;
  height: 26px;
  display: grid;
  place-items: center;
  border-radius: 7px;
  color: var(--wb-text-3);
  flex: none;
  transition: 0.15s;
}
.wb-row:hover .wb-open-btn { color: var(--wb-text); background: var(--wb-tint-3); }

.wb-empty { padding: 18px 6px; font-size: 12px; color: var(--wb-text-3); grid-column: 1 / -1; }

.wb-foot {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  justify-content: center;
  gap: 8px;
  margin-top: 10px;
  flex: none;
  font-size: 11px;
  color: var(--wb-text-3);
}
.wb-foot a,
.wb-foot button {
  color: inherit;
  background: none;
  border: 0;
  padding: 0;
  font: inherit;
  cursor: pointer;
  transition: color 0.15s ease;
}
.wb-foot a:hover,
.wb-foot button:hover { color: var(--wb-text); }

@media (max-width: 1100px) {
  .wb-panels { grid-template-columns: 1fr; }
}
@media (max-width: 820px) {
  .wb-root { padding: 14px 16px 10px; }
  .wb-rows { grid-template-columns: 1fr; }
}

/* 介绍页样式保留 */
.welcome-intro { max-width: 64rem; }
.welcome-intro-hero {
  background: linear-gradient(135deg, color-mix(in srgb, var(--muted) 32%, var(--background)), var(--background) 58%, color-mix(in srgb, var(--primary) 8%, var(--background)));
}
</style>