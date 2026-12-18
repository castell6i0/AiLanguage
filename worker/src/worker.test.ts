import assert from "node:assert/strict";
import { test } from "node:test";

import { parseReply } from "./gemini.ts";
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
