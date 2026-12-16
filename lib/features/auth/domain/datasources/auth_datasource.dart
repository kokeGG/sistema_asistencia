import '../domain.dart';

abstract class AuthDataSource {
  Future<User> login(String email, String password);
}
