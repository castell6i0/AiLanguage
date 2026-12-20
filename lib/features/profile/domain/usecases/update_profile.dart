import '../../../../core/error/failure.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/validators.dart';
import '../entities/user_profile.dart';
import '../repositories/profile_repository.dart';

class UpdateProfile extends UseCase<void, UserProfile> {
  const UpdateProfile(this._profiles);

  final ProfileRepository _profiles;

  @override
  Future<Result<void>> call(UserProfile params) async {
    final name = params.displayName.trim();
    if (!Validators.isName(name) || !Validators.isShortName(name)) {
      return const Err(DataFailure('invalid displayName'));
    }
    if (params.dailyGoal < UserProfile.minDailyGoal || params.dailyGoal > UserProfile.maxDailyGoal) {
      return const Err(DataFailure('invalid dailyGoal'));
    }
    return _profiles.update(params.copyWith(displayName: name));
  }
}
