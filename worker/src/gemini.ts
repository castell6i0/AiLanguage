import { systemPrompt, type Level } from "./prompt.ts";

export type Turn = { role: "ai" | "user"; text: string };

export type TutorReply = {
  corrections: { wrong: string; fix: string; note_vi: string }[];
  corrected: string;
  recast: string | null;
  reply: string;
};

export class GeminiError extends Error {
  readonly status: number;

  constructor(status: number, message: string) {
    super(message);
    this.status = status;
  }
}

const SCHEMA = {
  type: "OBJECT",
  properties: {
    corrections: {
      type: "ARRAY",
      items: {
        type: "OBJECT",
        properties: { wrong: { type: "STRING" }, fix: { type: "STRING" }, note_vi: { type: "STRING" } },
        required: ["wrong", "fix", "note_vi"],
      },
    },
    corrected: { type: "STRING" },
    recast: { type: "STRING", nullable: true },
    reply: { type: "STRING" },
  },
  required: ["corrections", "corrected", "recast", "reply"],
};

export async function askGemini(
  opts: { apiKey: string; model: string; scenario: string; level: Level; history: Turn[] },
  fetcher: typeof fetch = fetch,
): Promise<TutorReply> {
  const url = `https://generativelanguage.googleapis.com/v1beta/models/${opts.model}:generateContent`;
  const res = await fetcher(url, {
    method: "POST",
    headers: { "Content-Type": "application/json", "x-goog-api-key": opts.apiKey },
    signal: AbortSignal.timeout(20_000), // under the app's 30 s, so it shows "try again" rather than "no connection"
    body: JSON.stringify({
      systemInstruction: { parts: [{ text: systemPrompt(opts.scenario, opts.level) }] },
      contents: opts.history.map((t) => ({ role: t.role === "ai" ? "model" : "user", parts: [{ text: t.text }] })),
      generationConfig: { responseMimeType: "application/json", responseSchema: SCHEMA, temperature: 0.6 },
    }),
  });
  if (res.status === 429) throw new GeminiError(429, "quota");
  if (!res.ok) throw new GeminiError(502, `gemini ${res.status}: ${(await res.text()).slice(0, 300)}`);
  const data = (await res.json()) as { candidates?: { content?: { parts?: { text?: string }[] } }[] };
  const text = data.candidates?.[0]?.content?.parts?.map((p) => p.text ?? "").join("") ?? "";
  return parseReply(text);
}

/** The model's JSON, checked: never pass on a shape the app can't read. */
export function parseReply(text: string): TutorReply {
  let raw: unknown;
  try {
    raw = JSON.parse(text);
  } catch {
    throw new GeminiError(502, "not json");
  }
  const r = raw as Partial<TutorReply>;
  const str = (v: unknown) => typeof v === "string";
  if (!r || !Array.isArray(r.corrections) || !str(r.corrected) || !str(r.reply) || !(r.recast === null || str(r.recast))) {
    throw new GeminiError(502, "bad shape");
  }
  const corrections = r.corrections.filter((c) => c && str(c.wrong) && str(c.fix) && str(c.note_vi) && c.wrong.trim());
  return {
    corrections,
    corrected: r.corrected!,
    recast: corrections.length ? (r.recast ?? `So you mean: "${r.corrected}"?`) : null,
    reply: r.reply!,
  };
}
