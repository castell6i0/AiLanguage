import '../../../../core/result/result.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../entities/user_profile.dart';

abstract interface class ProfileRepository {
  Stream<UserProfile?> watch(String uid);

  Future<Result<UserProfile>> ensure(AppUser user);

  Future<Result<void>> update(UserProfile profile);
}
