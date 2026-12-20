<script setup lang="ts">
import { useI18n } from "vue-i18n";
import { ChevronRight, Database, Download, FilePlus2, History, Layers, LayoutGrid, Plus, Search, ShieldCheck, Zap } from "@lucide/vue";
import DatabaseIcon from "@/components/icons/DatabaseIcon.vue";
import TruncatedTextTooltip from "@/components/ui/TruncatedTextTooltip.vue";
import { connectionDriverLabel, connectionIconType, connectionRedactedNameLabel, connectionRedactedOptionSubtitle } from "@/lib/connection/connectionPresentation";
import { displayAppVersion } from "@/lib/app/promotedBuild";
import type { ConnectionConfig } from "@/types/database";

export interface WorkbenchSavedSqlHistoryItem {
  id: string;
  name: string;
  connectionName: string;
  database?: string;
  folderName?: string;
  openCount?: number;
}

/**
 * 工作台首页（设计稿 db-client-redesign）。
 * 独立于原版 WelcomeScreen：原版升级时只需保留 WelcomeScreen 中
 * `welcomePageMode !== 'workspace'` 的介绍页与这里的 v-else 挂载点即可。
 */
defineProps<{
  connectionStats: { total: number; connected: number; types: number };
  recentConnections: ConnectionConfig[];
  savedSqlHistoryItems: WorkbenchSavedSqlHistoryItem[];
  appVersion: string;
  canNewQuery: boolean;
}>();

type ImportSource = "dbx" | "navicat" | "dbeaver" | "datagrip" | "sqlark" | "rdm" | "another-redis";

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

const { t } = useI18n();

function welcomeConnectionSubtitle(connection: ConnectionConfig): string {
  return connectionRedactedOptionSubtitle(connection) || connectionDriverLabel(connection);
}
</script>

<template>
  <div data-workbench-home class="wb-root">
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
                <span>{{ t("history.title") }}</span
                ><ChevronRight :size="13" />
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
            <span>{{ t("history.title") }}</span
            ><ChevronRight :size="13" />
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
</template>

<style>
/* ===== 工作台设计（源自 db-client-redesign）=====
 * 全部颜色取自应用主题变量（--background / --card / --border / --foreground /
 * --muted-foreground / --primary / --success / --info ...），会随 设置 → 外观
 * 里的明暗模式与主题色统一变化。
 * 纵向尺寸使用 clamp(...vh...) 随窗口高度收缩：默认一屏不出现滚动条，
 * 窗口较矮时压缩间距/卡片高度，极端矮窗口才由历史列表内部滚动兜底。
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
  /* 工作台默认固定为一屏：不出现纵向滚动条 */
  display: flex;
  flex-direction: column;
  overflow: hidden;
  padding: clamp(10px, 2.2vh, 18px) clamp(16px, 2.6vw, 34px) clamp(8px, 1.5vh, 12px);
  background: radial-gradient(680px 380px at 78% -8%, color-mix(in srgb, var(--primary) 10%, transparent), transparent 70%), radial-gradient(560px 320px at 8% 4%, color-mix(in srgb, var(--success) 6%, transparent), transparent 70%), var(--wb-bg);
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

.wb-panels {
  display: grid;
  grid-template-columns: 1.5fr 1fr;
  gap: clamp(9px, 1.6vh, 14px);
  margin-bottom: clamp(8px, 1.4vh, 12px);
  flex: none;
}
.wb-col {
  display: flex;
  flex-direction: column;
  gap: clamp(9px, 1.6vh, 14px);
  min-width: 0;
}
.wb-stat-row {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: clamp(9px, 1.6vh, 14px);
}

.wb-stat {
  display: flex;
  align-items: center;
  gap: clamp(9px, 1.4vh, 13px);
  height: clamp(66px, 9.5vh, 90px);
  padding: clamp(10px, 1.7vh, 16px) 17px;
  border-radius: var(--wb-r);
  background: var(--wb-panel);
  border: 1px solid var(--wb-line);
  box-shadow: var(--wb-shadow);
  transition: 0.2s;
  min-width: 0;
}
.wb-stat:hover {
  border-color: color-mix(in srgb, var(--primary) 40%, transparent);
  transform: translateY(-2px);
}
.wb-stat-ic {
  width: clamp(32px, 4.2vh, 40px);
  height: clamp(32px, 4.2vh, 40px);
  border-radius: 11px;
  display: grid;
  place-items: center;
  flex: none;
  background: var(--wb-accent-soft);
  color: var(--wb-accent-strong);
}
.wb-stat.is-green .wb-stat-ic {
  background: color-mix(in srgb, var(--wb-green) 13%, transparent);
  color: var(--wb-green);
}
.wb-stat.is-purple .wb-stat-ic {
  background: color-mix(in srgb, var(--wb-purple) 13%, transparent);
  color: var(--wb-purple);
}
.wb-stat-main {
  display: flex;
  flex-direction: column;
  min-width: 0;
}
.wb-stat-label {
  color: var(--wb-text-3);
  font-size: 11.5px;
  font-weight: 550;
  margin-bottom: 2px;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}
.wb-stat-num {
  font-size: clamp(18px, 2.3vh, 22px);
  font-weight: 700;
  letter-spacing: -0.5px;
  line-height: 1.1;
  font-variant-numeric: tabular-nums;
}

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
.wb-history {
  flex: 1 1 0%;
  min-height: 0;
  overflow: hidden;
}

.wb-card-head {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 12px;
  padding: clamp(9px, 1.6vh, 15px) 17px;
  border-bottom: 1px solid var(--wb-line);
  flex: none;
}
.wb-card-title {
  display: flex;
  align-items: center;
  gap: 9px;
  font-size: 13px;
  font-weight: 650;
  min-width: 0;
}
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
.wb-title-ic.is-zap {
  background: color-mix(in srgb, var(--wb-blue) 16%, transparent);
  color: var(--wb-blue);
}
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
.wb-link:hover {
  color: var(--wb-text);
}

.wb-rows {
  padding: clamp(9px, 1.5vh, 14px);
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: clamp(8px, 1.3vh, 12px);
  align-content: start;
  flex: 1 1 auto;
}
.wb-row {
  display: flex;
  align-items: center;
  gap: clamp(8px, 1.2vh, 11px);
  padding: clamp(8px, 1.35vh, 13px) 14px;
  border-radius: 12px;
  background: var(--wb-tint-1);
  border: 1px solid var(--wb-line);
  transition: 0.16s;
  cursor: pointer;
  position: relative;
  min-width: 0;
  text-align: left;
}
.wb-row:hover {
  background: var(--wb-tint-2);
  border-color: color-mix(in srgb, var(--primary) 32%, transparent);
}
.wb-row-ic {
  width: clamp(30px, 4vh, 38px);
  height: clamp(30px, 4vh, 38px);
  border-radius: 10px;
  display: grid;
  place-items: center;
  flex: none;
  background: color-mix(in srgb, var(--wb-blue) 12%, transparent);
  color: var(--wb-blue);
  border: 1px solid color-mix(in srgb, var(--wb-blue) 18%, transparent);
}
.wb-row-main {
  min-width: 0;
  flex: 1 1 auto;
  display: flex;
  flex-direction: column;
}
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
.wb-row-sub .wb-db-type {
  color: var(--wb-blue);
  font-weight: 600;
}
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
.wb-row:hover .wb-row-act {
  opacity: 1;
  color: var(--wb-blue);
}

.wb-actions {
  padding: clamp(9px, 1.5vh, 14px);
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: clamp(8px, 1.3vh, 12px);
  flex: 1 1 auto;
  align-content: stretch;
}
.wb-action {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: clamp(5px, 0.9vh, 9px);
  min-height: clamp(68px, 10vh, 96px);
  padding: clamp(8px, 1.5vh, 14px);
  border-radius: 12px;
  cursor: pointer;
  transition: 0.16s;
  background: var(--wb-tint-1);
  border: 1px solid var(--wb-line);
  font-size: 12px;
  font-weight: 600;
  color: var(--wb-text);
}
.wb-action:hover {
  background: var(--wb-accent-softer);
  border-color: color-mix(in srgb, var(--primary) 35%, transparent);
}
.wb-action-ic {
  width: clamp(32px, 4.2vh, 40px);
  height: clamp(32px, 4.2vh, 40px);
  border-radius: 11px;
  display: grid;
  place-items: center;
  flex: none;
  background: color-mix(in srgb, var(--foreground) 6%, transparent);
  color: var(--wb-text-2);
}
.wb-action:hover .wb-action-ic {
  background: color-mix(in srgb, var(--primary) 18%, transparent);
  color: var(--primary);
}

.wb-tip {
  margin: 0 14px clamp(8px, 1.4vh, 14px);
  padding: clamp(7px, 1.2vh, 11px) 12px;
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
.wb-tip > svg {
  margin-top: 1px;
  flex: none;
}

.wb-history .wb-rows {
  grid-template-columns: 1fr;
  gap: clamp(2px, 0.6vh, 6px);
  padding: clamp(4px, 0.85vh, 8px);
  min-height: 0;
  overflow: hidden;
  align-content: start;
}
.wb-history .wb-row {
  padding: clamp(6px, 1.1vh, 10px) 12px;
  background: transparent;
  border-color: transparent;
}
.wb-history .wb-row:hover {
  background: color-mix(in srgb, var(--foreground) 4%, transparent);
  border-color: transparent;
}
.wb-file-ic {
  width: clamp(26px, 3.4vh, 32px);
  height: clamp(26px, 3.4vh, 32px);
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
.wb-row:hover .wb-open-btn {
  color: var(--wb-text);
  background: var(--wb-tint-3);
}

.wb-empty {
  padding: 18px 6px;
  font-size: 12px;
  color: var(--wb-text-3);
  grid-column: 1 / -1;
}

.wb-foot {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  justify-content: center;
  gap: 8px;
  margin-top: clamp(5px, 1vh, 10px);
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
.wb-foot button:hover {
  color: var(--wb-text);
}

@media (max-width: 1100px) {
  .wb-panels {
    grid-template-columns: 1fr;
  }
}
@media (max-width: 820px) {
  .wb-root {
    padding: 14px 16px 10px;
  }
  .wb-rows {
    grid-template-columns: 1fr;
  }
}
/* 较矮窗口（如 1234x769、默认 1280x800）：紧凑排布，继续保持一屏无滚动条；
   历史列表仅在放不下时才出现内部细滚动条，避免静默裁切。 */
@media (max-height: 860px) {
  .wb-root {
    padding: 10px 28px 8px;
  }
  .wb-panels {
    gap: 10px;
    margin-bottom: 8px;
  }
  .wb-col,
  .wb-stat-row {
    gap: 10px;
  }
  .wb-stat {
    height: 68px;
    padding: 10px 14px;
    gap: 10px;
  }
  .wb-stat-ic {
    width: 34px;
    height: 34px;
    border-radius: 9px;
  }
  .wb-stat-num {
    font-size: 19px;
  }
  .wb-card-head {
    padding: 8px 14px;
  }
  .wb-title-ic {
    width: 22px;
    height: 22px;
  }
  .wb-rows {
    padding: 8px 10px;
    gap: 8px;
  }
  .wb-row {
    padding: 6px 10px;
    gap: 8px;
  }
  .wb-row-ic {
    width: 28px;
    height: 28px;
    border-radius: 8px;
  }
  .wb-row-name {
    font-size: 12.5px;
  }
  .wb-row-sub {
    font-size: 10.5px;
    margin-top: 1px;
  }
  .wb-actions {
    padding: 8px 10px;
    gap: 8px;
  }
  .wb-action {
    min-height: 62px;
    padding: 8px 10px;
    gap: 5px;
  }
  .wb-action-ic {
    width: 30px;
    height: 30px;
    border-radius: 9px;
  }
  .wb-tip {
    margin: 0 10px 8px;
    padding: 6px 9px;
    font-size: 10.5px;
    line-height: 1.45;
  }
  .wb-history .wb-rows {
    padding: 4px 6px;
    gap: 1px;
    overflow-y: auto;
    scrollbar-width: thin;
  }
  .wb-history .wb-row {
    padding: 5px 8px;
    gap: 8px;
  }
  .wb-file-ic {
    width: 24px;
    height: 24px;
    border-radius: 7px;
  }
  .wb-open-btn {
    width: 22px;
    height: 22px;
  }
  .wb-foot {
    margin-top: 4px;
  }
}
/* 极端矮窗口兜底：整页可滚动，保证内容可达 */
@media (max-height: 700px) {
  .wb-root {
    overflow-y: auto;
  }
}
</style>
