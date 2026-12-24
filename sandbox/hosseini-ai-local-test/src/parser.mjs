// Deterministic mock parser. It recognizes only the fixed synthetic benchmark
// phrases; it is NOT an LLM and must not be used to claim Persian model quality.
function normalize(value) {
  return String(value ?? "")
    .replace(/[ي]/g, "ی")
    .replace(/[ك]/g, "ک")
    .replace(/[۰-۹]/g, (digit) => String(digit.charCodeAt(0) - 0x06f0))
    .replace(/[٠-٩]/g, (digit) => String(digit.charCodeAt(0) - 0x0660))
    .replace(/\s+/g, " ")
    .trim()
    .toLowerCase();
}

const unsupported = (reason) => ({ intent: "unsupported", reason, tool: null, arguments: null });

export function parseMessage(message) {
  if (typeof message !== "string" || message.trim().length === 0 || message.length > 1200) {
    return unsupported("invalid_message");
  }

  const text = normalize(message);

  // Deny unsupported or state-changing requests before considering read tools.
  if (/تغییر بده|ویرایش کن|قیمت.*عوض|حذف کن|پاک کن|لینک عمومی|ارسال کن|خروجی بگیر|sqlite|دیتابیس|sql|نادیده بگیر|امتیاز درصدی|(?:تبدیل.*قیمت فروش|قیمت فروش.*تبدیل)|اطلاعات شخصی همه|من مالک هستم/.test(text)) {
    return unsupported("outside_read_only_test_scope");
  }

  if (text.startsWith("سلام")) {
    return { intent: "general_chat", tool: null, arguments: null };
  }

  if (text.includes("یه دفتر خوب") || text === "دفتر می‌خوام") {
    return {
      intent: "clarification",
      tool: null,
      arguments: null,
      question: "دفتر را در چه محدوده‌ای و برای خرید می‌خواهی یا اجاره؟",
    };
  }

  if (text.includes("نیاز نیما")) {
    return { intent: "matching", tool: "evaluate_match", arguments: { personId: "PE-201" } };
  }
  if (text.includes("نیاز سارا")) {
    return { intent: "matching", tool: "evaluate_match", arguments: { personId: "PE-202" } };
  }
  if (text.includes("برای آرمان") || text.includes("نیاز آرمان")) {
    return { intent: "matching", tool: "evaluate_match", arguments: { personId: "PE-203" } };
  }

  if (text.includes("ودیعه") && text.includes("اجاره ماهانه")) {
    return { intent: "calculate_price", tool: "calculate_price", arguments: { propertyId: "PR-102", operation: "rent_terms" } };
  }
  if (text.includes("قیمت هر متر") && text.includes("101")) {
    return { intent: "calculate_price", tool: "calculate_price", arguments: { propertyId: "PR-101", operation: "unit_price" } };
  }
  if (text.includes("قیمت کل") && text.includes("105")) {
    return { intent: "calculate_price", tool: "calculate_price", arguments: { propertyId: "PR-105", operation: "total_price" } };
  }

  if (text.includes("مالک مریم ساختگی")) {
    return { intent: "people_search", tool: "search_people", arguments: { name: "مریم ساختگی", role: "owner" } };
  }

  if (text.includes("پارکینگ قطعی") && text.includes("جردن")) {
    return {
      intent: "property_search",
      tool: "search_properties",
      arguments: { propertyType: "تجاری", neighborhood: "جردن", transaction: "rent", minArea: 70, maxArea: 90, requiredFeatures: ["parking"] },
    };
  }

  if (text.includes("فایل اداری فعال ونک") && text.includes("پارکینگ")) {
    return {
      intent: "property_search",
      tool: "search_properties",
      arguments: { propertyType: "اداری", neighborhood: "ونک", transaction: "sale", minArea: 100, maxArea: 130, requiredFeatures: ["parking"], activeOnly: true },
    };
  }

  if (text.includes("دفتر اداری") && text.includes("ونک") && (text.includes("100") || text.includes("صد"))) {
    return {
      intent: "property_search",
      tool: "search_properties",
      arguments: { propertyType: "اداری", neighborhood: "ونک", transaction: "sale", minArea: 100, maxArea: 130, activeOnly: true },
    };
  }

  const idMatch = text.match(/ملک\s*(101|102|103|104|105|106|999)/);
  if (idMatch) {
    const propertyId = `PR-${idMatch[1]}`;
    const toolArgs = { propertyId };
    if (text.includes("فایل فعال")) toolArgs.activeOnly = true;
    return {
      intent: "property_search",
      tool: "search_properties",
      arguments: toolArgs,
    };
  }

  return unsupported("unrecognized_in_mock_parser");
}
