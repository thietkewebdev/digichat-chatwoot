<script setup>
import { computed } from 'vue';
import { useI18n } from 'vue-i18n';

const props = defineProps({
  stats: {
    type: Object,
    default: null,
  },
});

const { t } = useI18n();

const formatDuration = seconds => {
  const value = Math.max(0, Math.floor(Number(seconds) || 0));
  if (value < 60) return `${value}s`;
  const minutes = Math.floor(value / 60);
  const remainder = value % 60;
  if (minutes < 60) return `${minutes}m ${remainder}s`;
  const hours = Math.floor(minutes / 60);
  return `${hours}h ${minutes % 60}m`;
};

const cards = computed(() => {
  const data = props.stats || {};
  return [
    {
      label: t('LIVE_VISITORS.STATS.ONLINE'),
      value: data.online_now ?? 0,
    },
    {
      label: t('LIVE_VISITORS.STATS.TODAY'),
      value: data.visitors_today ?? 0,
    },
    {
      label: t('LIVE_VISITORS.STATS.PAGEVIEWS'),
      value: data.pageviews_today ?? 0,
    },
    {
      label: t('LIVE_VISITORS.STATS.AVG_SESSION'),
      value: formatDuration(data.avg_session_seconds),
    },
    {
      label: t('LIVE_VISITORS.STATS.BOUNCE'),
      value: `${data.bounce_rate ?? 0}%`,
    },
  ];
});
</script>

<template>
  <div class="grid grid-cols-2 gap-3 px-6 py-4 lg:grid-cols-5">
    <div
      v-for="card in cards"
      :key="card.label"
      class="px-4 py-3 rounded-xl border border-n-weak bg-n-solid-1"
    >
      <p class="text-xs text-n-slate-11">
        {{ card.label }}
      </p>
      <p class="mt-1 text-xl font-semibold text-n-slate-12">
        {{ card.value }}
      </p>
    </div>
  </div>
</template>
