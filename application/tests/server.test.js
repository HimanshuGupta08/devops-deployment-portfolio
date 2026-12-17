const {
  test,
  before,
  after
} = require("node:test");

const assert = require("node:assert/strict");
const { createServer } = require("../src/server");

let server;
let baseUrl;

before(async () => {
  server = createServer();

  await new Promise(resolve => {
    server.listen(0, "127.0.0.1", resolve);
  });

  baseUrl = `http://127.0.0.1:${server.address().port}`;
});

after(async () => {
  await new Promise(resolve => server.close(resolve));
});

test("Application overview returns HTTP 200", async () => {
  const response = await fetch(baseUrl);
  assert.equal(response.status, 200);

  const data = await response.json();
  assert.equal(data.application, "DevOps Demo API");
});

test("Health endpoint returns healthy status", async () => {
  const response = await fetch(`${baseUrl}/health`);
  assert.equal(response.status, 200);

  const data = await response.json();
  assert.equal(data.status, "healthy");
});

test("Readiness endpoint returns ready status", async () => {
  const response = await fetch(`${baseUrl}/ready`);
  assert.equal(response.status, 200);

  const data = await response.json();
  assert.equal(data.status, "ready");
});

test("Application info contains version", async () => {
  const response = await fetch(`${baseUrl}/api/info`);
  assert.equal(response.status, 200);

  const data = await response.json();
  assert.ok(data.version);
  assert.ok(data.uptime_seconds >= 0);
});

test("Metrics endpoint exposes Prometheus metrics", async () => {
  const response = await fetch(`${baseUrl}/metrics`);
  assert.equal(response.status, 200);

  const body = await response.text();

  assert.match(body, /app_http_requests_total/);
  assert.match(body, /app_uptime_seconds/);
  assert.match(body, /app_memory_usage_bytes/);
});

test("Unknown endpoint returns HTTP 404", async () => {
  const response = await fetch(`${baseUrl}/unknown`);
  assert.equal(response.status, 404);
});

test("Unsupported HTTP method returns HTTP 405", async () => {
  const response = await fetch(baseUrl, {
    method: "POST"
  });

  assert.equal(response.status, 405);
});
