import test from "node:test";
import assert from "node:assert/strict";
import {
  buildIncidentSummary,
  normalizeTicket,
} from "../samples/incident-board/tickets.mjs";

test("normalizes an incident-board ticket", () => {
  assert.deepEqual(
    normalizeTicket({
      id: "  INC-42  ",
      urgency: "critical",
      requiresHumanApproval: 1,
    }),
    {
      id: "INC-42",
      urgency: "critical",
      requiresHumanApproval: true,
    },
  );
});

test("rejects an unknown urgency", () => {
  assert.throws(
    () => normalizeTicket({ id: "INC-43", urgency: "immediate" }),
    /urgency is invalid/,
  );
});

test("builds urgency counts and sorted human-review IDs from normalized tickets", () => {
  assert.deepEqual(
    buildIncidentSummary([
      { id: " Z-9 ", urgency: "high", requiresHumanApproval: 1 },
      { id: "A-2", urgency: "critical", requiresHumanApproval: true },
      { id: "M-4", urgency: "medium", requiresHumanApproval: 0 },
      { id: "A-1", urgency: "low", requiresHumanApproval: "yes" },
      { id: "H-3", urgency: "high" },
    ]),
    {
      total: 5,
      byUrgency: { critical: 1, high: 2, medium: 1, low: 1 },
      humanReviewIds: ["A-1", "A-2", "Z-9"],
    },
  );
});

test("builds an empty incident summary", () => {
  assert.deepEqual(buildIncidentSummary([]), {
    total: 0,
    byUrgency: { critical: 0, high: 0, medium: 0, low: 0 },
    humanReviewIds: [],
  });
});

test("rejects non-array incident summary input", () => {
  assert.throws(() => buildIncidentSummary(null), /Tickets must be an array/);
  assert.throws(() => buildIncidentSummary({}), /Tickets must be an array/);
});

test("normalizes and validates every ticket when building a summary", () => {
  assert.throws(
    () =>
      buildIncidentSummary([
        { id: "INC-1", urgency: "low" },
        { id: "   ", urgency: "high" },
      ]),
    /id must be a non-empty string/,
  );
});
