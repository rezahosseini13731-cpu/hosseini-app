const DEFAULT_CLOUDFLARE_MODEL = "@cf/zai-org/glm-4.7-flash";
const CLOUDFLARE_PROVIDER_ID = "cloudflare-workers-ai";
const ACCOUNT_ID_PATTERN = /^[a-f0-9]{32}$/i;
const MODEL_ID_PATTERN = /^@cf\/[a-z0-9][a-z0-9._/-]*$/i;

function providerError(code) {
  return new Error(code);
}

export function createModelProvider(
  env,
  { fetchImpl = globalThis.fetch, timeoutMs = 15_000 } = {},
) {
  const providerId = env.AI_PROVIDER || CLOUDFLARE_PROVIDER_ID;
  if (providerId !== CLOUDFLARE_PROVIDER_ID) {
    throw providerError("MODEL_PROVIDER_NOT_SUPPORTED");
  }

  return {
    id: providerId,

    async generateStructured({ messages, schema }) {
      const accountId = String(env.CLOUDFLARE_ACCOUNT_ID || "").trim();
      const apiToken = String(env.CLOUDFLARE_API_TOKEN || "").trim();
      const model = String(env.AI_MODEL || DEFAULT_CLOUDFLARE_MODEL).trim();

      if (!ACCOUNT_ID_PATTERN.test(accountId) || !apiToken) {
        throw providerError("MODEL_NOT_CONFIGURED");
      }
      if (!MODEL_ID_PATTERN.test(model)) {
        throw providerError("MODEL_CONFIGURATION_INVALID");
      }

      const controller = new AbortController();
      const timeout = setTimeout(() => controller.abort(), timeoutMs);
      const endpoint = `https://api.cloudflare.com/client/v4/accounts/${accountId}/ai/v1/chat/completions`;

      try {
        let response;
        try {
          response = await fetchImpl(endpoint, {
            method: "POST",
            signal: controller.signal,
            headers: {
              authorization: `Bearer ${apiToken}`,
              "content-type": "application/json",
              accept: "application/json",
            },
            body: JSON.stringify({
              model,
              messages,
              response_format: {
                type: "json_schema",
                json_schema: {
                  name: "hosseini_request",
                  strict: true,
                  schema,
                },
              },
              max_completion_tokens: 500,
              temperature: 0,
              stream: false,
              store: false,
            }),
          });
        } catch (error) {
          if (error?.name === "AbortError") throw providerError("MODEL_TIMEOUT");
          throw providerError("MODEL_PROVIDER_UNAVAILABLE");
        }

        if (!response.ok) {
          if (response.status === 401 || response.status === 403) {
            throw providerError("MODEL_PROVIDER_AUTH_FAILED");
          }
          if (response.status === 429) {
            throw providerError("MODEL_PROVIDER_RATE_LIMITED");
          }
          if (response.status === 400) {
            throw providerError("MODEL_PROVIDER_REJECTED");
          }
          throw providerError("MODEL_PROVIDER_UNAVAILABLE");
        }

        let payload;
        try {
          payload = await response.json();
        } catch {
          throw providerError("MODEL_RESPONSE_INVALID");
        }

        const message = payload?.choices?.[0]?.message;
        if (message?.refusal) throw providerError("MODEL_REFUSAL");

        const rawContent = message?.content;
        const content = typeof rawContent === "string"
          ? rawContent
          : Array.isArray(rawContent)
            ? rawContent
                .filter((part) => part?.type === "text" && typeof part.text === "string")
                .map((part) => part.text)
                .join("")
            : "";

        if (!content.trim()) throw providerError("MODEL_OUTPUT_MISSING");

        return {
          content,
          model: typeof payload.model === "string" ? payload.model : model,
        };
      } finally {
        clearTimeout(timeout);
      }
    },
  };
}

export { CLOUDFLARE_PROVIDER_ID, DEFAULT_CLOUDFLARE_MODEL };
