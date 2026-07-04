/* global axios */
import ApiClient from './ApiClient';

class LiveVisitorsAPI extends ApiClient {
  constructor() {
    super('live_visitors', { accountScoped: true });
  }

  getOnline(params = {}) {
    return axios.get(this.url, { params });
  }

  getStats() {
    return axios.get(`${this.url}/stats`);
  }

  getRealtimeToken() {
    return axios.get(`${this.url}/realtime_token`);
  }

  getVisitor(visitorId, params = {}) {
    return axios.get(`${this.url}/${visitorId}`, { params });
  }

  getJourney(visitorId, params = {}) {
    return axios.get(`${this.url}/${visitorId}/journey`, { params });
  }

  getTimeline(visitorId, params = {}) {
    return axios.get(`${this.url}/${visitorId}/timeline`, { params });
  }

  getSummary(visitorId, params = {}) {
    return axios.get(`${this.url}/${visitorId}/summary`, { params });
  }

  getChatwootLink(visitorId, params = {}) {
    return axios.get(`${this.url}/${visitorId}/chatwoot_link`, { params });
  }

  setFavorite(visitorId, params = {}) {
    return axios.patch(`${this.url}/${visitorId}/favorite`, params);
  }

  setTags(visitorId, params = {}) {
    return axios.patch(`${this.url}/${visitorId}/tags`, params);
  }

  setNotes(visitorId, params = {}) {
    return axios.patch(`${this.url}/${visitorId}/notes`, params);
  }

  sendToChatwoot(visitorId, params = {}) {
    return axios.post(`${this.url}/${visitorId}/send_to_chatwoot`, params);
  }
}

export default new LiveVisitorsAPI();
