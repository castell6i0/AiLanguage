import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/cute_icons.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/submit_state.dart';
import '../../../../core/widgets/uni.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/usecases/profile_photo.dart';
import '../profile_providers.dart';
import 'user_avatar.dart';

class AvatarEditor extends ConsumerStatefulWidget {
  const AvatarEditor({super.key, required this.profile, required this.tone});

  final UserProfile profile;
  final UniTone tone;

  @override
  ConsumerState<AvatarEditor> createState() => _AvatarEditorState();
}

class _AvatarEditorState extends ConsumerState<AvatarEditor> with SubmitState {
  static const _box = 176.0;
  static const _photo = 148.0;

  void _toast(String message) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));

  Future<void> _pick() async {
    final file = await ref.read(imagePickerProvider).pickImage(
          source: ImageSource.gallery,
          maxWidth: 512,
          maxHeight: 512,
          imageQuality: 85,
        );
    if (file == null || !mounted) return;
    final bytes = await file.readAsBytes();
    final ok = await submit(
      () => ref.read(changeProfilePhotoProvider)(ChangePhotoParams(profile: widget.profile, bytes: bytes)),
    );
    if (ok && mounted) _toast(context.l10n.photoUpdated);
  }

  Future<void> _remove() async {
    final ok = await submit(() => ref.read(removeProfilePhotoProvider)(widget.profile));
    if (ok && mounted) _toast(context.l10n.photoRemoved);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final hasPhoto = widget.profile.hasPhoto;
    return Column(
      children: [
        SizedBox.square(
          dimension: _box,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Center(
                child: AnimatedSwitcher(
                  duration: Motion.medium,
                  transitionBuilder: (child, a) => ScaleTransition(scale: a, child: child),
                  child: hasPhoto
                      ? Container(
                          key: ValueKey(widget.profile.photoPath),
                          padding: const EdgeInsets.all(Space.xs),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: c.surface,
                            border: Border.all(color: c.primary, width: 3),
                          ),
                          child: UserAvatar(profile: widget.profile, size: _photo - Space.sm - 6),
                        )
                      : Uni(key: ValueKey(widget.tone), size: _box, tone: widget.tone, mood: UniMood.wink),
                ),
              ),
              if (hasPhoto)
                Align(
                  alignment: const Alignment(-1.05, 1.05),
                  child: Uni(size: 64, tone: widget.tone, orbit: false),
                ),
              Align(
                alignment: hasPhoto ? const Alignment(0.88, 0.88) : const Alignment(0.72, 0.72),
                child: RoundIconButton(
                  icon: CuteIcons.cameraPlus,
                  tooltip: hasPhoto ? l.photoChange : l.photoAdd,
                  iconColor: c.primary,
                  onPressed: busy ? () {} : _pick,
                ),
              ),
              if (busy)
                Center(
                  child: SizedBox.square(
                    dimension: 40,
                    child: CircularProgressIndicator(strokeWidth: 4, color: c.primary),
                  ),
                ),
            ],
          ),
        ),
        if (hasPhoto) ...[
          const SizedBox(height: Space.sm),
          AppLinkButton(label: l.photoRemove, onPressed: busy ? () {} : _remove),
        ],
        ErrorBanner(message: failure == null ? null : l.failure(failure!)),
      ],
    );
  }
}
