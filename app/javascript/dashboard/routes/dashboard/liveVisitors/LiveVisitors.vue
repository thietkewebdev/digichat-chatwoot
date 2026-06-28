<script setup>
import { computed } from 'vue';
import { useI18n } from 'vue-i18n';

const DEFAULT_TRACKER_URL =
  'https://digichat-tracker-production.up.railway.app/dashboard/';

const { t } = useI18n();

const trackerUrl = computed(
  () => import.meta.env.VITE_DIGICHAT_TRACKER_URL || DEFAULT_TRACKER_URL
);
</script>

<template>
  <div
    class="flex flex-col w-full h-full min-h-0 overflow-hidden bg-n-background"
  >
    <div class="px-6 py-4 border-b border-n-weak bg-n-background">
      <h1 class="text-xl font-semibold text-n-slate-12">
        {{ t('LIVE_VISITORS.TITLE') }}
      </h1>
      <p class="text-sm text-n-slate-11 mt-1">
        {{ t('LIVE_VISITORS.DESCRIPTION') }}
      </p>
    </div>

    <iframe
      :src="trackerUrl"
      :title="t('LIVE_VISITORS.TITLE')"
      class="w-full flex-1 min-h-0 border-0 bg-n-background"
      allow="clipboard-read; clipboard-write"
    />
  </div>
</template>
