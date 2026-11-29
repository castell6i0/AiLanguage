import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/uni.dart';
import '../../domain/entities/user_profile.dart';
import '../profile_providers.dart';

/// The user's own photo when they have one, otherwise Uni in their chosen color.
class UserAvatar extends ConsumerWidget {
  const UserAvatar({super.key, required this.profile, required this.size, this.tone, this.orbit = false});

  final UserProfile? profile;
  final double size;
  final UniTone? tone;
  final bool orbit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fallback = Uni(
      size: size,
      tone: tone ?? UniPalette.toneFromId(profile?.avatar),
      orbit: orbit,
    );
    final path = profile?.photoPath;
    if (path == null) return fallback;
    return switch (ref.watch(profilePhotoProvider(path))) {
      AsyncData(:final value) => ClipOval(
          child: Image.memory(value, width: size, height: size, fit: BoxFit.cover, gaplessPlayback: true),
        ),
      _ => fallback,
    };
  }
}
