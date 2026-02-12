import http from 'k6/http';
import { check, sleep } from 'k6';
import { Rate, Trend } from 'k6/metrics';

const errorRate = new Rate('errors');
const loginDuration = new Trend('login_duration');
const listUsersDuration = new Trend('list_users_duration');

export const options = {
  stages: [
    { duration: '30s', target: 10 },   // ramp-up
    { duration: '1m', target: 50 },    // sustain
    { duration: '30s', target: 100 },  // peak
    { duration: '30s', target: 0 },    // ramp-down
  ],
  thresholds: {
    http_req_duration: ['p(95)<500'],  // 95% requests < 500ms
    errors: ['rate<0.1'],              // error rate < 10%
  },
};

const BASE_URL = __ENV.API_URL || 'http://localhost:3000/api/v1';

export function setup() {
  const loginRes = http.post(`${BASE_URL}/auth/login`, JSON.stringify({
    email: 'admin@origami.dev',
    password: 'admin123',
  }), {
    headers: { 'Content-Type': 'application/json' },
  });

  check(loginRes, {
    'login successful': (r) => r.status === 201,
  });

  const body = JSON.parse(loginRes.body);
  return { token: body.accessToken };
}

export default function (data) {
  const headers = {
    'Content-Type': 'application/json',
    'Authorization': `Bearer ${data.token}`,
  };

  // Health check
  const healthRes = http.get(`${BASE_URL.replace('/api/v1', '')}/health`);
  check(healthRes, {
    'health check OK': (r) => r.status === 200,
  });
  errorRate.add(healthRes.status !== 200);

  // List users
  const startList = Date.now();
  const listRes = http.get(`${BASE_URL}/users`, { headers });
  listUsersDuration.add(Date.now() - startList);
  check(listRes, {
    'list users OK': (r) => r.status === 200,
  });
  errorRate.add(listRes.status !== 200);

  sleep(1);
}

export function handleSummary(data) {
  return {
    'stdout': textSummary(data, { indent: ' ', enableColors: true }),
    'load-test-results.json': JSON.stringify(data),
  };
}
