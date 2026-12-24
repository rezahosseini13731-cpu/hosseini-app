import { parseMessage } from "./parser.mjs";

// Only the deterministic mock adapter is available in this phase.
// Live provider adapters must be implemented and separately approved later.
export function createModelAdapter(name = "mock") {
  if (name !== "mock") {
    throw new Error("live_provider_disabled_pending_owner_approval");
  }
  return Object.freeze({
    name: "mock",
    parse: parseMessage,
  });
}
