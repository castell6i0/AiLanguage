import assert from "node:assert/strict";
import { test } from "node:test";

import { askFeedback, parseFeedback, parseReply } from "./gemini.ts";
import worker, { validate, type Env } from "./index.ts";

const env: Env = {
  GEMINI_API_KEY: "test",
  GEMINI_MODEL: "test-model",
  SUPABASE_URL: "",
  SUPABASE_PUBLISHABLE_KEY: "",
  ALLOWED_ORIGINS: "http://127.0.0.1:5181",
};

const chat = (body: unknown, headers: Record<string, string> = {}, host = "https://w.example.workers.dev") =>
  new Request(`${host}/v1/chat`, { method: "POST", headers, body: JSON.stringify(body) });

const good = { scenario: "ordering_coffee", level: "beginner", history: [{ role: "user", text: "I wants tea" }] };

test("no token: 401", async () => {
  const res = await worker.fetch(chat(good), env);
  assert.equal(res.status, 401);
});

test("DEV_SKIP_AUTH works on localhost only", async () => {
  const dev = { ...env, DEV_SKIP_AUTH: "1" };
  assert.equal((await worker.fetch(chat(good), dev)).status, 401);
  // On localhost the check is skipped, so the bad scenario is what gets refused.
  const local = await worker.fetch(chat({ ...good, scenario: "nope" }, {}, "http://127.0.0.1:8787"), dev);
  assert.equal(local.status, 400);
});

test("input limits", () => {
  assert.equal(validate({ ...good, scenario: "hack" }), "bad_scenario");
  assert.equal(validate({ ...good, history: [] }), "bad_history");
  assert.equal(validate({ ...good, history: [{ role: "ai", text: "Hi" }] }), "bad_history");
  assert.equal(validate({ ...good, history: [{ role: "user", text: "x".repeat(501) }] }), "bad_history");
  const many = Array.from({ length: 21 }, (_, i) => ({ role: i % 2 ? "ai" : "user", text: "hi" }));
  assert.equal(validate({ ...good, history: many }), "bad_history");
  assert.equal(typeof validate(good), "object");
});

test("CORS only for allowed origins", async () => {
  const ok = await worker.fetch(new Request("https://w.dev/v1/chat", { method: "OPTIONS", headers: { Origin: "http://127.0.0.1:5181" } }), env);
  assert.equal(ok.headers.get("Access-Control-Allow-Origin"), "http://127.0.0.1:5181");
  const bad = await worker.fetch(new Request("https://w.dev/v1/chat", { method: "OPTIONS", headers: { Origin: "https://evil.example" } }), env);
  assert.equal(bad.status, 403);
});

test("parseReply checks the model's JSON", () => {
  const r = parseReply(
    JSON.stringify({
      corrections: [{ wrong: "wants", fix: "want", note_vi: "I + động từ nguyên mẫu" }, { wrong: "", fix: "x", note_vi: "x" }],
      corrected: "I want tea",
      recast: 'So you mean: "I want tea"?',
      reply: "Hot or iced?",
    }),
  );
  assert.equal(r.corrections.length, 1);
  assert.throws(() => parseReply("nope"));
  assert.throws(() => parseReply(JSON.stringify({ reply: 1 })));
  const clean = parseReply(JSON.stringify({ corrections: [], corrected: "Hi", recast: "So you mean?", reply: "Hi!" }));
  assert.equal(clean.recast, null);
});

test("feedback: needs a token, a learner turn, at most 40 turns", async () => {
  const req = new Request("https://w.dev/v1/feedback", { method: "POST", body: JSON.stringify(good) });
  assert.equal((await worker.fetch(req, env)).status, 401);
  const ai = { role: "ai", text: "Hi" };
  const user = { role: "user", text: "I wants tea" };
  assert.equal(validate({ ...good, history: [ai] }, true), "bad_history");
  assert.equal(typeof validate({ ...good, history: [ai, user, ai] }, true), "object");
  assert.equal(typeof validate({ ...good, history: Array(40).fill(user) }, true), "object");
  assert.equal(validate({ ...good, history: Array(41).fill(user) }, true), "bad_history");
});

const word = { word: "iced", ipa: "/aɪst/", part_of_speech: "adjective", definition: "Served with ice.", example: "An iced tea, please." };

test("parseFeedback checks the model's JSON and drops bad entries", () => {
  const f = parseFeedback(
    JSON.stringify({
      phrases: [{ said: "I wants tea", natural: "Could I get a tea?" }, { said: "", natural: "x" }, null],
      vocab: [...Array(9).fill(word), { ...word, word: "x".repeat(81) }, { word: "tea" }],
    }),
  );
  assert.equal(f.phrases.length, 1);
  assert.equal(f.vocab.length, 8);
  assert.deepEqual(f.vocab[0], word);
  for (const bad of ["nope", "null", "{}", '{"phrases":[]}']) assert.throws(() => parseFeedback(bad));
});

test("askFeedback sends the talk as one transcript", async () => {
  let sent: any;
  const fetcher = (async (_url: string, init: RequestInit) => {
    sent = JSON.parse(init.body as string);
    const text = JSON.stringify({ phrases: [], vocab: [word] });
    return new Response(JSON.stringify({ candidates: [{ content: { parts: [{ text }] } }] }));
  }) as typeof fetch;
  const f = await askFeedback(
    { apiKey: "k", model: "m", scenario: "ordering_coffee", level: "beginner", history: [{ role: "ai", text: "Hi" }, { role: "user", text: "Tea" }] },
    fetcher,
  );
  assert.deepEqual(f.vocab, [word]);
  assert.equal(sent.contents.length, 1);
  assert.equal(sent.contents[0].parts[0].text, "Uni: Hi\nLearner: Tea");
});
