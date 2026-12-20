import { createServer } from "node:http";
import { handleMessage } from "./orchestrator.mjs";

const HOST = "127.0.0.1";
const PORT = 8787;
const MAX_BODY_BYTES = 4096;
const MAX_MESSAGE_LENGTH = 1200;

function sendJson(response, status, payload) {
  response.writeHead(status, {
    "content-type": "application/json; charset=utf-8",
    "cache-control": "no-store",
    "x-content-type-options": "nosniff",
  });
  response.end(JSON.stringify(payload));
}

async function readBoundedBody(request) {
  const chunks = [];
  let size = 0;
  for await (const chunk of request) {
    size += chunk.length;
    if (size > MAX_BODY_BYTES) {
      const error = new Error("request_too_large");
      error.statusCode = 413;
      throw error;
    }
    chunks.push(chunk);
  }
  return Buffer.concat(chunks).toString("utf8");
}

const server = createServer(async (request, response) => {
  if (request.method === "GET" && request.url === "/health") {
    return sendJson(response, 200, { status: "ok", mode: "local_synthetic_mock" });
  }

  if (request.method !== "POST" || request.url !== "/v1/chat") {
    return sendJson(response, 404, { error: "not_found" });
  }

  if (!String(request.headers["content-type"] ?? "").toLowerCase().startsWith("application/json")) {
    return sendJson(response, 415, { error: "content_type_must_be_json" });
  }

  try {
    const raw = await readBoundedBody(request);
    let payload;
    try {
      payload = JSON.parse(raw);
    } catch {
      return sendJson(response, 400, { error: "invalid_json" });
    }

    if (!payload || typeof payload.message !== "string" ||
        payload.message.trim().length === 0 ||
        payload.message.length > MAX_MESSAGE_LENGTH) {
      return sendJson(response, 400, { error: "invalid_message" });
    }

    // The server binds to loopback only. This test context is NOT real authentication.
    // Never expose this local server to a LAN, tunnel, public interface, or production app.
    const result = handleMessage(payload.message, {
      environment: "synthetic",
      ownerAuthenticated: true,
    });
    return sendJson(response, 200, result);
  } catch (error) {
    return sendJson(response, error.statusCode ?? 500, {
      error: error.message === "request_too_large" ? "request_too_large" : "internal_error",
    });
  }
});

server.listen(PORT, HOST, () => {
  process.stdout.write(`HOSSEINI synthetic mock listening at http://${HOST}:${PORT}\nPress Ctrl+C to stop.\n`);
});
