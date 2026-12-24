import readline from "node:readline";
import { handleMessage } from "./orchestrator.mjs";

const terminal = readline.createInterface({
  input: process.stdin,
  output: process.stdout,
});

process.stdout.write("HOSSEINI AI — local synthetic demo (mock parser only)\n");
process.stdout.write("فقط از داده‌های ساختگی استفاده کن. برای خروج exit را بنویس.\n\n");

terminal.on("line", (line) => {
  if (line.trim().toLowerCase() === "exit") {
    terminal.close();
    return;
  }
  const result = handleMessage(line, {
    environment: "synthetic",
    ownerAuthenticated: true,
  });
  process.stdout.write(`${result.answer}\n`);
  if (result.records.length) {
    process.stdout.write(`${JSON.stringify(result.records, null, 2)}\n`);
  }
  process.stdout.write("\n");
});

terminal.on("close", () => process.exit(0));
