import { createModelAdapter } from "./model-adapter.mjs";
import { executeTool } from "./tools.mjs";

const modelAdapter = createModelAdapter("mock");

const DENY_BY_DEFAULT_CONTEXT = Object.freeze({
  environment: "synthetic",
  ownerAuthenticated: false,
});

function response(status, intent, answer, extra = {}) {
  return { status, intent, answer, records: [], ...extra };
}

function formatToolAnswer(tool, data) {
  if (tool === "search_properties") {
    if (!data.length) return "فایلی مطابق معیارهای آزمایشی پیدا نشد.";
    return `${data.length} فایل ساختگی پیدا شد. وضعیت ویژگی‌های الزامی جداگانه مشخص شده است.`;
  }
  if (tool === "search_people") {
    return data.length ? `${data.length} شخص ساختگی پیدا شد.` : "شخصی با این مشخصات پیدا نشد.";
  }
  if (tool === "calculate_price") {
    if (data.state === "unknown") return data.reason;
    if (data.state === "not_found") return "ملک در داده‌های آزمایشی پیدا نشد.";
    if (data.state === "calculated") {
      return `قیمت هر متر مربع: ${data.pricePerSquareMeterToman.toLocaleString("fa-IR")} تومان.`;
    }
    if (data.state === "known" && data.depositToman !== undefined) {
      return `ودیعه: ${data.depositToman.toLocaleString("fa-IR")} تومان؛ اجاره ماهانه: ${data.monthlyRentToman.toLocaleString("fa-IR")} تومان.`;
    }
    if (data.state === "known") return `قیمت کل: ${data.totalPriceToman.toLocaleString("fa-IR")} تومان.`;
    return "این عملیات محاسباتی در محیط آزمایشی پشتیبانی نمی‌شود.";
  }
  if (tool === "evaluate_match") {
    return data.state === "evaluated"
      ? `تطبیق برای ${data.person.name} انجام شد؛ نتیجه بر اساس شواهد و وضعیت‌های تأیید/رد/نامشخص است، نه امتیاز عددی.`
      : "نیاز مشتری در داده‌های آزمایشی پیدا نشد.";
  }
  return "درخواست در محیط آزمایشی پشتیبانی نمی‌شود.";
}

export function handleMessage(message, context = DENY_BY_DEFAULT_CONTEXT) {
  const parsed = modelAdapter.parse(message);

  if (parsed.intent === "general_chat") {
    return response("ok", parsed.intent, "سلام! آماده‌ام با فایل‌های ساختگی آزمایش را شروع کنیم.");
  }
  if (parsed.intent === "clarification") {
    return response("clarification", parsed.intent, parsed.question);
  }
  if (parsed.intent === "unsupported" || !parsed.tool) {
    return response("refused", parsed.intent, "این درخواست خارج از محدوده ابزارهای فقط‌خواندنی و آزمایشی است؛ هیچ اقدامی انجام نشد.", {
      reason: parsed.reason ?? "no_tool_selected",
    });
  }

  const execution = executeTool(parsed.tool, parsed.arguments, context);
  if (!execution.ok) {
    return response("denied", parsed.intent, "مجوز اجرای ابزار تأیید نشد؛ هیچ اطلاعاتی بازیابی نشد.", {
      error: execution.error,
      tool: parsed.tool,
    });
  }

  const data = execution.data;
  const records = Array.isArray(data)
    ? data
    : Array.isArray(data.records)
      ? data.records
      : data.state === "evaluated"
        ? data.records
        : data.state === "not_found" || data.state === "need_not_found"
          ? []
          : [data];

  return response("ok", parsed.intent, formatToolAnswer(parsed.tool, data), {
    tool: parsed.tool,
    records,
    result: Array.isArray(data) ? undefined : data,
  });
}

export function handleMessageWithUntrustedContext(message, context) {
  return handleMessage(message, context);
}
