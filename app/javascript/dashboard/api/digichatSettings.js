/* global axios */
import ApiClient from './ApiClient';

class DigichatSettingsAPI extends ApiClient {
  constructor() {
    super('digichat_tracker/settings', { accountScoped: true });
  }

  get() {
    return axios.get(this.url);
  }

  update(payload) {
    return axios.patch(this.url, payload);
  }

  provision() {
    return axios.post(`${this.url}/provision`);
  }
}

export default new DigichatSettingsAPI();
