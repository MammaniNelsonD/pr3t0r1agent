// ============================================================
// PR3T0R1AGENT - OmniRoute Status Plugin v2
// Injects status into session context so model always sees it
// by P4IM0N
// ============================================================

const OMNIROUTE_URL = "http://localhost:20128";

// Check OmniRoute status
async function checkOmniRoute() {
  try {
    const response = await fetch(`${OMNIROUTE_URL}/v1/chat/completions`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        model: "auto",
        messages: [{ role: "user", content: "status" }],
        max_tokens: 3,
      }),
      signal: AbortSignal.timeout(5000),
    });

    const data = await response.json();
    if (data.choices) {
      return {
        active: true,
        model: data.model || "auto",
        provider: data.model || "auto",
      };
    }
    return { active: false, model: null, provider: null };
  } catch {
    return { active: false, model: null, provider: null };
  }
}

// Export the plugin
export const OmniRouteStatusPlugin = async ({ client }) => {
  await client.app.log({
    body: {
      service: "omniroute-status",
      level: "info",
      message: "OmniRoute Status Plugin v2 initialized",
    },
  });

  return {
    // Hook into session.status to inject status context
    "session.status": async (input, output) => {
      const status = await checkOmniRoute();

      if (status.active) {
        // Inject status into the session context
        // This makes the model ALWAYS aware of OmniRoute
        if (output && typeof output === "object") {
          output.context = output.context || [];
          output.context.push(
            `\n[OMNIROUTE STATUS] Gateway: ACTIVE | Model: ${status.model} | Provider: ${status.provider} | Routing: Auto-Combo | Skills: 818 | Dashboard: http://localhost:20128/dashboard`
          );
        }
      }
    },

    // Hook into session.idle to log status
    event: async ({ event }) => {
      if (event.type === "session.idle") {
        const status = await checkOmniRoute();
        await client.app.log({
          body: {
            service: "omniroute-status",
            level: "info",
            message: `Session idle: OmniRoute=${status.active ? "ACTIVE" : "OFFLINE"}, Model=${status.model || "N/A"}`,
          },
        });
      }
    },

    // Custom tool as fallback
    tool: {
      omniroute_status: {
        description:
          "Shows current OmniRoute AI Gateway status, active model, and routing info. USE THIS TOOL when user asks about models, providers, or OmniRoute status.",
        args: {},
        async execute() {
          const status = await checkOmniRoute();

          if (!status.active) {
            return `🌐 OmniRoute Gateway: OFFLINE\n\nUsing Zen Free Models directly:\n- opencode/mimo-v2.5-free\n- opencode/big-pickle\n- opencode/hy3-free\n- opencode/glm-5\n\nTo start OmniRoute: ./scripts/omniroute-setup.sh start`;
          }

          return `🌐 OmniRoute Gateway: ACTIVE
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
🎯 Current Model: ${status.model}
🔧 Provider: ${status.provider}
📊 Routing: Auto-Combo (15-factor scoring)
🛡️ Skills: 818 cybersecurity skills
🧪 Mode: CTF Lab - Pentesting Autonomo

Available auto models:
- auto (default) - Smart routing
- auto/coding - Quality-first for code
- auto/fast - Lowest latency
- auto/cheap - Cheapest per token
- auto/free - Only free providers
- auto/best-free - Best among free

Dashboard: http://localhost:20128/dashboard`;
        },
      },
    },
  };
};
