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
    OPENAI_API_KEY: "test-api-key",
    OPENAI_MODEL: "gpt-6-luna",
    AI_TEST_LIMITS: {
      async get(key) { return values.get(key) ?? null; },
      async put(key, value) { values.set(key, value); },
    },
    ...overrides,
  };
}

test("health endpoint identifies the isolated synthetic environment", async () => {
  const response = await handleRequest(new Request("https://test.invalid/health"), makeEnv());
  assert.equal(response.status, 200);
  const payload = await response.json();
  assert.equal(payload.environment, "synthetic-only");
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

test("model structured output drives bounded synthetic property search", async (t) => {
  const originalFetch = globalThis.fetch;
  t.after(() => { globalThis.fetch = originalFetch; });
  globalThis.fetch = async (_url, options) => {
    const requestBody = JSON.parse(options.body);
    assert.equal(requestBody.model, "gpt-6-luna");
    assert.equal(requestBody.store, false);
    assert.equal(requestBody.text.format.type, "json_schema");
    return new Response(JSON.stringify({
      status: "completed",
      output_text: JSON.stringify({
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
      }),
    }), { status: 200, headers: { "content-type": "application/json" } });
  };
  const response = await handleRequest(makeRequest(), makeEnv());
  assert.equal(response.status, 200);
  const payload = await response.json();
  assert.equal(payload.mode, "real_model_synthetic");
  assert.equal(payload.records.length, 1);
  assert.equal(payload.records[0].id, "PROPERTY-TEST-001");
});

test("model structured output drives bounded synthetic people search", async (t) => {
  const originalFetch = globalThis.fetch;
  t.after(() => { globalThis.fetch = originalFetch; });
  globalThis.fetch = async (_url, options) => {
    const requestBody = JSON.parse(options.body);
    assert.equal(requestBody.model, "gpt-6-luna");
    assert.equal(requestBody.input.at(-1).content, "مالک کامران احمدی را پیدا کن");
    return new Response(JSON.stringify({
      status: "completed",
      output_text: JSON.stringify({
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
      }),
    }), { status: 200, headers: { "content-type": "application/json" } });
  };
  const response = await handleRequest(
    makeRequest("/v1/chat", { message: "مالک کامران احمدی را پیدا کن" }),
    makeEnv(),
  );
  assert.equal(response.status, 200);
  const payload = await response.json();
  assert.equal(payload.intent, "people_search");
  assert.deepEqual(payload.records.map((person) => person.id), ["PERSON-TEST-002"]);
});

test("model structured output drives deterministic customer matching with pass and unknown evidence", async (t) => {
  const originalFetch = globalThis.fetch;
  t.after(() => { globalThis.fetch = originalFetch; });
  globalThis.fetch = async (_url, options) => {
    const requestBody = JSON.parse(options.body);
    assert.equal(requestBody.input.at(-1).content, "نیاز مشتری ساختگی نازنین رضایی را با ملک‌ها تطبیق بده");
    return new Response(JSON.stringify({
      status: "completed",
      output_text: JSON.stringify({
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
      }),
    }), { status: 200, headers: { "content-type": "application/json" } });
  };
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
