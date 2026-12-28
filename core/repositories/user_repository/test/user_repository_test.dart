import 'package:models/models.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:test/test.dart';
import 'package:user_repository/user_repository.dart';

void main() {
  group('UserRepository', () {
    late SharedPreferences preferences;

    setUp(() async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      preferences = await SharedPreferences.getInstance();
    });

    test('returns user id and email from storage when present', () async {
      await preferences.setString(StorageKeys.userId.key, 'user-123');
      await preferences.setString(StorageKeys.email.key, 'user@example.com');

      final UserRepository userRepository = UserRepository(preferences);
      final User user = userRepository.getUser();

      expect(user.id, 'user-123');
      expect(user.email, 'user@example.com');
    });

    test('returns empty user id and email when storage has no value', () {
      final UserRepository userRepository = UserRepository(preferences);
      final User user = userRepository.getUser();

      expect(user.id, isEmpty);
      expect(user.email, isEmpty);
    });
  });
}
