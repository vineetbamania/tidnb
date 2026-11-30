import 'package:flutter_test/flutter_test.dart';
import 'package:tidnb/domain/models/urge_item.dart';

import '../helpers/test_fixtures.dart';

void main() {
  group('UrgeItem Model & Helpers', () {
    test('verifies lock expiration and remaining lock duration', () {
      final now = DateTime(2026, 6, 15, 12, 0, 0);

      // Item unlocking in 3 days
      final activeItem = TestFixtures.emiTrapUrge(
        createdAt: now,
        unlockAt: now.add(const Duration(days: 3, hours: 4)),
      );

      expect(activeItem.isLockExpired(now), isFalse);
      expect(activeItem.remainingLockDuration(now).inDays, 3);
      expect(activeItem.remainingLockDuration(now).inHours, 76);

      // Past unlock date
      final expiredNow = now.add(const Duration(days: 4));
      expect(activeItem.isLockExpired(expiredNow), isTrue);
      expect(activeItem.remainingLockDuration(expiredNow), Duration.zero);
    });

    test(
      'isResisted returns true only for killed and survivedWithoutAction',
      () {
        final active = TestFixtures.emiTrapUrge();
        final killed = active.copyWith(status: UrgeStatus.killed);
        final survived = active.copyWith(
          status: UrgeStatus.survivedWithoutAction,
        );
        final bought = active.copyWith(status: UrgeStatus.bought);

        expect(active.isResisted, isFalse);
        expect(killed.isResisted, isTrue);
        expect(survived.isResisted, isTrue);
        expect(bought.isResisted, isFalse);
      },
    );

    test('serializes toMap and deserializes fromMap correctly', () {
      final item = TestFixtures.dustCollectorUrge();
      final map = item.toMap();

      expect(map['id'], item.id);
      expect(map['title'], 'Leica Q3 Camera');
      expect(map['price'], 240000.0);
      expect(map['category'], item.category.name);
      expect(map['verdict'], item.verdict.name);
      expect(map['status'], item.status.dbValue);
      expect(map['cravings_resisted_count'], 0);

      final restored = UrgeItem.fromMap(map);
      expect(restored.cravingsResistedCount, 0);
      expect(restored.id, item.id);
      expect(restored.title, item.title);
      expect(restored.price, item.price);
      expect(restored.category, item.category);
      expect(restored.verdict, item.verdict);
      expect(restored.status, item.status);
    });

    test('copyWith updates properties without mutating original', () {
      final item = TestFixtures.dustCollectorUrge();
      final updated = item.copyWith(
        status: UrgeStatus.killed,
        ignoredCheckins: 3,
        cravingsResistedCount: 5,
      );

      expect(item.status, UrgeStatus.activeVault);
      expect(item.ignoredCheckins, 0);
      expect(item.cravingsResistedCount, 0);
      expect(updated.status, UrgeStatus.killed);
      expect(updated.ignoredCheckins, 3);
      expect(updated.cravingsResistedCount, 5);
      expect(updated.id, item.id);
    });

    test('UrgeStatus.fromDb falls back to activeVault for unknown strings', () {
      expect(UrgeStatus.fromDb('unknown_db_status'), UrgeStatus.activeVault);
    });
  });
}
