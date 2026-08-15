#!/usr/bin/env node
import { McpServer } from "@modelcontextprotocol/sdk/server/mcp.js";
import { StdioServerTransport } from "@modelcontextprotocol/sdk/server/stdio.js";
import * as z from "zod/v4";
import { classifyTicket } from "./ticket-classifier.mjs";

const server = new McpServer({
  name: "support-ticket-lab",
  version: "0.1.0",
});

server.registerTool(
  "classify_support_ticket",
  {
    description:
      "Classify a Turkish support request using deterministic rules and return evidence.",
    inputSchema: {
      text: z.string().min(1).max(4000).describe("The original support request text."),
    },
    outputSchema: {
      category: z.enum([
        "security",
        "authentication",
        "billing",
        "availability",
        "data",
        "general",
      ]),
      urgency: z.enum(["critical", "high", "medium", "low"]),
      routingTarget: z.string(),
      evidence: z.array(z.string()),
      confidence: z.number().min(0).max(1),
      requiresHumanApproval: z.boolean(),
      recommendedAction: z.string(),
    },
  },
  async ({ text }) => {
    const structuredContent = classifyTicket(text);
    return {
      content: [{ type: "text", text: JSON.stringify(structuredContent, null, 2) }],
      structuredContent,
    };
  },
);

const transport = new StdioServerTransport();
await server.connect(transport);
console.error("support-ticket-lab MCP server running on stdio");
