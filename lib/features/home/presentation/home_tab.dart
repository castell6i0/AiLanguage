import '../../../app/routes.dart';
import '../../../core/widgets/cute_icons.dart';
import '../../../l10n/l10n.dart';
import 'learning_feature.dart';

/// The five tabs of the bottom bar, in bar order, with Home in the middle.
/// Each tab keeps its own navigation stack while the bar stays on screen.
enum HomeTab {
  vocabulary(LearningFeature.vocabulary),
  grammar(LearningFeature.grammar),
  home(null),
  conversation(LearningFeature.conversation),
  progress(LearningFeature.progress);

  const HomeTab(this.feature);

  /// The learning section this tab shows, or null for Home.
  final LearningFeature? feature;

  /// The tab that shows [feature], or null when the feature has no tab
  /// (it then opens as a page on top of the tabs).
  static HomeTab? of(LearningFeature feature) {
    for (final t in values) {
      if (t.feature == feature) return t;
    }
    return null;
  }

  String get location => feature == null ? AppRoutes.home : AppRoutes.learn(feature!.name);

  CuteIconData get icon => feature?.icon ?? CuteIcons.house;

  /// Short label under the icon.
  String label(AppLocalizations l) => switch (this) {
        home => l.navHome,
        conversation => l.navConversation,
        _ => feature!.title(l),
      };

  /// Full name for screen readers.
  String semanticLabel(AppLocalizations l) => feature?.title(l) ?? l.navHome;
}
