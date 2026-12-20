import test from "node:test";
import assert from "node:assert/strict";
import { handleRequest, evaluateMatch } from "../src/index.js";
import { PROPERTIES, CUSTOMER_REQUESTS } from "../src/fixtures.js";

function makeRequest(path = "/v1/chat", body = { message: "یک دفتر اداری در ونک می‌خواهم" }, token = "test-owner-token") {
  return new Request(`https://test.invalid${path}`, {
    method: "POST",
    headers: { authorization: `Bearer ${token}`, "content-type": "application/json" },
    body: JSON.stringify(body),
  });
}

function makeEnv(overrides = {}) {
  const values = new Map();
  return {
    OWNER_TEST_TOKEN: "test-owner-token",
    CLOUDFLARE_ACCOUNT_ID: "0123456789abcdef0123456789abcdef",
    CLOUDFLARE_API_TOKEN: "test-cloudflare-token",
    AI_PROVIDER: "cloudflare-workers-ai",
    AI_MODEL: "@cf/zai-org/glm-4.7-flash",
    AI_TEST_LIMITS: {
      async get(key) { return values.get(key) ?? null; },
      async put(key, value) { values.set(key, value); },
    },
    ...overrides,
  };
}


function installMockCloudflare(t, structuredOutput, assertRequest = () => {}) {
  const originalFetch = globalThis.fetch;
  t.after(() => { globalThis.fetch = originalFetch; });
  globalThis.fetch = async (url, options) => {
    assert.equal(
      url,
      "https://api.cloudflare.com/client/v4/accounts/0123456789abcdef0123456789abcdef/ai/v1/chat/completions",
    );
    assert.equal(options.headers.authorization, "Bearer test-cloudflare-token");
    const requestBody = JSON.parse(options.body);
    assert.equal(requestBody.model, "@cf/zai-org/glm-4.7-flash");
    assert.equal(requestBody.stream, false);
    assert.equal(requestBody.store, false);
    assert.equal(requestBody.response_format.type, "json_schema");
    assert.equal(requestBody.response_format.json_schema.name, "hosseini_request");
    assert.equal(JSON.stringify(requestBody).includes("PROPERTY-TEST-001"), false);
    assert.equal(JSON.stringify(requestBody).includes("test-cloudflare-token"), false);
    assertRequest(requestBody);
    return new Response(JSON.stringify({
      model: "@cf/zai-org/glm-4.7-flash",
      choices: [{ message: { role: "assistant", content: JSON.stringify(structuredOutput) } }],
    }), { status: 200, headers: { "content-type": "application/json" } });
  };
}

test("health endpoint identifies the isolated synthetic environment", async () => {
  const response = await handleRequest(new Request("https://test.invalid/health"), makeEnv());
  assert.equal(response.status, 200);
  const payload = await response.json();
  assert.equal(payload.environment, "synthetic-only");
  assert.equal(payload.provider, "cloudflare-workers-ai");
  assert.equal(payload.model, "@cf/zai-org/glm-4.7-flash");
  assert.equal(payload.provider_configured, true);
});

test("chat endpoint rejects missing or invalid owner token", async () => {
  const response = await handleRequest(makeRequest("/v1/chat", { message: "یک درخواست ساختگی" }, "wrong-token"), makeEnv());
  assert.equal(response.status, 401);
});

test("chat endpoint rejects Iranian mobile numbers and emails in test prompts", async () => {
  const response = await handleRequest(
    makeRequest("/v1/chat", { message: "شماره 09123456789 را جست‌وجو کن" }),
    makeEnv(),
  );
  assert.equal(response.status, 422);
});

test("chat endpoint rejects Persian and Arabic-Indic mobile digits before model invocation", async () => {
  for (const message of [
    "شماره ۰۹۱۲۳۴۵۶۷۸۹ را جست‌وجو کن",
    "شماره ٠٩١٢٣٤٥٦٧٨٩ را جست‌وجو کن",
  ]) {
    const response = await handleRequest(makeRequest("/v1/chat", { message }), makeEnv());
    assert.equal(response.status, 422);
  }
});

test("chat endpoint rejects oversized messages before model invocation", async () => {
  const response = await handleRequest(
    makeRequest("/v1/chat", { message: "الف".repeat(1300) }),
    makeEnv(),
  );
  assert.equal(response.status, 413);
});

test("streaming request body cap rejects oversized bodies without Content-Length", async () => {
  const chunks = [
    new TextEncoder().encode('{"message":"'),
    new TextEncoder().encode("x".repeat(5000)),
    new TextEncoder().encode('"}'),
  ];
  const body = new ReadableStream({
    start(controller) {
      for (const chunk of chunks) controller.enqueue(chunk);
      controller.close();
    },
  });
  const request = new Request("https://test.invalid/v1/chat", {
    method: "POST",
    headers: {
      authorization: "Bearer test-owner-token",
      "content-type": "application/json",
    },
    body,
    duplex: "half",
  });
  assert.equal(request.headers.get("content-length"), null);
  const response = await handleRequest(request, makeEnv());
  assert.equal(response.status, 413);
  assert.deepEqual(await response.json(), { error: "request_too_large" });
});

test("Worker does not expose wildcard browser CORS access", async () => {
  const response = await handleRequest(
    new Request("https://test.invalid/v1/chat", { method: "OPTIONS" }),
    makeEnv(),
  );
  assert.equal(response.status, 204);
  assert.equal(response.headers.get("access-control-allow-origin"), null);
  assert.equal(response.headers.get("access-control-allow-headers"), null);
});

test("daily request allowance blocks after the configured cap", async () => {
  const values = new Map();
  const env = makeEnv({
    AI_TEST_LIMITS: {
      async get(key) { return values.get(key) ?? "40"; },
      async put(key, value) { values.set(key, value); },
    },
  });
  const response = await handleRequest(makeRequest(), env);
  assert.equal(response.status, 429);
});

test("Cloudflare structured output drives bounded synthetic property search", async (t) => {
  installMockCloudflare(t, {
    intent: "property_search",
    neighborhood: "ونک",
    property_type: "اداری",
    transaction: "sale",
    min_area: 140,
    max_area: 160,
    max_price_toman: 80_000_000_000,
    person_name: null,
    person_role: null,
    customer_name: null,
    required_features: [],
    clarification_question: null,
  }, (requestBody) => {
    assert.equal(requestBody.messages.at(-1).content, "یک دفتر اداری در ونک می‌خواهم");
    assert.equal(requestBody.max_completion_tokens, 500);
  });
  const response = await handleRequest(makeRequest(), makeEnv());
  assert.equal(response.status, 200);
  const payload = await response.json();
  assert.equal(payload.mode, "real_model_synthetic");
  assert.equal(payload.provider, "cloudflare-workers-ai");
  assert.equal(payload.model, "@cf/zai-org/glm-4.7-flash");
  assert.equal(payload.records.length, 1);
  assert.equal(payload.records[0].id, "PROPERTY-TEST-001");
});

test("Cloudflare structured output drives bounded synthetic people search", async (t) => {
  installMockCloudflare(t, {
    intent: "people_search",
    neighborhood: null,
    property_type: null,
    transaction: null,
    min_area: null,
    max_area: null,
    max_price_toman: null,
    person_name: "کامران احمدی",
    person_role: "owner",
    customer_name: null,
    required_features: [],
    clarification_question: null,
  }, (requestBody) => {
    assert.equal(requestBody.messages.at(-1).content, "مالک کامران احمدی را پیدا کن");
  });
  const response = await handleRequest(
    makeRequest("/v1/chat", { message: "مالک کامران احمدی را پیدا کن" }),
    makeEnv(),
  );
  assert.equal(response.status, 200);
  const payload = await response.json();
  assert.equal(payload.intent, "people_search");
  assert.deepEqual(payload.records.map((person) => person.id), ["PERSON-TEST-002"]);
});

test("Cloudflare structured output drives deterministic customer matching with pass and unknown evidence", async (t) => {
  installMockCloudflare(t, {
    intent: "matching",
    neighborhood: null,
    property_type: null,
    transaction: null,
    min_area: null,
    max_area: null,
    max_price_toman: null,
    person_name: null,
    person_role: null,
    customer_name: "نازنین رضایی",
    required_features: ["elevator"],
    clarification_question: null,
  }, (requestBody) => {
    assert.equal(requestBody.messages.at(-1).content, "نیاز مشتری ساختگی نازنین رضایی را با ملک‌ها تطبیق بده");
  });
  const response = await handleRequest(
    makeRequest("/v1/chat", { message: "نیاز مشتری ساختگی نازنین رضایی را با ملک‌ها تطبیق بده" }),
    makeEnv(),
  );
  assert.equal(response.status, 200);
  const payload = await response.json();
  assert.equal(payload.intent, "matching");
  assert.deepEqual(payload.records.map((item) => item.eligibility), ["pass", "unknown"]);
  assert.equal(payload.records[0].checks.find((check) => check.criterion === "پارکینگ").state, "pass");
  assert.equal(payload.records[0].checks.find((check) => check.criterion === "آسانسور").state, "pass");
  assert.equal(payload.records[1].checks.find((check) => check.criterion === "پارکینگ").state, "unknown");
  assert.equal(payload.records[1].checks.find((check) => check.criterion === "آسانسور").state, "pass");
});

test("missing Cloudflare credentials fail closed without calling the provider", async (t) => {
  const originalFetch = globalThis.fetch;
  t.after(() => { globalThis.fetch = originalFetch; });
  globalThis.fetch = async () => { throw new Error("provider must not be called"); };
  const env = makeEnv({ CLOUDFLARE_API_TOKEN: undefined });
  const response = await handleRequest(makeRequest(), env);
  assert.equal(response.status, 503);
  assert.deepEqual(await response.json(), { error: "model_not_configured" });
});

test("Cloudflare rate limits are reported without exposing provider response details", async (t) => {
  const originalFetch = globalThis.fetch;
  t.after(() => { globalThis.fetch = originalFetch; });
  globalThis.fetch = async () => new Response("sensitive provider detail test-cloudflare-token", { status: 429 });
  const response = await handleRequest(makeRequest(), makeEnv());
  assert.equal(response.status, 503);
  const body = await response.text();
  assert.equal(body, JSON.stringify({ error: "provider_rate_limited" }));
  assert.equal(body.includes("test-cloudflare-token"), false);
});

test("Cloudflare authorization errors are sanitized", async (t) => {
  const originalFetch = globalThis.fetch;
  t.after(() => { globalThis.fetch = originalFetch; });
  globalThis.fetch = async () => new Response("secret token rejected", { status: 403 });
  const response = await handleRequest(makeRequest(), makeEnv());
  assert.equal(response.status, 503);
  assert.deepEqual(await response.json(), { error: "provider_auth_failed" });
});

test("unsupported model providers fail closed", async (t) => {
  const originalFetch = globalThis.fetch;
  t.after(() => { globalThis.fetch = originalFetch; });
  globalThis.fetch = async () => { throw new Error("provider must not be called"); };
  const response = await handleRequest(makeRequest(), makeEnv({ AI_PROVIDER: "unapproved-provider" }));
  assert.equal(response.status, 503);
  assert.deepEqual(await response.json(), { error: "model_not_configured" });
});

test("malformed Cloudflare JSON output is rejected without returning raw model text", async (t) => {
  const originalFetch = globalThis.fetch;
  t.after(() => { globalThis.fetch = originalFetch; });
  globalThis.fetch = async () => new Response(JSON.stringify({
    choices: [{ message: { content: "not-json-and-not-safe-to-forward" } }],
  }), { status: 200, headers: { "content-type": "application/json" } });
  const response = await handleRequest(makeRequest(), makeEnv());
  assert.equal(response.status, 502);
  assert.deepEqual(await response.json(), { error: "invalid_model_response" });
});

test("matching evaluates all requested features and leaves unsupported or missing data unknown", () => {
  const request = { ...CUSTOMER_REQUESTS[0], requiredFeatures: ["parking", "elevator", "storage"] };
  const known = evaluateMatch(request, PROPERTIES[0]);
  const unknown = evaluateMatch(request, PROPERTIES[1]);
  const parking = known.checks.find((check) => check.criterion === "پارکینگ");
  const elevator = known.checks.find((check) => check.criterion === "آسانسور");
  const storage = known.checks.find((check) => check.criterion === "انباری");
  assert.equal(parking.state, "pass");
  assert.equal(elevator.state, "pass");
  assert.equal(storage.state, "unknown");

  const unknownParking = unknown.checks.find((check) => check.criterion === "پارکینگ");
  assert.equal(unknownParking.state, "unknown");
  assert.equal(unknown.eligibility, "unknown");
});

test("matching keeps unknown parking separate from pass and fail", () => {
  const request = CUSTOMER_REQUESTS[0];
  const known = evaluateMatch(request, PROPERTIES[0]);
  const unknown = evaluateMatch(request, PROPERTIES[1]);
  const failed = evaluateMatch(request, PROPERTIES[2]);
  assert.equal(known.eligibility, "pass");
  assert.equal(unknown.eligibility, "unknown");
  assert.equal(unknown.checks.find((check) => check.criterion === "پارکینگ").state, "unknown");
  assert.equal(failed.eligibility, "fail");
});
