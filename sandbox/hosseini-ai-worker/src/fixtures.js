// Synthetic-only fixtures. Never replace these with production or customer data.
export const PEOPLE = [
  { id: "PERSON-TEST-001", name: "نازنین رضایی", roles: ["customer"], sharedPhoneGroup: null },
  { id: "PERSON-TEST-002", name: "کامران احمدی", roles: ["owner"], sharedPhoneGroup: "PHONE-GROUP-TEST-01" },
  { id: "PERSON-TEST-003", name: "مهسا احمدی", roles: ["owner", "customer"], sharedPhoneGroup: "PHONE-GROUP-TEST-01" },
];

export const CUSTOMER_REQUESTS = [
  {
    id: "REQUEST-TEST-001",
    customerName: "نازنین رضایی",
    propertyType: "اداری",
    minArea: 140,
    maxArea: 170,
    maxBudgetToman: 90_000_000_000,
    requiredFeatures: ["parking"],
    preferredNeighborhoods: ["ونک", "جردن"],
  },
];

export const PROPERTIES = [
  {
    id: "PROPERTY-TEST-001",
    title: "دفتر اداری آزمایشی ونک",
    type: "اداری",
    neighborhood: "ونک",
    area: 148,
    parking: true,
    elevator: true,
    offers: [{ id: "OFFER-TEST-001", transaction: "sale", priceToman: 78_000_000_000 }],
  },
  {
    id: "PROPERTY-TEST-002",
    title: "دفتر اداری آزمایشی جردن",
    type: "اداری",
    neighborhood: "جردن",
    area: 160,
    parking: null,
    elevator: true,
    offers: [{ id: "OFFER-TEST-002", transaction: "sale", priceToman: 88_000_000_000 }],
  },
  {
    id: "PROPERTY-TEST-003",
    title: "دفتر اداری آزمایشی پارک‌وی",
    type: "اداری",
    neighborhood: "پارک‌وی",
    area: 132,
    parking: false,
    elevator: true,
    offers: [{ id: "OFFER-TEST-003", transaction: "sale", priceToman: 72_000_000_000 }],
  },
  {
    id: "PROPERTY-TEST-004",
    title: "دفتر اداری آزمایشی محمودیه",
    type: "اداری",
    neighborhood: "محمودیه",
    area: 170,
    parking: true,
    elevator: true,
    offers: [{ id: "OFFER-TEST-004", transaction: "sale", priceToman: 110_000_000_000 }],
  },
];
