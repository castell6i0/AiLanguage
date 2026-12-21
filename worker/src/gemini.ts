import { feedbackPrompt, systemPrompt, type Level } from "./prompt.ts";

export type Turn = { role: "ai" | "user"; text: string };

export type TutorReply = {
  corrections: { wrong: string; fix: string; note_vi: string }[];
  corrected: string;
  recast: string | null;
  reply: string;
};

export type Feedback = {
  phrases: { said: string; natural: string }[];
  vocab: { word: string; ipa: string; part_of_speech: string; definition: string; example: string }[];
};

type AskOptions = { apiKey: string; model: string; scenario: string; level: Level; history: Turn[] };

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

const objects = (...fields: string[]) => ({
  type: "ARRAY",
  items: {
    type: "OBJECT",
    properties: Object.fromEntries(fields.map((f) => [f, { type: "STRING" }])),
    required: fields,
  },
});

const FEEDBACK_SCHEMA = {
  type: "OBJECT",
  properties: {
    phrases: objects("said", "natural"),
    vocab: objects("word", "ipa", "part_of_speech", "definition", "example"),
  },
  required: ["phrases", "vocab"],
};

export async function askGemini(opts: AskOptions, fetcher: typeof fetch = fetch): Promise<TutorReply> {
  const contents = opts.history.map((t) => ({ role: t.role === "ai" ? "model" : "user", parts: [{ text: t.text }] }));
  return parseReply(await generate(opts, systemPrompt(opts.scenario, opts.level), contents, SCHEMA, fetcher));
}

export async function askFeedback(opts: AskOptions, fetcher: typeof fetch = fetch): Promise<Feedback> {
  const transcript = opts.history.map((t) => `${t.role === "ai" ? "Uni" : "Learner"}: ${t.text}`).join("\n");
  const contents = [{ role: "user", parts: [{ text: transcript }] }];
  return parseFeedback(await generate(opts, feedbackPrompt(opts.scenario, opts.level), contents, FEEDBACK_SCHEMA, fetcher));
}

async function generate(
  opts: AskOptions,
  system: string,
  contents: unknown[],
  responseSchema: object,
  fetcher: typeof fetch,
): Promise<string> {
  const url = `https://generativelanguage.googleapis.com/v1beta/models/${opts.model}:generateContent`;
  const res = await fetcher(url, {
    method: "POST",
    headers: { "Content-Type": "application/json", "x-goog-api-key": opts.apiKey },
    signal: AbortSignal.timeout(20_000), // under the app's 30 s, so it shows "try again" rather than "no connection"
    body: JSON.stringify({
      systemInstruction: { parts: [{ text: system }] },
      contents,
      generationConfig: { responseMimeType: "application/json", responseSchema, temperature: 0.6 },
    }),
  });
  if (res.status === 429) throw new GeminiError(429, "quota");
  if (!res.ok) throw new GeminiError(502, `gemini ${res.status}: ${(await res.text()).slice(0, 300)}`);
  const data = (await res.json()) as { candidates?: { content?: { parts?: { text?: string }[] } }[] };
  return data.candidates?.[0]?.content?.parts?.map((p) => p.text ?? "").join("") ?? "";
}

function parseJson(text: string): unknown {
  try {
    return JSON.parse(text);
  } catch {
    throw new GeminiError(502, "not json");
  }
}

/** The model's JSON, checked: never pass on a shape the app can't read. */
export function parseReply(text: string): TutorReply {
  const r = parseJson(text) as Partial<TutorReply>;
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

/** The feedback JSON, checked; incomplete or oversized entries are dropped (the same limits as the `user_words` table). */
export function parseFeedback(text: string): Feedback {
  const f = parseJson(text) as Partial<Feedback> | null;
  if (!f || !Array.isArray(f.phrases) || !Array.isArray(f.vocab)) throw new GeminiError(502, "bad shape");
  const ok = (v: unknown, max: number) => typeof v === "string" && v.trim() !== "" && v.length <= max;
  return {
    phrases: f.phrases.filter((p) => p && ok(p.said, 500) && ok(p.natural, 500)).slice(0, 5),
    vocab: f.vocab
      .filter((v) => v && ok(v.word, 80) && ok(v.ipa, 80) && ok(v.part_of_speech, 40) && ok(v.definition, 400) && ok(v.example, 400))
      .slice(0, 8),
  };
}
