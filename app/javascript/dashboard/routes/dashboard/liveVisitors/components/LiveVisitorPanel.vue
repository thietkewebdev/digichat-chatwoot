<script setup>
import { computed, ref, watch } from 'vue';
import { useI18n } from 'vue-i18n';
import { useRouter } from 'vue-router';
import { useAccount } from 'dashboard/composables/useAccount';
import { useAlert } from 'dashboard/composables';
import LiveVisitorsAPI from 'dashboard/api/liveVisitors';
import Spinner from 'dashboard/components-next/spinner/Spinner.vue';

const VISITOR_TAGS = ['VIP', 'Lead', 'Customer', 'Enterprise', 'Spam'];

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

const emit = defineEmits(['close', 'updated', 'refresh']);

const { t } = useI18n();
const router = useRouter();
const { accountId } = useAccount();

const isSaving = ref(false);
const isSending = ref(false);
const notesDraft = ref('');

watch(
  () => props.visitor,
  visitor => {
    notesDraft.value = visitor?.operator_notes || '';
  },
  { immediate: true }
);

const chatwootLink = computed(() => props.details?.chatwootLink || null);

const conversationId = computed(() => {
  return (
    chatwootLink.value?.link?.chatwoot_conversation_id ||
    chatwootLink.value?.match_detail?.conversation_id ||
    null
  );
});

const contactId = computed(() => {
  return (
    chatwootLink.value?.link?.chatwoot_contact_id ||
    chatwootLink.value?.match_detail?.contact_id ||
    null
  );
});

const linkStatus = computed(() => chatwootLink.value?.status || 'not_linked');

const linkStatusLabel = computed(() => {
  const key = `LIVE_VISITORS.PANEL.LINK_STATUS.${linkStatus.value.toUpperCase()}`;
  const translated = t(key);
  return translated === key ? linkStatus.value : translated;
});

const summaryText = computed(() => {
  const summary = props.details?.summary;
  if (!summary) return null;
  if (typeof summary === 'string') return summary;
  return summary.recommendation || summary.intent || null;
});

const visitorTags = computed(() => {
  return Array.isArray(props.visitor?.tags) ? props.visitor.tags : [];
});

const siteParams = () => ({
  site_id: props.visitor?.site_id,
});

const applyVisitorUpdate = data => {
  const updated = data?.visitor || data;
  if (updated?.visitor_id) {
    emit('updated', updated);
  }
};

const toggleFavorite = async () => {
  if (!props.visitor || isSaving.value) return;

  isSaving.value = true;
  try {
    const { data } = await LiveVisitorsAPI.setFavorite(
      props.visitor.visitor_id,
      {
        ...siteParams(),
        favorite: !props.visitor.is_favorite,
      }
    );
    applyVisitorUpdate(data);
    useAlert(t('LIVE_VISITORS.PANEL.FAVORITE_SAVED'));
  } catch (error) {
    useAlert(error?.response?.data?.error || t('LIVE_VISITORS.PANEL.ACTION_ERROR'));
  } finally {
    isSaving.value = false;
  }
};

const toggleTag = async tag => {
  if (!props.visitor || isSaving.value) return;

  const current = new Set(visitorTags.value);
  if (current.has(tag)) current.delete(tag);
  else current.add(tag);

  isSaving.value = true;
  try {
    const { data } = await LiveVisitorsAPI.setTags(props.visitor.visitor_id, {
      ...siteParams(),
      tags: [...current],
    });
    applyVisitorUpdate(data);
  } catch (error) {
    useAlert(error?.response?.data?.error || t('LIVE_VISITORS.PANEL.ACTION_ERROR'));
  } finally {
    isSaving.value = false;
  }
};

const saveNotes = async () => {
  if (!props.visitor || isSaving.value) return;

  isSaving.value = true;
  try {
    const { data } = await LiveVisitorsAPI.setNotes(props.visitor.visitor_id, {
      ...siteParams(),
      notes: notesDraft.value,
    });
    applyVisitorUpdate(data);
    useAlert(t('LIVE_VISITORS.PANEL.NOTES_SAVED'));
  } catch (error) {
    useAlert(error?.response?.data?.error || t('LIVE_VISITORS.PANEL.ACTION_ERROR'));
  } finally {
    isSaving.value = false;
  }
};

const copySummary = async () => {
  const lines = [
    t('LIVE_VISITORS.PANEL.TITLE'),
    props.visitor?.current_url,
    `${t('LIVE_VISITORS.TABLE.SCORE')}: ${props.visitor?.visitor_score ?? 0}`,
    `${t('LIVE_VISITORS.TABLE.INTENT')}: ${props.visitor?.intent || '—'}`,
    summaryText.value,
  ].filter(Boolean);

  try {
    await navigator.clipboard.writeText(lines.join('\n'));
    useAlert(t('LIVE_VISITORS.PANEL.COPY_SUCCESS'));
  } catch {
    useAlert(t('LIVE_VISITORS.PANEL.COPY_ERROR'));
  }
};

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

const openContact = () => {
  if (!contactId.value) return;

  router.push({
    name: 'contacts_edit',
    params: {
      accountId: accountId.value,
      contactId: contactId.value,
    },
  });
  emit('close');
};

const sendToChatwoot = async () => {
  if (!props.visitor || isSending.value) return;

  isSending.value = true;
  try {
    await LiveVisitorsAPI.sendToChatwoot(props.visitor.visitor_id, siteParams());
    useAlert(t('LIVE_VISITORS.PANEL.SENT_TO_CHATWOOT'));
    emit('refresh');
  } catch (error) {
    useAlert(error?.response?.data?.error || t('LIVE_VISITORS.PANEL.ACTION_ERROR'));
  } finally {
    isSending.value = false;
  }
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
        <div class="flex gap-2 items-center">
          <h2 class="text-base font-semibold text-n-slate-12">
            {{ t('LIVE_VISITORS.PANEL.TITLE') }}
          </h2>
          <button
            type="button"
            class="p-1 rounded-lg text-n-slate-11 hover:bg-n-alpha-2"
            :class="{ 'text-n-amber-11': visitor?.is_favorite }"
            :disabled="isSaving"
            :aria-label="t('LIVE_VISITORS.PANEL.FAVORITE')"
            @click="toggleFavorite"
          >
            <span
              class="size-4"
              :class="visitor?.is_favorite ? 'i-lucide-star text-n-amber-11' : 'i-lucide-star'"
            />
          </button>
        </div>
        <p v-if="visitor" class="mt-1 text-xs truncate text-n-slate-11">
          {{ visitor.current_url }}
        </p>
        <p class="mt-1 text-xs text-n-slate-11">
          {{ linkStatusLabel }}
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

        <div>
          <p class="mb-2 text-xs font-medium text-n-slate-11">
            {{ t('LIVE_VISITORS.PANEL.TAGS') }}
          </p>
          <div class="flex flex-wrap gap-2">
            <button
              v-for="tag in VISITOR_TAGS"
              :key="tag"
              type="button"
              class="px-2 py-1 text-xs rounded-full border border-n-weak"
              :class="
                visitorTags.includes(tag)
                  ? 'bg-n-brand text-white border-transparent'
                  : 'text-n-slate-11 hover:bg-n-alpha-2'
              "
              :disabled="isSaving"
              @click="toggleTag(tag)"
            >
              {{ tag }}
            </button>
          </div>
        </div>

        <div>
          <p class="mb-2 text-xs font-medium text-n-slate-11">
            {{ t('LIVE_VISITORS.PANEL.NOTES') }}
          </p>
          <textarea
            v-model="notesDraft"
            rows="3"
            class="w-full px-3 py-2 text-sm rounded-lg border outline-none border-n-weak bg-n-solid-1 text-n-slate-12"
            :placeholder="t('LIVE_VISITORS.PANEL.NOTES_PLACEHOLDER')"
          />
          <button
            type="button"
            class="mt-2 px-3 h-8 text-xs font-medium rounded-lg border border-n-weak text-n-slate-12 hover:bg-n-alpha-2"
            :disabled="isSaving"
            @click="saveNotes"
          >
            {{ t('LIVE_VISITORS.PANEL.SAVE_NOTES') }}
          </button>
        </div>

        <div
          v-if="summaryText"
          class="p-3 rounded-lg border border-n-weak bg-n-solid-1"
        >
          <div class="flex justify-between items-center gap-2">
            <p class="text-xs font-medium text-n-slate-11">
              {{ t('LIVE_VISITORS.PANEL.SUMMARY') }}
            </p>
            <button
              type="button"
              class="text-xs text-n-brand hover:underline"
              @click="copySummary"
            >
              {{ t('LIVE_VISITORS.PANEL.COPY_SUMMARY') }}
            </button>
          </div>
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

    <div class="p-4 space-y-2 border-t border-n-weak">
      <button
        v-if="conversationId"
        type="button"
        class="inline-flex gap-2 justify-center items-center px-4 w-full h-10 text-sm font-medium text-white rounded-lg bg-n-brand hover:brightness-110"
        @click="openConversation"
      >
        <span class="i-lucide-message-circle size-4" />
        {{ t('LIVE_VISITORS.PANEL.OPEN_CONVERSATION') }}
      </button>
      <button
        v-else-if="contactId"
        type="button"
        class="inline-flex gap-2 justify-center items-center px-4 w-full h-10 text-sm font-medium rounded-lg border border-n-weak text-n-slate-12 hover:bg-n-alpha-2"
        @click="openContact"
      >
        <span class="i-lucide-user size-4" />
        {{ t('LIVE_VISITORS.PANEL.OPEN_CONTACT') }}
      </button>
      <button
        v-else
        type="button"
        class="inline-flex gap-2 justify-center items-center px-4 w-full h-10 text-sm font-medium text-white rounded-lg bg-n-brand hover:brightness-110 disabled:opacity-60"
        :disabled="isSending"
        @click="sendToChatwoot"
      >
        <span class="i-lucide-user-plus size-4" />
        {{ isSending ? t('LIVE_VISITORS.PANEL.SENDING') : t('LIVE_VISITORS.PANEL.SEND_TO_CHATWOOT') }}
      </button>
    </div>
  </div>
</template>
