<script setup>
import { computed } from 'vue';
import { useI18n } from 'vue-i18n';
import { useRouter } from 'vue-router';
import { useAccount } from 'dashboard/composables/useAccount';
import Spinner from 'dashboard/components-next/spinner/Spinner.vue';

const props = defineProps({
  visitor: {
    type: Object,
    default: null,
  },
  details: {
    type: Object,
    default: null,
  },
  isLoading: {
    type: Boolean,
    default: false,
  },
});

const emit = defineEmits(['close']);

const { t } = useI18n();
const router = useRouter();
const { accountId } = useAccount();

const conversationId = computed(() => {
  return (
    props.details?.chatwootLink?.link?.chatwoot_conversation_id ||
    props.details?.chatwootLink?.match_detail?.conversation_id ||
    null
  );
});

const summaryText = computed(() => {
  const summary = props.details?.summary;
  if (!summary) return null;
  if (typeof summary === 'string') return summary;
  return summary.recommendation || summary.intent || null;
});

const openConversation = () => {
  if (!conversationId.value) return;

  router.push({
    name: 'inbox_conversation',
    params: {
      accountId: accountId.value,
      conversation_id: conversationId.value,
    },
  });
  emit('close');
};
</script>

<template>
  <div
    class="flex flex-col w-full max-w-md h-full border-l border-n-weak bg-n-background shadow-xl"
  >
    <div
      class="flex gap-3 justify-between items-start px-4 py-4 border-b border-n-weak"
    >
      <div class="min-w-0">
        <h2 class="text-base font-semibold text-n-slate-12">
          {{ t('LIVE_VISITORS.PANEL.TITLE') }}
        </h2>
        <p v-if="visitor" class="mt-1 text-xs truncate text-n-slate-11">
          {{ visitor.current_url }}
        </p>
      </div>
      <button
        type="button"
        class="flex-shrink-0 p-1 rounded-lg text-n-slate-11 hover:bg-n-alpha-2"
        :aria-label="t('LIVE_VISITORS.PANEL.CLOSE')"
        @click="emit('close')"
      >
        <span class="i-lucide-x size-4" />
      </button>
    </div>

    <div class="overflow-y-auto flex-1 min-h-0 p-4 space-y-4">
      <div v-if="isLoading" class="flex justify-center py-10">
        <Spinner />
      </div>

      <template v-else-if="details?.error">
        <p class="text-sm text-n-ruby-11">
          {{ details.error }}
        </p>
      </template>

      <template v-else-if="details">
        <div class="grid grid-cols-2 gap-3">
          <div class="p-3 rounded-lg border border-n-weak bg-n-solid-1">
            <p class="text-xs text-n-slate-11">
              {{ t('LIVE_VISITORS.TABLE.SCORE') }}
            </p>
            <p class="mt-1 text-lg font-semibold text-n-slate-12">
              {{ visitor?.visitor_score ?? 0 }}
            </p>
          </div>
          <div class="p-3 rounded-lg border border-n-weak bg-n-solid-1">
            <p class="text-xs text-n-slate-11">
              {{ t('LIVE_VISITORS.TABLE.INTENT') }}
            </p>
            <p class="mt-1 text-sm text-n-slate-12">
              {{ visitor?.intent || '—' }}
            </p>
          </div>
        </div>

        <div v-if="summaryText" class="p-3 rounded-lg border border-n-weak bg-n-solid-1">
          <p class="text-xs font-medium text-n-slate-11">
            {{ t('LIVE_VISITORS.PANEL.SUMMARY') }}
          </p>
          <p class="mt-2 text-sm whitespace-pre-wrap text-n-slate-12">
            {{ summaryText }}
          </p>
        </div>

        <div v-if="details.journey?.length">
          <p class="mb-2 text-xs font-medium text-n-slate-11">
            {{ t('LIVE_VISITORS.PANEL.JOURNEY') }}
          </p>
          <ul class="space-y-2">
            <li
              v-for="(step, index) in details.journey"
              :key="`${step.path}-${index}`"
              class="px-3 py-2 text-sm rounded-lg border border-n-weak bg-n-solid-1 text-n-slate-12"
            >
              {{ step.name || step.path || step.url }}
            </li>
          </ul>
        </div>

        <div v-if="details.timeline?.length">
          <p class="mb-2 text-xs font-medium text-n-slate-11">
            {{ t('LIVE_VISITORS.PANEL.TIMELINE') }}
          </p>
          <ul class="space-y-2">
            <li
              v-for="(item, index) in details.timeline"
              :key="`${item.label}-${index}`"
              class="px-3 py-2 text-sm rounded-lg border border-n-weak bg-n-solid-1"
            >
              <p class="text-n-slate-12">
                {{ item.label || item.type }}
              </p>
              <p v-if="item.at" class="mt-1 text-xs text-n-slate-11">
                {{ new Date(item.at).toLocaleString() }}
              </p>
            </li>
          </ul>
        </div>
      </template>
    </div>

    <div
      v-if="conversationId"
      class="p-4 border-t border-n-weak"
    >
      <button
        type="button"
        class="inline-flex gap-2 justify-center items-center px-4 w-full h-10 text-sm font-medium text-white rounded-lg bg-n-brand hover:brightness-110"
        @click="openConversation"
      >
        <span class="i-lucide-message-circle size-4" />
        {{ t('LIVE_VISITORS.PANEL.OPEN_CONVERSATION') }}
      </button>
    </div>
  </div>
</template>
