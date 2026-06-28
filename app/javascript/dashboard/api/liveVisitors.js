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
}

export default new LiveVisitorsAPI();
