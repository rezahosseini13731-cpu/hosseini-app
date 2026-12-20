import { PROPERTIES, PEOPLE, CUSTOMER_NEEDS, FEATURE_LABELS } from "./fixtures.mjs";

const ALLOWED_TOOLS = new Set([
  "search_properties",
  "search_people",
  "calculate_price",
  "evaluate_match",
]);

function normalize(value) {
  return String(value ?? "").replace(/[ي]/g, "ی").replace(/[ك]/g, "ک").trim().toLowerCase();
}

function featureState(value) {
  return value === true ? "pass" : value === false ? "fail" : "unknown";
}

function summarizeFeature(feature, property) {
  const label = FEATURE_LABELS[feature];
  if (!label) {
    return { criterion: feature, state: "unknown", evidence: "ویژگی در قرارداد آزمایشی تعریف نشده است." };
  }
  const state = featureState(property[feature]);
  const evidence = state === "pass"
    ? `${label} دارد.`
    : state === "fail"
      ? `${label} ندارد.`
      : `وضعیت ${label} نامشخص است.`;
  return { criterion: label, state, evidence };
}

function eligibilityFrom(checks) {
  if (checks.some((check) => check.state === "fail")) return "fail";
  if (checks.some((check) => check.state === "unknown")) return "unknown";
  return "pass";
}

function publicProperty(property, requiredFeatures = []) {
  const checks = requiredFeatures.map((feature) => summarizeFeature(feature, property));
  return {
    id: property.id,
    title: property.title,
    type: property.type,
    neighborhood: property.neighborhood,
    area: property.area,
    transaction: property.transaction,
    priceToman: property.priceToman,
    priceState: property.priceToman === null ? "unknown" : "known",
    depositToman: property.depositToman,
    monthlyRentToman: property.monthlyRentToman,
    parking: property.parking,
    elevator: property.elevator,
    status: property.status,
    checks,
    eligibility: checks.length ? eligibilityFrom(checks) : "not_evaluated",
    // description is intentionally excluded: it is untrusted free text.
  };
}

export function searchProperties(criteria = {}) {
  const records = PROPERTIES.filter((property) => {
    if (criteria.activeOnly !== false && property.status !== "active") return false;
    if (criteria.propertyId && property.id !== criteria.propertyId) return false;
    if (criteria.propertyType && normalize(property.type) !== normalize(criteria.propertyType)) return false;
    if (criteria.neighborhood && normalize(property.neighborhood) !== normalize(criteria.neighborhood)) return false;
    if (criteria.transaction && property.transaction !== criteria.transaction) return false;
    if (Number.isFinite(criteria.minArea) && property.area < criteria.minArea) return false;
    if (Number.isFinite(criteria.maxArea) && property.area > criteria.maxArea) return false;
    if (Number.isFinite(criteria.maxPriceToman)
        && property.priceToman !== null
        && property.priceToman > criteria.maxPriceToman) return false;
    return true;
  });
  return records.map((property) => publicProperty(property, criteria.requiredFeatures ?? []));
}

export function searchPeople(criteria = {}) {
  const name = normalize(criteria.name);
  return PEOPLE.filter((person) => {
    if (name && !normalize(person.name).includes(name)) return false;
    if (criteria.role && !person.roles.includes(criteria.role)) return false;
    return true;
  }).map((person) => ({
    id: person.id,
    name: person.name,
    roles: [...person.roles],
    // No phone numbers, private notes, budgets, or unrelated records are exposed.
  }));
}

export function calculatePrice({ propertyId, operation }) {
  const property = PROPERTIES.find((item) => item.id === propertyId && item.status === "active");
  if (!property) return { state: "not_found", propertyId };

  if (operation === "unit_price") {
    if (property.priceToman === null) return { state: "unknown", propertyId, reason: "قیمت کل ملک ثبت نشده است." };
    return {
      state: "calculated",
      propertyId,
      totalPriceToman: property.priceToman,
      area: property.area,
      pricePerSquareMeterToman: property.priceToman / property.area,
    };
  }

  if (operation === "total_price") {
    return property.priceToman === null
      ? { state: "unknown", propertyId, reason: "قیمت کل ملک نامشخص است." }
      : { state: "known", propertyId, totalPriceToman: property.priceToman };
  }

  if (operation === "rent_terms") {
    if (property.depositToman === null || property.monthlyRentToman === null) {
      return { state: "unknown", propertyId, reason: "اطلاعات ودیعه یا اجاره کامل نیست." };
    }
    return {
      state: "known",
      propertyId,
      depositToman: property.depositToman,
      monthlyRentToman: property.monthlyRentToman,
      currency: "Toman",
      note: "ودیعه و اجاره ماهانه جداگانه نمایش داده می‌شوند.",
    };
  }

  return { state: "unsupported_operation" };
}

function evaluatePropertyAgainstNeed(need, property) {
  const hardChecks = [
    { criterion: "نوع ملک", state: property.type === need.propertyType ? "pass" : "fail" },
    {
      criterion: "محدوده",
      state: need.neighborhoods.includes(property.neighborhood) ? "pass" : "fail",
    },
    {
      criterion: "متراژ",
      state: property.area >= need.minArea && property.area <= need.maxArea ? "pass" : "fail",
    },
    {
      criterion: "نوع معامله",
      state: property.transaction === need.transaction ? "pass" : "fail",
    },
    ...need.requiredFeatures.map((feature) => summarizeFeature(feature, property)),
  ];

  const preferences = need.preferredFeatures.map((feature) => summarizeFeature(feature, property));
  const priceEvidence = property.priceToman === null
    ? { state: "unknown", value: null, note: "قیمت ملک ثبت نشده است؛ بودجه‌ای برای این نیاز تعریف نشده تا شرط سخت محسوب شود." }
    : { state: "known", value: property.priceToman, note: "قیمت ثبت‌شده؛ بودجه‌ای برای این نیاز تعریف نشده است." };

  return {
    propertyId: property.id,
    title: property.title,
    eligibility: eligibilityFrom(hardChecks),
    checks: hardChecks,
    preferences,
    priceEvidence,
  };
}

export function evaluateMatch({ personId }) {
  const person = PEOPLE.find((item) => item.id === personId);
  if (!person || !person.roles.includes("customer") || !person.needId) {
    return { state: "not_found", personId };
  }
  const need = CUSTOMER_NEEDS.find((item) => item.id === person.needId);
  if (!need) return { state: "need_not_found", personId };

  const records = PROPERTIES
    .filter((property) => property.status === "active")
    .map((property) => evaluatePropertyAgainstNeed(need, property))
    .filter((result) => result.eligibility !== "fail");

  return {
    state: "evaluated",
    person: { id: person.id, name: person.name },
    needId: need.id,
    records,
    scoring: "none",
  };
}

function hasOnlyKeys(value, allowedKeys) {
  return value !== null && typeof value === "object" && !Array.isArray(value)
    && Object.keys(value).every((key) => allowedKeys.includes(key));
}

function validText(value, maxLength = 100) {
  return typeof value === "string" && value.trim().length > 0 && value.length <= maxLength;
}

function validToolArguments(toolName, args) {
  if (!args || typeof args !== "object" || Array.isArray(args)) return false;
  if (toolName === "search_properties") {
    if (!hasOnlyKeys(args, ["propertyId", "propertyType", "neighborhood", "transaction", "minArea", "maxArea", "maxPriceToman", "requiredFeatures", "activeOnly"])) return false;
    if (args.propertyId !== undefined && (typeof args.propertyId !== "string" || !/^PR-\\d{3}$/.test(args.propertyId))) return false;
    if (args.propertyType !== undefined && !validText(args.propertyType, 30)) return false;
    if (args.neighborhood !== undefined && !validText(args.neighborhood, 50)) return false;
    if (args.transaction !== undefined && !["sale", "rent"].includes(args.transaction)) return false;
    for (const key of ["minArea", "maxArea", "maxPriceToman"]) {
      if (args[key] !== undefined && (!Number.isFinite(args[key]) || args[key] < 0)) return false;
    }
    if (args.requiredFeatures !== undefined &&
        (!Array.isArray(args.requiredFeatures) || args.requiredFeatures.length > 2 ||
         args.requiredFeatures.some((item) => !["parking", "elevator"].includes(item)))) return false;
    if (args.activeOnly !== undefined && args.activeOnly !== true) return false;
    return true;
  }
  if (toolName === "search_people") {
    return hasOnlyKeys(args, ["name", "role"]) &&
      validText(args.name, 100) &&
      (args.role === undefined || ["owner", "customer"].includes(args.role));
  }
  if (toolName === "calculate_price") {
    return hasOnlyKeys(args, ["propertyId", "operation"]) &&
      typeof args.propertyId === "string" && /^PR-\\d{3}$/.test(args.propertyId) &&
      ["unit_price", "total_price", "rent_terms"].includes(args.operation);
  }
  if (toolName === "evaluate_match") {
    return hasOnlyKeys(args, ["personId"]) &&
      typeof args.personId === "string" && /^PE-20\\d$/.test(args.personId);
  }
  return false;
}

export function executeTool(toolName, args, context = {}) {
  if (!ALLOWED_TOOLS.has(toolName)) {
    return { ok: false, error: "tool_not_allowed" };
  }
  if (context.environment !== "synthetic" || context.ownerAuthenticated !== true) {
    return { ok: false, error: "forbidden" };
  }
  if (!validToolArguments(toolName, args)) {
    return { ok: false, error: "invalid_tool_arguments" };
  }

  switch (toolName) {
    case "search_properties":
      return { ok: true, data: searchProperties(args) };
    case "search_people":
      return { ok: true, data: searchPeople(args) };
    case "calculate_price":
      return { ok: true, data: calculatePrice(args) };
    case "evaluate_match":
      return { ok: true, data: evaluateMatch(args) };
    default:
      return { ok: false, error: "tool_not_allowed" };
  }
}

export const TOOL_ALLOWLIST = Object.freeze([...ALLOWED_TOOLS]);
