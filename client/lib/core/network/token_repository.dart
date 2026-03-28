import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'token_repository.g.dart';

@riverpod
class TokenRepository extends _$TokenRepository {
  final _storage = const FlutterSecureStorage();
  static const _accessTokenKey = 'access_token';

  @override
  Future<String?> build() async {
    return await _storage.read(key: _accessTokenKey);
  }

  Future<void> saveToken(String token) async {
    await _storage.write(key: _accessTokenKey, value: token);
    state = AsyncData(token);
  }

  Future<void> deleteToken() async {
    await _storage.delete(key: _accessTokenKey);
    state = const AsyncData(null);
  }
}
