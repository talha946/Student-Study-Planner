
import '../../../core/database/database_helper.dart';
import '../domain/authentication_repository.dart';
import '../domain/user_model.dart';

class AuthenticationRepositoryImpl
    implements AuthenticationRepository {
  final DatabaseHelper _databaseHelper = DatabaseHelper.instance;

  @override
  Future<int> registerUser(
      String name,
      String email,
      String password,
      ) async {
    return await _databaseHelper.registerUser(
      name,
      email,
      password,
    );
  }

  @override
  Future<UserModel?> authenticateUser(
      String email,
      String password,
      ) async {
    final user = await _databaseHelper.authenticateUser(
      email,
      password,
    );

    if (user == null) return null;

    return UserModel(
      id: user['id'] as int,
      name: user['name'] as String,
      email: user['email'] as String,
    );
  }

  @override
  Future<int> updateUserName(
      int userId,
      String newName,
      ) async {
    return await _databaseHelper.updateUserName(
      userId,
      newName,
    );
  }

  @override
  Future<bool> changeUserPassword(
      int userId,
      String currentPassword,
      String newPassword,
      ) async {
    return await _databaseHelper.changeUserPassword(
      userId,
      currentPassword,
      newPassword,
    );
  }

  @override
  Future<bool> resetPassword(
      String email,
      String newPassword,
      ) async {
    return await _databaseHelper.resetPassword(
      email,
      newPassword,
    );
  }
}
