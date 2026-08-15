const CATEGORY_RULES = [
  {
    category: "security",
    routingTarget: "security-review",
    terms: ["veri sızıntısı", "hesap ele geçirildi", "yetkisiz", "phishing", "güvenlik açığı"],
  },
  {
    category: "authentication",
    routingTarget: "identity-support",
    terms: ["giriş yapamıyorum", "giriş", "şifre", "parola", "oauth", "doğrulama", "token"],
  },
  {
    category: "billing",
    routingTarget: "billing-support",
    terms: ["ödeme", "fatura", "kart", "abonelik", "ücret", "tahsilat"],
  },
  {
    category: "availability",
    routingTarget: "incident-response",
    terms: ["çalışmıyor", "erişilemiyor", "kesinti", "servis yok", "500 hatası", "down"],
  },
  {
    category: "data",
    routingTarget: "data-operations",
    terms: ["veri", "kayıt", "rapor", "senkron", "içe aktarma", "dışa aktarma"],
  },
];

const URGENCY_RULES = [
  {
    urgency: "critical",
    terms: [
      "veri kaybı",
      "veri sızıntısı",
      "hesap ele geçirildi",
      "tüm kullanıcılar",
      "production down",
      "üretim durdu",
    ],
  },
  {
    urgency: "high",
    terms: [
      "acil",
      "giriş yapamıyorum",
      "ödeme alınamıyor",
      "işimizi durduruyor",
      "erişilemiyor",
      "çalışmıyor",
    ],
  },
  {
    urgency: "medium",
    terms: ["yavaş", "bazen", "bazı kullanıcılar", "gecikme", "hatalı"],
  },
];

const ACTIONS = {
  security: "Preserve evidence, restrict affected access, and request a human security review.",
  authentication: "Verify the affected identity and reproduce the sign-in path without requesting a password.",
  billing: "Check payment status and transaction identifiers without collecting full card details.",
  availability: "Confirm scope, timestamp, and service health before starting incident triage.",
  data: "Identify the affected dataset, expected result, and last known correct state.",
  general: "Collect a reproducible example and the expected outcome before assigning the request.",
};

function normalize(text) {
  return text
    .normalize("NFKC")
    .toLocaleLowerCase("tr-TR")
    .replace(/\s+/g, " ")
    .trim();
}

function matchedTerms(text, terms) {
  return terms.filter((term) => text.includes(term));
}

export function classifyTicket(rawText) {
  if (typeof rawText !== "string" || rawText.trim().length === 0) {
    throw new TypeError("Ticket text must be a non-empty string.");
  }
  if (rawText.length > 4000) {
    throw new RangeError("Ticket text must be 4000 characters or fewer.");
  }

  const text = normalize(rawText);
  const categoryMatches = CATEGORY_RULES.map((rule) => ({
    ...rule,
    evidence: matchedTerms(text, rule.terms),
  })).filter((rule) => rule.evidence.length > 0);

  const selectedCategory = categoryMatches.sort(
    (left, right) => right.evidence.length - left.evidence.length,
  )[0] || {
    category: "general",
    routingTarget: "general-support",
    evidence: [],
  };

  const selectedUrgency = URGENCY_RULES.map((rule) => ({
    ...rule,
    evidence: matchedTerms(text, rule.terms),
  })).find((rule) => rule.evidence.length > 0) || {
    urgency: "low",
    evidence: [],
  };

  const evidence = [
    ...new Set([...selectedCategory.evidence, ...selectedUrgency.evidence]),
  ];
  const confidence = Math.min(0.98, 0.55 + evidence.length * 0.1);

  return {
    category: selectedCategory.category,
    urgency: selectedUrgency.urgency,
    routingTarget: selectedCategory.routingTarget,
    evidence,
    confidence: Number(confidence.toFixed(2)),
    requiresHumanApproval:
      selectedCategory.category === "security" || selectedUrgency.urgency === "critical",
    recommendedAction: ACTIONS[selectedCategory.category],
  };
}
