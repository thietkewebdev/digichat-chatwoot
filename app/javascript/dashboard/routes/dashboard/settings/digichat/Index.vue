<script setup>
import { computed, onMounted, ref } from 'vue';
import DigichatSettingsAPI from 'dashboard/api/digichatSettings';

const loading = ref(true);
const saving = ref(false);
const provisioning = ref(false);
const error = ref('');
const settings = ref({ provisioned: false });
const domains = ref('');

const embedSnippet = computed(() => settings.value.embed_snippet || '');
const onboarding = computed(() => settings.value.onboarding || null);

const load = async () => {
  loading.value = true;
  error.value = '';
  try {
    const { data } = await DigichatSettingsAPI.get();
    settings.value = data;
    domains.value = (data.allowed_domains || []).join(', ');
  } catch (e) {
    error.value = e?.response?.data?.error || 'Failed to load DigiChat settings';
  } finally {
    loading.value = false;
  }
};

const provision = async () => {
  provisioning.value = true;
  error.value = '';
  try {
    const { data } = await DigichatSettingsAPI.provision();
    settings.value = { ...settings.value, ...data, provisioned: true };
    await load();
  } catch (e) {
    error.value = e?.response?.data?.error || 'Provisioning failed';
  } finally {
    provisioning.value = false;
  }
};

const save = async () => {
  saving.value = true;
  error.value = '';
  try {
    const allowed_domains = domains.value
      .split(',')
      .map(value => value.trim())
      .filter(Boolean);
    const { data } = await DigichatSettingsAPI.update({ allowed_domains });
    settings.value = data;
    domains.value = (data.allowed_domains || []).join(', ');
  } catch (e) {
    error.value = e?.response?.data?.error || 'Save failed';
  } finally {
    saving.value = false;
  }
};

const copyEmbed = async () => {
  if (!embedSnippet.value) return;
  await navigator.clipboard.writeText(embedSnippet.value);
};

onMounted(load);
</script>

<template>
  <div class="flex flex-col gap-6 p-6 max-w-3xl">
    <div>
      <h1 class="text-xl font-semibold text-n-slate-12">
        {{ $t('DIGICHAT_SETTINGS.TITLE') }}
      </h1>
      <p class="text-sm text-n-slate-11 mt-1">
        {{ $t('DIGICHAT_SETTINGS.DESCRIPTION') }}
      </p>
    </div>

    <p v-if="error" class="text-sm text-n-ruby-11">{{ error }}</p>

    <div v-if="loading" class="text-sm text-n-slate-11">
      {{ $t('DIGICHAT_SETTINGS.LOADING') }}
    </div>

    <template v-else-if="!settings.provisioned">
      <p class="text-sm text-n-slate-11">
        {{ $t('DIGICHAT_SETTINGS.NOT_PROVISIONED') }}
      </p>
      <button
        class="button nice rounded-md"
        type="button"
        :disabled="provisioning"
        @click="provision"
      >
        {{ provisioning ? $t('DIGICHAT_SETTINGS.PROVISIONING') : $t('DIGICHAT_SETTINGS.PROVISION') }}
      </button>
    </template>

    <template v-else>
      <div v-if="onboarding" class="text-sm text-n-slate-11">
        {{ $t('DIGICHAT_SETTINGS.ONBOARDING', { percent: onboarding.progress_percent || 0 }) }}
      </div>

      <div>
        <label class="block text-sm font-medium text-n-slate-12 mb-2">
          {{ $t('DIGICHAT_SETTINGS.EMBED_LABEL') }}
        </label>
        <textarea
          class="w-full rounded-md border border-n-weak bg-n-solid-2 p-3 text-xs font-mono"
          rows="3"
          readonly
          :value="embedSnippet"
        />
        <button class="button small mt-2" type="button" @click="copyEmbed">
          {{ $t('DIGICHAT_SETTINGS.COPY_EMBED') }}
        </button>
      </div>

      <div>
        <label class="block text-sm font-medium text-n-slate-12 mb-2">
          {{ $t('DIGICHAT_SETTINGS.DOMAINS_LABEL') }}
        </label>
        <input
          v-model="domains"
          class="w-full rounded-md border border-n-weak bg-n-solid-2 p-2 text-sm"
          type="text"
          :placeholder="$t('DIGICHAT_SETTINGS.DOMAINS_PLACEHOLDER')"
        />
        <p class="text-xs text-n-slate-11 mt-1">
          {{ $t('DIGICHAT_SETTINGS.DOMAINS_HINT') }}
        </p>
      </div>

      <button
        class="button nice rounded-md"
        type="button"
        :disabled="saving"
        @click="save"
      >
        {{ saving ? $t('DIGICHAT_SETTINGS.SAVING') : $t('DIGICHAT_SETTINGS.SAVE') }}
      </button>
    </template>
  </div>
</template>
