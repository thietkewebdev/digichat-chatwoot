import { ref, onMounted, onUnmounted, watch } from 'vue';
import { useIntervalFn, useDocumentVisibility } from '@vueuse/core';
import LiveVisitorsAPI from 'dashboard/api/liveVisitors';

const POLL_INTERVAL_MS = 5000;

export function useLiveVisitors() {
  const visitors = ref([]);
  const stats = ref(null);
  const total = ref(0);
  const isLoading = ref(false);
  const isRefreshing = ref(false);
  const error = ref(null);
  const search = ref('');
  const selectedVisitor = ref(null);
  const visitorDetails = ref(null);
  const isLoadingDetails = ref(false);

  const fetchOnline = async ({ silent = false } = {}) => {
    if (!silent) isLoading.value = true;
    else isRefreshing.value = true;

    try {
      error.value = null;
      const [{ data: onlineData }, { data: statsData }] = await Promise.all([
        LiveVisitorsAPI.getOnline({
          search: search.value.trim() || undefined,
          limit: 200,
        }),
        LiveVisitorsAPI.getStats(),
      ]);

      visitors.value = onlineData.visitors || [];
      total.value = onlineData.total ?? visitors.value.length;
      stats.value = statsData.stats || statsData;
    } catch (err) {
      error.value =
        err?.response?.data?.error ||
        err?.message ||
        'Failed to load live visitors';
    } finally {
      isLoading.value = false;
      isRefreshing.value = false;
    }
  };

  const loadVisitorDetails = async visitor => {
    if (!visitor?.visitor_id || !visitor?.site_id) return;

    selectedVisitor.value = visitor;
    isLoadingDetails.value = true;
    visitorDetails.value = null;

    try {
      const [journeyRes, timelineRes, summaryRes, linkRes] = await Promise.all([
        LiveVisitorsAPI.getJourney(visitor.visitor_id, {
          site_id: visitor.site_id,
        }),
        LiveVisitorsAPI.getTimeline(visitor.visitor_id, {
          site_id: visitor.site_id,
        }),
        LiveVisitorsAPI.getSummary(visitor.visitor_id, {
          site_id: visitor.site_id,
        }),
        LiveVisitorsAPI.getChatwootLink(visitor.visitor_id, {
          site_id: visitor.site_id,
        }),
      ]);

      visitorDetails.value = {
        journey: journeyRes.data.journey || [],
        timeline: timelineRes.data.timeline || [],
        summary: summaryRes.data.summary || null,
        chatwootLink: linkRes.data || null,
      };
    } catch (err) {
      visitorDetails.value = {
        error:
          err?.response?.data?.error ||
          err?.message ||
          'Failed to load visitor details',
      };
    } finally {
      isLoadingDetails.value = false;
    }
  };

  const reloadSelectedVisitor = () => {
    if (selectedVisitor.value) loadVisitorDetails(selectedVisitor.value);
  };

  const closeVisitorPanel = () => {
    selectedVisitor.value = null;
    visitorDetails.value = null;
  };

  const { pause, resume } = useIntervalFn(
    () => fetchOnline({ silent: true }),
    POLL_INTERVAL_MS
  );

  const visibility = useDocumentVisibility();

  onMounted(() => {
    fetchOnline();
    resume();
  });

  onUnmounted(() => {
    pause();
  });

  watch(search, () => {
    fetchOnline({ silent: true });
  });

  watch(visibility, state => {
    if (state === 'visible') {
      fetchOnline({ silent: true });
      resume();
    } else {
      pause();
    }
  });

  const updateVisitorInList = updatedVisitor => {
    if (!updatedVisitor?.visitor_id) return;

    const index = visitors.value.findIndex(
      item =>
        item.visitor_id === updatedVisitor.visitor_id &&
        item.site_id === updatedVisitor.site_id
    );
    if (index === -1) return;

    visitors.value[index] = { ...visitors.value[index], ...updatedVisitor };

    if (
      selectedVisitor.value?.visitor_id === updatedVisitor.visitor_id &&
      selectedVisitor.value?.site_id === updatedVisitor.site_id
    ) {
      selectedVisitor.value = { ...selectedVisitor.value, ...updatedVisitor };
    }
  };

  return {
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
  };
}
