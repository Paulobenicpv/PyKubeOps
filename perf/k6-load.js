import http from 'k6/http';
import { sleep, check } from 'k6';
import { Trend, Rate } from 'k6/metrics';

export const options = {
  stages: [
    { duration: '2m', target: 20 },
    { duration: '3m', target: 50 },
    { duration: '2m', target: 0 },
  ],
  thresholds: {
    http_req_duration: ['p(95)<500'],
    http_req_failed: ['rate<0.02'],
  },
};

const BASE = __ENV.BASE_URL || 'http://localhost:8080';
const T = new Trend('latency');
const ERR = new Rate('errors');

export default function () {
  const r = http.get(`${BASE}/`);
  T.add(r.timings.duration);
  ERR.add(r.status !== 200);
  check(r, { '200': (res) => res.status === 200 });
  sleep(1);
}
