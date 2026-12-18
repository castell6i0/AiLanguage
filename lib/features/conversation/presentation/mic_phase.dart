/// The one state the mic button shows. Turn-based: the mic only opens on
/// [waitingUser], so the learner never talks over Uni.
enum MicPhase {
  aiSpeaking,
  waitingUser,
  listening,
  transcribing,
  thinking,
  error;

  bool get busy => this == transcribing || this == thinking;
}
