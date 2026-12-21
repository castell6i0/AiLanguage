// Speech to text for the chat, all in the browser (free, nothing leaves the device).
// MoonshineJS is beta: keep the version pinned and test before bumping it.
const MOONSHINE_URL = "https://cdn.jsdelivr.net/npm/@moonshine-ai/moonshine-js@0.1.29/dist/moonshine.min.js";
const SILENCE_MS = 900; // after the VAD's own end-of-speech delay, about 1.5 s in total

let transcriber = null;
let loading = null;
let stream = null;
let meter = null;
let silenceTimer = null;
let heard = [];
let partial = "";
let turn = 0; // bumped by every start and stop, so a start that was stopped while opening gives the mic back
const handlers = { level: null, silence: null };

function fail(code) {
  return new Error(code); // read by moonshine_web_stt.dart: micDenied | unsupported | modelLoad
}

async function load() {
  if (!navigator.mediaDevices?.getUserMedia || !window.AudioContext) throw fail("unsupported");
  loading ??= (async () => {
    const Moonshine = await import(MOONSHINE_URL);
    const t = new Moonshine.Transcriber(
      "model/tiny",
      {
        onTranscriptionUpdated: (text) => { partial = text; },
        onTranscriptionCommitted: (text) => { heard.push(text); partial = ""; },
        onSpeechStart: () => clearTimeout(silenceTimer),
        onSpeechEnd: () => {
          clearTimeout(silenceTimer);
          silenceTimer = setTimeout(() => handlers.silence?.(), SILENCE_MS);
        },
        onError: (e) => console.warn("moonshine:", e),
      },
      false, // streaming: keep a live partial transcript, so stopping mid-sentence keeps the words
    );
    await t.load();
    transcriber = t;
  })().catch((e) => {
    loading = null;
    console.warn("moonshine load:", e);
    throw fail("modelLoad");
  });
  await loading;
}

function stopMeter() {
  clearInterval(meter);
  meter = null;
  handlers.level?.(0);
}

window.aiLanguageStt = {
  warmUp: load,

  async start() {
    const mine = ++turn;
    await load();
    if (mine !== turn) return;
    let mic;
    try {
      mic = await navigator.mediaDevices.getUserMedia({
        audio: { channelCount: 1, echoCancellation: true, autoGainControl: true, noiseSuppression: true },
      });
    } catch (e) {
      throw fail("micDenied");
    }
    if (mine !== turn) return mic.getTracks().forEach((t) => t.stop());
    stream = mic;
    heard = [];
    partial = "";
    transcriber.speechBuffer?.flush(); // drop anything left from a turn stopped mid-word
    transcriber.attachStream(stream);
    await transcriber.start();
    if (mine !== turn) return;

    const ctx = transcriber.audioContext;
    const analyser = ctx.createAnalyser();
    analyser.fftSize = 512;
    ctx.createMediaStreamSource(stream).connect(analyser);
    const samples = new Float32Array(analyser.fftSize);
    meter = setInterval(() => {
      analyser.getFloatTimeDomainData(samples);
      let sum = 0;
      for (const s of samples) sum += s * s;
      handlers.level?.(Math.min(1, Math.sqrt(sum / samples.length) * 8));
    }, 60);
  },

  async stop() {
    turn++;
    clearTimeout(silenceTimer);
    stopMeter();
    if (!transcriber || !stream) return "";
    transcriber.stop();
    await new Promise((r) => setTimeout(r, 600)); // let the last words finish transcribing
    stream.getTracks().forEach((t) => t.stop());
    stream = null;
    return `${heard.join(" ")} ${partial}`.replace(/\s+/g, " ").trim();
  },

  set onLevel(fn) { handlers.level = fn; },
  set onSilence(fn) { handlers.silence = fn; },
};
