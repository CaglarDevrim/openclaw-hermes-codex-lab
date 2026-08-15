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
