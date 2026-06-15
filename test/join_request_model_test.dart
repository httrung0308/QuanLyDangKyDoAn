import 'package:flutter_test/flutter_test.dart';
import 'package:doan_phase1_giaodien/models/join_request_model.dart';

void main() {
  group('JoinRequestModel.fromRestJson', () {
    test('maps backend displayName and requestedAt fields', () {
      final request = JoinRequestModel.fromRestJson({
        'id': 'request-1',
        'groupId': 'group-1',
        'userId': 'user-1',
        'displayName': 'Nguyen Van A',
        'status': 'pending',
        'requestedAt': '2026-05-22T07:15:00Z',
      });

      expect(request.id, 'request-1');
      expect(request.groupId, 'group-1');
      expect(request.userId, 'user-1');
      expect(request.userName, 'Nguyen Van A');
      expect(request.createdAt, '2026-05-22T07:15:00Z');
      expect(request.isPending, isTrue);
    });

    test('treats backend approved status as accepted', () {
      final request = JoinRequestModel.fromRestJson({
        'id': 'request-2',
        'status': 'approved',
      });

      expect(request.isAccepted, isTrue);
      expect(request.isRejected, isFalse);
    });
  });
}
