import { frontendURL } from '../../../helper/URLHelper';
import LiveVisitors from './LiveVisitors.vue';

export const routes = [
  {
    path: frontendURL('accounts/:accountId/live-visitors'),
    name: 'live_visitors_index',
    component: LiveVisitors,
    meta: {
      permissions: ['administrator', 'agent', 'custom_role'],
    },
  },
];
