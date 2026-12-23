<script setup lang="ts">
import { computed } from "vue";
import { useI18n } from "vue-i18n";
import { ArrowRight, Code2, DatabaseZap, Download, History, Plus, Settings2, ShieldCheck, Sparkles, Table2 } from "@lucide/vue";
import AppLogo from "@/components/icons/AppLogo.vue";
import LightDropdown from "@/components/ui/LightDropdown.vue";
import { displayAppVersion } from "@/lib/app/promotedBuild";
import type { WelcomePageMode } from "@/stores/settingsStore";
import type { ConnectionConfig } from "@/types/database";
// [workbench-ui] 自定义工作台首页（独立组件，尽量少侵入原版 WelcomeScreen）
import WorkbenchHome from "@/components/layout/WorkbenchHome.vue";

export interface WelcomeSavedSqlHistoryItem {
  id: string;
  name: string;
  connectionName: string;
  database?: string;
  folderName?: string;
  openCount?: number;
  historyId?: string;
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
  "restore-history": [historyId: string];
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
</script>

<template>
  <div data-welcome-screen class="min-w-0 flex-1 overflow-x-hidden bg-background" :class="welcomePageMode === 'workspace' ? 'flex min-h-0 flex-col overflow-hidden' : 'overflow-y-auto'">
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

    <!-- [workbench-ui] 工作台：新设计（独立组件，替换原版 workspace 首页） -->
    <WorkbenchHome
      v-else
      :connection-stats="connectionStats"
      :recent-connections="recentConnections"
      :saved-sql-history-items="savedSqlHistoryItems"
      :app-version="appVersion"
      :can-new-query="canNewQuery"
      @open-connection-query="emit('open-connection-query', $event)"
      @open-saved-sql="emit('open-saved-sql', $event)"
      @restore-history="emit('restore-history', $event)"
      @new-connection="emit('new-connection')"
      @new-query="emit('new-query')"
      @show-history="emit('show-history')"
      @import-config="emit('import-config', $event)"
      @open-github="emit('open-github')"
      @open-mcp-guide="emit('open-mcp-guide')"
      @open-website="emit('open-website')"
      @open-settings="emit('open-settings')"
    />
  </div>
</template>

<style>
/* 介绍页样式保留 */
.welcome-intro {
  max-width: 64rem;
}
.welcome-intro-hero {
  background: linear-gradient(135deg, color-mix(in srgb, var(--muted) 32%, var(--background)), var(--background) 58%, color-mix(in srgb, var(--primary) 8%, var(--background)));
}
</style>
