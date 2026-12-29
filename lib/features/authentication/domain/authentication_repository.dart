
import 'user_model.dart';

abstract class AuthenticationRepository {
  Future<int> registerUser(
      String name,
      String email,
      String password,
      );

  Future<UserModel?> authenticateUser(
      String email,
      String password,
      );

  Future<int> updateUserName(
      int userId,
      String newName,
      );

  Future<bool> changeUserPassword(
      int userId,
      String currentPassword,
      String newPassword,
      );

  Future<bool> resetPassword(
      String email,
      String newPassword,
      );
}
