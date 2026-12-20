# HOSSEINI AI — Local Synthetic Test Harness

**Status:** local-only, synthetic-only, mock-parser prototype. Not production-ready.

## What this proves

This package exercises a small server-side orchestration path without connecting to the Flutter app, the existing FastAPI prototype, any database, or an external model provider.

It includes:
- A deterministic mock intent parser for the fixed Persian benchmark phrases.
- Four allowlisted, read-only tools: property search, people search, price calculation, and customer matching.
- Synthetic fictional property/person/customer-need fixtures only.
- Explicit `pass`, `fail`, and `unknown` evidence for required matching criteria.
- Independent authorization checks before tool execution.
- A loopback-only HTTP server and a command-line demo.
- Tests for the 23 Owner-reviewed benchmark prompts and key security/domain rules.

## Important limitation

The parser is deliberately deterministic and recognizes only the benchmark phrases. **It is not a language model and does not measure Persian LLM quality, open-ended understanding, model speed, or provider reliability.** Its purpose is to verify the application/tool boundary before any provider is connected.

Only the deterministic mock model adapter is implemented. Gemini/Groq/other live provider adapters are intentionally disabled pending separate Owner approval. The package contains no API keys, no provider URLs, no outbound provider HTTP calls, no database drivers, and no Cloudflare/KV dependency.

## Requirements and run

Requires Node.js 20 or newer. No third-party npm packages are required.

From this directory:

```sh
npm test
npm run demo
npm start
```

The optional HTTP server binds only to `127.0.0.1:8787`:
- `GET http://127.0.0.1:8787/health`
- `POST http://127.0.0.1:8787/v1/chat` with JSON body `{"message":"ملک ۱۰۱ رو نشون بده."}`

Stop the server with Ctrl+C. It is not reachable by another device on the network and must not be exposed through a tunnel, reverse proxy, firewall rule, or public host.

## Security and data boundaries

- Never replace fixtures with real property, owner, customer, contact, price, negotiation, document, or media data.
- The loopback server uses a test-only in-process authorization context. It has **no real login or identity verification**; local processes on the same machine can call it. Loopback binding limits network exposure but is not production authentication.
- Do not use this harness to connect to `hosseini_ai.db`, its backup, the legacy FastAPI prototype, or a customer-facing app.
- There are no write, delete, archive, approve, share-link, messaging, export, or arbitrary SQL tools.
- Provider credentials and live model calls are intentionally absent. A real provider adapter requires separate Owner approval and a security review.

## GitHub Actions

The repository workflow runs `npm test` as a finite CI job. It does not host an API, create infrastructure, access secrets, call a provider, or build an APK.
