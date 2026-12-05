import 'package:boilerplate_2026/core/models/auth_model/model_data_user.dart';
import 'package:boilerplate_2026/core/services/http_services/http_connection.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Unit Tests - Models & API Response', () {
    test('ApiResponse parses json correctly', () {
      final json = {
        'status': 'success',
        'message': 'OK',
        'errors': null,
        'data': {'id': 1, 'name': 'Tester'}
      };
      final apiResponse = ApiResponse<Map<String, dynamic>>.fromJson(json, 200);

      expect(apiResponse.statusCode, 200);
      expect(apiResponse.success, isTrue);
      expect(apiResponse.status, 'success');
      expect(apiResponse.message, 'OK');
      expect(apiResponse.data?['id'], 1);
    });

    test('User copyWith and toJson works correctly', () {
      final user = User(
        id: 1,
        uuid: 'test-uuid-123',
        name: 'John Doe',
        email: 'john@example.com',
      );

      final updatedUser = user.copyWith(name: 'Jane Doe');

      expect(updatedUser.id, 1);
      expect(updatedUser.uuid, 'test-uuid-123');
      expect(updatedUser.name, 'Jane Doe');
      expect(updatedUser.email, 'john@example.com');

      final json = updatedUser.toJson();
      expect(json['id'], 1);
      expect(json['uuid'], 'test-uuid-123');
      expect(json['name'], 'Jane Doe');
    });
  });
}
