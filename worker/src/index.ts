import { supabaseUserId } from "./auth.ts";
import { askFeedback, askGemini, GeminiError, type Turn } from "./gemini.ts";
import { LEVELS, SCENARIOS, type Level } from "./prompt.ts";

export { AiLimiter } from "./limiter.ts";

export interface Env {
  GEMINI_API_KEY: string;
  GEMINI_MODEL: string;
  SUPABASE_URL: string;
  SUPABASE_PUBLISHABLE_KEY: string;
  ALLOWED_ORIGINS: string;
  AI_LIMITER: DurableObjectNamespace;
  /** Local dev without Supabase only (worker/.dev.vars). Never set when deployed. */
  DEV_SKIP_AUTH?: string;
}

const MAX_TURNS = 20;
const MAX_FEEDBACK_TURNS = 40;
const MAX_CHARS = 500;

export default {
  async fetch(req: Request, env: Env): Promise<Response> {
    const cors = corsHeaders(req, env);
    if (req.method === "OPTIONS") return new Response(null, { status: cors ? 204 : 403, headers: cors ?? {} });
    const url = new URL(req.url);
    const feedback = url.pathname === "/v1/feedback";
    if ((!feedback && url.pathname !== "/v1/chat") || req.method !== "POST") return json({ error: "not_found" }, 404, cors);

    const token = req.headers.get("Authorization")?.replace(/^Bearer\s+/i, "") ?? "";
    const devSkip = env.DEV_SKIP_AUTH === "1" && isLocal(url);
    const user = devSkip ? "local" : await supabaseUserId(token, env.SUPABASE_URL, env.SUPABASE_PUBLISHABLE_KEY);
    if (!user) return json({ error: "unauthorized" }, 401, cors);

    const input = validate(await req.json().catch(() => null), feedback);
    if (typeof input === "string") return json({ error: input }, 400, cors);

    try {
      const limit = await env.AI_LIMITER.get(env.AI_LIMITER.idFromName(user)).fetch(req.url);
      if (!limit.ok) return json({ error: await limit.text() }, limit.status, cors);
      const ask = feedback ? askFeedback : askGemini;
      return json(await ask({ apiKey: env.GEMINI_API_KEY, model: env.GEMINI_MODEL, ...input }), 200, cors);
    } catch (e) {
      const status = e instanceof GeminiError ? e.status : 502;
      console.error("ai:", e instanceof Error ? e.message : e);
      return json({ error: status === 429 ? "quota" : "ai_failed" }, status, cors);
    }
  },
};

/** The request, checked, or the reason it is refused. Feedback may end on Uni's turn and look further back. */
export function validate(body: unknown, feedback = false): { scenario: string; level: Level; history: Turn[] } | string {
  const b = body as { scenario?: unknown; level?: unknown; history?: unknown } | null;
  if (!b || typeof b.scenario !== "string" || !Object.hasOwn(SCENARIOS, b.scenario)) return "bad_scenario";
  const level = b.level ?? "beginner";
  if (!LEVELS.includes(level as Level)) return "bad_level";
  if (!Array.isArray(b.history) || b.history.length === 0 || b.history.length > (feedback ? MAX_FEEDBACK_TURNS : MAX_TURNS)) return "bad_history";
  for (const t of b.history) {
    if (!t || (t.role !== "ai" && t.role !== "user") || typeof t.text !== "string") return "bad_history";
    if (!t.text.trim() || t.text.length > MAX_CHARS) return "bad_history";
  }
  if (feedback ? !b.history.some((t) => t.role === "user") : b.history.at(-1).role !== "user") return "bad_history";
  return { scenario: b.scenario, level: level as Level, history: b.history as Turn[] };
}

function corsHeaders(req: Request, env: Env): Record<string, string> | null {
  const origin = req.headers.get("Origin");
  const allowed = env.ALLOWED_ORIGINS.split(",").map((o) => o.trim());
  if (!origin || !allowed.includes(origin)) return null;
  return {
    "Access-Control-Allow-Origin": origin,
    "Access-Control-Allow-Methods": "POST, OPTIONS",
    "Access-Control-Allow-Headers": "Authorization, Content-Type",
    Vary: "Origin",
  };
}

function isLocal(url: URL): boolean {
  return url.hostname === "localhost" || url.hostname === "127.0.0.1";
}

function json(body: unknown, status: number, cors: Record<string, string> | null): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json", ...(cors ?? {}) },
  });
}
