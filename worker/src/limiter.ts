// Counts each learner's AI calls, so one account cannot use up the group's free Gemini quota.
const PER_MINUTE = 15;
const PER_DAY = 100;

export type Usage = { minute: number; inMinute: number; day: number; inDay: number };

/** The usage after one more call, or why the call is refused. Days turn at midnight in Vietnam, like the streak. */
export function spend(before: Usage | undefined, now: number): Usage | "quota" | "daily_limit" {
  const minute = Math.floor(now / 60_000);
  const day = Math.floor((now + 7 * 3_600_000) / 86_400_000);
  const inMinute = before?.minute === minute ? before.inMinute : 0;
  const inDay = before?.day === day ? before.inDay : 0;
  if (inDay >= PER_DAY) return "daily_limit";
  if (inMinute >= PER_MINUTE) return "quota";
  return { minute, inMinute: inMinute + 1, day, inDay: inDay + 1 };
}

/** One object per user. Reading and writing in one go, without waiting, keeps calls sent together from slipping by. */
export class AiLimiter implements DurableObject {
  readonly #kv: SyncKvStorage;

  constructor(state: DurableObjectState) {
    this.#kv = state.storage.kv;
  }

  fetch(): Response {
    const usage = spend(this.#kv.get<Usage>("usage"), Date.now());
    if (typeof usage === "string") return new Response(usage, { status: 429 });
    this.#kv.put("usage", usage);
    return new Response("ok");
  }
}
