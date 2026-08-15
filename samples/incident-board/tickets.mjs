const ALLOWED_URGENCY = new Set(["critical", "high", "medium", "low"]);

export function normalizeTicket(ticket) {
  if (!ticket || typeof ticket !== "object") {
    throw new TypeError("Ticket must be an object.");
  }
  if (typeof ticket.id !== "string" || ticket.id.trim() === "") {
    throw new TypeError("Ticket id must be a non-empty string.");
  }
  if (!ALLOWED_URGENCY.has(ticket.urgency)) {
    throw new TypeError("Ticket urgency is invalid.");
  }

  return {
    id: ticket.id.trim(),
    urgency: ticket.urgency,
    requiresHumanApproval: Boolean(ticket.requiresHumanApproval),
  };
}

export function buildIncidentSummary(tickets) {
  if (!Array.isArray(tickets)) {
    throw new TypeError("Tickets must be an array.");
  }

  const summary = {
    total: tickets.length,
    byUrgency: {
      critical: 0,
      high: 0,
      medium: 0,
      low: 0,
    },
    humanReviewIds: [],
  };

  for (const ticket of tickets) {
    const normalizedTicket = normalizeTicket(ticket);
    summary.byUrgency[normalizedTicket.urgency] += 1;

    if (normalizedTicket.requiresHumanApproval) {
      summary.humanReviewIds.push(normalizedTicket.id);
    }
  }

  summary.humanReviewIds.sort();
  return summary;
}
