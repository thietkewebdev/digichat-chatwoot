<script setup>
import { useI18n } from 'vue-i18n';
import { debounce } from '@chatwoot/utils';
import { ref, watch } from 'vue';

import { useLiveVisitors } from 'dashboard/composables/useLiveVisitors';
import Spinner from 'dashboard/components-next/spinner/Spinner.vue';
import LiveVisitorsStats from './components/LiveVisitorsStats.vue';
import LiveVisitorsTable from './components/LiveVisitorsTable.vue';
import LiveVisitorPanel from './components/LiveVisitorPanel.vue';

const { t } = useI18n();

const {
  visitors,
  stats,
  total,
  isLoading,
  isRefreshing,
  error,
  search,
  selectedVisitor,
  visitorDetails,
  isLoadingDetails,
  fetchOnline,
  loadVisitorDetails,
  reloadSelectedVisitor,
  closeVisitorPanel,
  updateVisitorInList,
} = useLiveVisitors();

const searchInput = ref(search.value);

const applySearch = debounce(value => {
  search.value = value;
}, 300);

watch(searchInput, value => {
  applySearch(value);
});

const handleRefresh = () => {
  fetchOnline({ silent: true });
};
</script>

<template>
  <div class="flex w-full h-full min-h-0 overflow-hidden bg-n-background">
    <div class="flex flex-col flex-1 min-w-0 min-h-0">
      <div
        class="flex flex-col gap-3 px-6 py-4 border-b border-n-weak sm:flex-row sm:items-center sm:justify-between"
      >
        <div>
          <div class="flex gap-2 items-center">
            <h1 class="text-xl font-semibold text-n-slate-12">
              {{ t('LIVE_VISITORS.TITLE') }}
            </h1>
            <span
              class="inline-flex gap-1.5 items-center px-2 py-0.5 text-xs font-medium rounded-full bg-n-teal-3 text-n-teal-11"
            >
              <span class="relative flex size-2">
                <span
                  class="inline-flex absolute w-full h-full rounded-full opacity-75 animate-ping bg-n-teal-9"
                />
                <span class="inline-flex relative rounded-full size-2 bg-n-teal-9" />
              </span>
              {{ t('LIVE_VISITORS.LIVE') }}
            </span>
          </div>
          <p class="text-sm text-n-slate-11 mt-1">
            {{ t('LIVE_VISITORS.DESCRIPTION') }}
          </p>
        </div>
        <button
          type="button"
          class="inline-flex gap-2 items-center px-4 h-10 text-sm font-medium rounded-lg border border-n-weak text-n-slate-12 hover:bg-n-alpha-2"
          :disabled="isRefreshing"
          @click="handleRefresh"
        >
          <span
            class="i-lucide-refresh-cw size-4"
            :class="{ 'animate-spin': isRefreshing }"
          />
          {{ t('LIVE_VISITORS.REFRESH') }}
        </button>
      </div>

      <LiveVisitorsStats :stats="stats" />

      <div
        class="flex gap-3 items-center px-6 py-3 border-y border-n-weak bg-n-solid-1"
      >
        <div
          class="flex flex-1 gap-2 items-center px-3 h-9 rounded-lg border border-n-weak bg-n-background"
        >
          <span class="i-lucide-search size-4 text-n-slate-11" />
          <input
            v-model="searchInput"
            type="search"
            class="flex-1 min-w-0 text-sm bg-transparent outline-none text-n-slate-12 placeholder:text-n-slate-11"
            :placeholder="t('LIVE_VISITORS.SEARCH_PLACEHOLDER')"
          />
        </div>
        <p class="text-xs whitespace-nowrap text-n-slate-11">
          {{ t('LIVE_VISITORS.SHOWING', { count: visitors.length, total }) }}
        </p>
      </div>

      <div v-if="isLoading" class="flex flex-1 justify-center items-center">
        <Spinner />
      </div>

      <div
        v-else-if="error"
        class="flex flex-col flex-1 gap-3 justify-center items-center px-6 text-center"
      >
        <p class="text-sm text-n-ruby-11">
          {{ error }}
        </p>
        <p class="text-xs text-n-slate-11">
          {{ t('LIVE_VISITORS.CONFIG_HINT') }}
        </p>
        <button
          type="button"
          class="px-4 h-9 text-sm font-medium text-white rounded-lg bg-n-brand hover:brightness-110"
          @click="fetchOnline()"
        >
          {{ t('LIVE_VISITORS.RETRY') }}
        </button>
      </div>

      <LiveVisitorsTable
        v-else
        :visitors="visitors"
        :selected-visitor-id="selectedVisitor?.visitor_id"
        @select="loadVisitorDetails"
      />
    </div>

    <LiveVisitorPanel
      v-if="selectedVisitor"
      :visitor="selectedVisitor"
      :details="visitorDetails"
      :is-loading="isLoadingDetails"
      @close="closeVisitorPanel"
      @updated="updateVisitorInList"
      @refresh="reloadSelectedVisitor"
    />
  </div>
</template>
