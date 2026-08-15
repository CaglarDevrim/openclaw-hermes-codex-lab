import test from "node:test";
import assert from "node:assert/strict";
import { normalizeTicket } from "../samples/incident-board/tickets.mjs";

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
