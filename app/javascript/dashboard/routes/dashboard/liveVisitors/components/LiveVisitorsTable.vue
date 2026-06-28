<script setup>
import { useI18n } from 'vue-i18n';

defineProps({
  visitors: {
    type: Array,
    default: () => [],
  },
  selectedVisitorId: {
    type: String,
    default: null,
  },
});

const emit = defineEmits(['select']);

const { t } = useI18n();

const formatDuration = seconds => {
  const value = Math.max(0, Math.floor(Number(seconds) || 0));
  if (value < 60) return `${value}s`;
  const minutes = Math.floor(value / 60);
  return `${minutes}m`;
};

const sessionSeconds = visitor => {
  if (!visitor?.current_session_started_at || !visitor?.last_seen_at) return 0;
  return (
    (new Date(visitor.last_seen_at) - new Date(visitor.current_session_started_at)) /
    1000
  );
};

const truncate = (value, length = 48) => {
  if (!value) return '—';
  const text = String(value);
  return text.length > length ? `${text.slice(0, length)}…` : text;
};

const locationLabel = visitor => {
  const parts = [visitor.city, visitor.country_name || visitor.country].filter(Boolean);
  return parts.length ? parts.join(', ') : '—';
};
</script>

<template>
  <div class="overflow-auto flex-1 min-h-0 px-6 pb-6">
    <table class="w-full text-sm border-separate border-spacing-0">
      <thead>
        <tr class="text-left text-n-slate-11">
          <th class="sticky top-0 z-10 px-3 py-2 font-medium bg-n-background border-b border-n-weak">
            {{ t('LIVE_VISITORS.TABLE.VISITOR') }}
          </th>
          <th class="sticky top-0 z-10 px-3 py-2 font-medium bg-n-background border-b border-n-weak">
            {{ t('LIVE_VISITORS.TABLE.SCORE') }}
          </th>
          <th class="sticky top-0 z-10 px-3 py-2 font-medium bg-n-background border-b border-n-weak">
            {{ t('LIVE_VISITORS.TABLE.IP') }}
          </th>
          <th class="sticky top-0 z-10 px-3 py-2 font-medium bg-n-background border-b border-n-weak">
            {{ t('LIVE_VISITORS.TABLE.PAGE') }}
          </th>
          <th class="sticky top-0 z-10 px-3 py-2 font-medium bg-n-background border-b border-n-weak">
            {{ t('LIVE_VISITORS.TABLE.SESSION') }}
          </th>
          <th class="sticky top-0 z-10 px-3 py-2 font-medium bg-n-background border-b border-n-weak">
            {{ t('LIVE_VISITORS.TABLE.LOCATION') }}
          </th>
          <th class="sticky top-0 z-10 px-3 py-2 font-medium bg-n-background border-b border-n-weak">
            {{ t('LIVE_VISITORS.TABLE.SOURCE') }}
          </th>
        </tr>
      </thead>
      <tbody>
        <tr
          v-for="visitor in visitors"
          :key="`${visitor.site_id}:${visitor.visitor_id}`"
          class="cursor-pointer transition-colors hover:bg-n-alpha-1"
          :class="{
            'bg-n-alpha-2': selectedVisitorId === visitor.visitor_id,
          }"
          @click="emit('select', visitor)"
        >
          <td class="px-3 py-3 border-b border-n-weak">
            <div class="flex flex-col gap-0.5">
              <span class="font-medium text-n-slate-12">
                <span v-if="visitor.is_favorite" class="text-n-amber-11">★</span>
                {{ visitor.country_flag || '👤' }}
                {{ truncate(visitor.visitor_id, 8) }}
              </span>
              <span class="text-xs text-n-slate-11">
                {{ visitor.device_type || visitor.browser || '—' }}
              </span>
            </div>
          </td>
          <td class="px-3 py-3 border-b border-n-weak">
            <span
              class="inline-flex px-2 py-0.5 text-xs font-medium rounded-full bg-n-alpha-2 text-n-slate-12"
            >
              {{ visitor.visitor_score ?? 0 }}
            </span>
          </td>
          <td class="px-3 py-3 border-b border-n-weak text-n-slate-11 font-mono text-xs">
            {{ visitor.ip || '—' }}
          </td>
          <td class="px-3 py-3 border-b border-n-weak text-n-slate-11">
            {{ truncate(visitor.current_title || visitor.current_url, 40) }}
          </td>
          <td class="px-3 py-3 border-b border-n-weak text-n-slate-11">
            {{ formatDuration(sessionSeconds(visitor)) }}
          </td>
          <td class="px-3 py-3 border-b border-n-weak text-n-slate-11">
            {{ locationLabel(visitor) }}
          </td>
          <td class="px-3 py-3 border-b border-n-weak text-n-slate-11">
            {{ truncate(visitor.traffic_source || visitor.utm_source, 24) }}
          </td>
        </tr>
      </tbody>
    </table>

    <p
      v-if="!visitors.length"
      class="py-12 text-sm text-center text-n-slate-11"
    >
      {{ t('LIVE_VISITORS.EMPTY') }}
    </p>
  </div>
</template>
