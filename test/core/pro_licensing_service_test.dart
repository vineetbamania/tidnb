import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tidnb/core/services/pro_licensing_service.dart';

class _FakeInAppPurchase implements InAppPurchase {
  _FakeInAppPurchase({
    this.storeAvailable = true,
    this.hasProduct = true,
    this.launchSucceeds = true,
    this.onBuy,
    this.onRestore,
  });

  bool storeAvailable;
  bool hasProduct;
  bool launchSucceeds;
  void Function(StreamController<List<PurchaseDetails>> controller)? onBuy;
  void Function(StreamController<List<PurchaseDetails>> controller)? onRestore;

  final StreamController<List<PurchaseDetails>> controller =
      StreamController<List<PurchaseDetails>>.broadcast();
  final List<PurchaseDetails> completedPurchases = [];

  @override
  Stream<List<PurchaseDetails>> get purchaseStream => controller.stream;

  @override
  Future<bool> isAvailable() async => storeAvailable;

  @override
  Future<ProductDetailsResponse> queryProductDetails(
    Set<String> identifiers,
  ) async {
    if (!hasProduct) {
      return ProductDetailsResponse(
        productDetails: const [],
        notFoundIDs: identifiers.toList(),
      );
    }
    return ProductDetailsResponse(
      productDetails: [
        ProductDetails(
          id: ProLicensingService.proProductId,
          title: 'TIDNB Pro Lifetime',
          description: 'Unlimited cooling-off vaults',
          price: '₹499',
          rawPrice: 499,
          currencyCode: 'INR',
        ),
      ],
      notFoundIDs: const [],
    );
  }

  @override
  Future<bool> buyNonConsumable({required PurchaseParam purchaseParam}) async {
    if (!launchSucceeds) return false;
    scheduleMicrotask(() => onBuy?.call(controller));
    return true;
  }

  @override
  Future<void> completePurchase(PurchaseDetails purchase) async {
    completedPurchases.add(purchase);
  }

  @override
  Future<void> restorePurchases({String? applicationUserName}) async {
    scheduleMicrotask(() => onRestore?.call(controller));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);

  Future<void> dispose() => controller.close();
}

PurchaseDetails _makePurchase({
  required PurchaseStatus status,
  String? purchaseId = 'GPA.3311-8899-0011',
  String verificationPayload = 'signed-receipt-payload',
  bool pendingComplete = true,
}) {
  final details = PurchaseDetails(
    purchaseID: purchaseId,
    productID: ProLicensingService.proProductId,
    verificationData: PurchaseVerificationData(
      localVerificationData: verificationPayload,
      serverVerificationData: verificationPayload,
      source: 'test_store',
    ),
    transactionDate: '1700000000000',
    status: status,
  );
  details.pendingCompletePurchase = pendingComplete;
  return details;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('LocalProLicensingService Unit Tests', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('starts with isProUnlocked = false by default', () async {
      final service = LocalProLicensingService(billing: _FakeInAppPurchase());
      expect(await service.isProUnlocked(), isFalse);
      expect(await service.getCachedReceiptToken(), isNull);
    });

    test('purchaseProLifetime unlocks Pro only after verified PurchaseStatus.purchased and calls completePurchase', () async {
      final fakeIap = _FakeInAppPurchase(
        onBuy: (stream) {
          stream.add([
            _makePurchase(status: PurchaseStatus.pending),
            _makePurchase(
              status: PurchaseStatus.purchased,
              purchaseId: 'STORE-TX-9001',
            ),
          ]);
        },
      );
      addTearDown(fakeIap.dispose);

      final service = LocalProLicensingService(billing: fakeIap);
      final success = await service.purchaseProLifetime();
      expect(success, isTrue);

      expect(await service.isProUnlocked(), isTrue);
      expect(await service.getCachedReceiptToken(), 'STORE-TX-9001');
      expect(fakeIap.completedPurchases, hasLength(1));
      expect(fakeIap.completedPurchases.first.purchaseID, 'STORE-TX-9001');
    });

    test(
      'purchaseProLifetime fast-fails when verification data is empty',
      () async {
        final fakeIap = _FakeInAppPurchase(
          onBuy: (stream) {
            stream.add([
              _makePurchase(
                status: PurchaseStatus.purchased,
                purchaseId: 'EMPTY-PAYLOAD-TX',
                verificationPayload: '   ',
              ),
            ]);
          },
        );
        addTearDown(fakeIap.dispose);

        final service = LocalProLicensingService(
          billing: fakeIap,
          purchaseTimeout: const Duration(seconds: 10),
        );
        final stopwatch = Stopwatch()..start();
        final success = await service.purchaseProLifetime();
        stopwatch.stop();

        expect(success, isFalse);
        expect(stopwatch.elapsedMilliseconds, lessThan(1000));
        expect(await service.isProUnlocked(), isFalse);
        expect(fakeIap.completedPurchases, hasLength(1));
      },
    );

    test('purchaseProLifetime returns false and does not unlock when checkout is canceled', () async {
      final fakeIap = _FakeInAppPurchase(
        onBuy: (stream) {
          stream.add([_makePurchase(status: PurchaseStatus.canceled)]);
        },
      );
      addTearDown(fakeIap.dispose);

      final service = LocalProLicensingService(billing: fakeIap);
      final success = await service.purchaseProLifetime();

      expect(success, isFalse);
      expect(await service.isProUnlocked(), isFalse);
      expect(await service.getCachedReceiptToken(), isNull);
    });

    test('purchaseProLifetime returns false when store unavailable or payment fails', () async {
      final offlineIap = _FakeInAppPurchase(storeAvailable: false);
      addTearDown(offlineIap.dispose);

      final offlineService = LocalProLicensingService(billing: offlineIap);
      expect(await offlineService.purchaseProLifetime(), isFalse);

      final errorIap = _FakeInAppPurchase(
        onBuy: (stream) {
          stream.add([_makePurchase(status: PurchaseStatus.error)]);
        },
      );
      addTearDown(errorIap.dispose);

      final errorService = LocalProLicensingService(billing: errorIap);
      expect(await errorService.purchaseProLifetime(), isFalse);
      expect(await errorService.isProUnlocked(), isFalse);
    });

    test('restorePurchases verifies PurchaseStatus.restored on clean device and acknowledges transaction', () async {
      final fakeIap = _FakeInAppPurchase(
        onRestore: (stream) {
          stream.add([
            _makePurchase(
              status: PurchaseStatus.restored,
              purchaseId: 'RESTORE-TX-777',
            ),
          ]);
        },
      );
      addTearDown(fakeIap.dispose);

      final service = LocalProLicensingService(
        billing: fakeIap,
        restoreTimeout: const Duration(milliseconds: 250),
      );
      final result = await service.restorePurchases();

      expect(result.isRestored, isTrue);
      expect(result.receiptToken, 'RESTORE-TX-777');
      expect(await service.isProUnlocked(), isTrue);
      expect(fakeIap.completedPurchases, hasLength(1));
    });

    test('restorePurchases falls back to verified local receipt cache when offline', () async {
      SharedPreferences.setMockInitialValues({
        LocalProLicensingService.keyProUnlocked: true,
        LocalProLicensingService.keyProReceipt: 'CACHED-TX-123',
        LocalProLicensingService.keyProReceiptTag:
            LocalProLicensingService.computeReceiptTag('CACHED-TX-123'),
      });
      final offlineIap = _FakeInAppPurchase(storeAvailable: false);
      addTearDown(offlineIap.dispose);

      final service = LocalProLicensingService(billing: offlineIap);
      final result = await service.restorePurchases();

      expect(result.isRestored, isTrue);
      expect(result.message, contains('receipt cache'));
      expect(result.receiptToken, 'CACHED-TX-123');
    });

    test(
      'rejects bare unlocked boolean or mismatched integrity tag (AUD-006)',
      () async {
        SharedPreferences.setMockInitialValues({
          LocalProLicensingService.keyProUnlocked: true,
        });
        final offlineIap = _FakeInAppPurchase(storeAvailable: false);
        addTearDown(offlineIap.dispose);

        final bareService = LocalProLicensingService(billing: offlineIap);
        expect(await bareService.isProUnlocked(), isFalse);
        expect(await bareService.getCachedReceiptToken(), isNull);
        expect((await bareService.restorePurchases()).isRestored, isFalse);

        SharedPreferences.setMockInitialValues({
          LocalProLicensingService.keyProUnlocked: true,
          LocalProLicensingService.keyProReceipt: 'CACHED-TX-123',
          LocalProLicensingService.keyProReceiptTag: 'tampered-tag',
        });
        final tamperedService = LocalProLicensingService(billing: offlineIap);
        expect(await tamperedService.isProUnlocked(), isFalse);
        expect((await tamperedService.restorePurchases()).isRestored, isFalse);
      },
    );

    test(
      'restorePurchases returns clear failure when store reports no purchase',
      () async {
        final emptyIap = _FakeInAppPurchase(onRestore: (_) {});
        addTearDown(emptyIap.dispose);

        final service = LocalProLicensingService(
          billing: emptyIap,
          restoreTimeout: const Duration(milliseconds: 80),
        );
        final result = await service.restorePurchases();

        expect(result.isRestored, isFalse);
        expect(result.message, contains('No previous TIDNB Pro purchase'));
      },
    );

    test('resetProForTesting clears local state', () async {
      final fakeIap = _FakeInAppPurchase(
        onBuy: (stream) {
          stream.add([_makePurchase(status: PurchaseStatus.purchased)]);
        },
      );
      addTearDown(fakeIap.dispose);

      final service = LocalProLicensingService(billing: fakeIap);
      await service.purchaseProLifetime();
      expect(await service.isProUnlocked(), isTrue);

      await service.resetProForTesting();
      expect(await service.isProUnlocked(), isFalse);
      expect(await service.getCachedReceiptToken(), isNull);
    });
  });

  group('MockProLicensingService Unit Tests', () {
    test('initializes with specified pro state', () async {
      final freeMock = MockProLicensingService(initialPro: false);
      expect(await freeMock.isProUnlocked(), isFalse);

      final proMock = MockProLicensingService(initialPro: true);
      expect(await proMock.isProUnlocked(), isTrue);
    });

    test('simulates successful purchase', () async {
      final mock = MockProLicensingService(initialPro: false);
      final success = await mock.purchaseProLifetime();

      expect(success, isTrue);
      expect(await mock.isProUnlocked(), isTrue);
      expect(await mock.getCachedReceiptToken(), 'MOCK-RECEIPT-PRO-LIFETIME');
    });

    test('simulates failed purchase when configured', () async {
      final mock = MockProLicensingService(
        initialPro: false,
        purchaseShouldSucceed: false,
      );
      final success = await mock.purchaseProLifetime();

      expect(success, isFalse);
      expect(await mock.isProUnlocked(), isFalse);
    });

    test('simulates restore outcomes cleanly', () async {
      final mock = MockProLicensingService(restoreShouldSucceed: true);
      final successResult = await mock.restorePurchases();
      expect(successResult.isRestored, isTrue);
      expect(await mock.isProUnlocked(), isTrue);

      mock.restoreShouldSucceed = false;
      mock.customRestoreMessage = 'Store offline';
      final failResult = await mock.restorePurchases();
      expect(failResult.isRestored, isFalse);
      expect(failResult.message, 'Store offline');
    });

    test('returns false when product is missing or launch fails', () async {
      final prefs = await SharedPreferences.getInstance();

      final missingProductService = LocalProLicensingService(
        preferences: prefs,
        billing: _FakeInAppPurchase(hasProduct: false),
      );
      expect(await missingProductService.purchaseProLifetime(), isFalse);

      final launchFailService = LocalProLicensingService(
        preferences: prefs,
        billing: _FakeInAppPurchase(launchSucceeds: false),
      );
      expect(await launchFailService.purchaseProLifetime(), isFalse);
    });

    test(
      'fetchLocalizedPrice returns store price or null when unavailable',
      () async {
        final prefs = await SharedPreferences.getInstance();
        final availableService = LocalProLicensingService(
          preferences: prefs,
          billing: _FakeInAppPurchase(),
        );
        expect(await availableService.fetchLocalizedPrice(), '₹499');

        final unavailableService = LocalProLicensingService(
          preferences: prefs,
          billing: _FakeInAppPurchase(storeAvailable: false),
        );
        expect(await unavailableService.fetchLocalizedPrice(), isNull);
      },
    );

    test('startListening unlocks delayed Ask-to-Buy purchases and restore tolerates stale errors', () async {
      final prefs = await SharedPreferences.getInstance();
      final delayedIap = _FakeInAppPurchase(
        onRestore: (stream) {
          stream.add([
            _makePurchase(status: PurchaseStatus.error, pendingComplete: false),
            _makePurchase(
              status: PurchaseStatus.restored,
              purchaseId: 'RESTORED-AFTER-ERR',
            ),
          ]);
        },
      );
      addTearDown(delayedIap.dispose);

      var unlockedNotified = 0;
      final service = LocalProLicensingService(
        preferences: prefs,
        billing: delayedIap,
        restoreTimeout: const Duration(milliseconds: 200),
      );
      service.startListening(onProUnlocked: () => unlockedNotified++);

      final restoreResult = await service.restorePurchases();
      expect(restoreResult.isRestored, isTrue);
      expect(restoreResult.receiptToken, 'RESTORED-AFTER-ERR');
      expect(delayedIap.completedPurchases.map((p) => p.purchaseID).toList(), [
        'RESTORED-AFTER-ERR',
      ]);

      // Also test independent background stream purchase event
      await service.resetProForTesting();
      delayedIap.controller.add([
        _makePurchase(
          status: PurchaseStatus.purchased,
          purchaseId: 'DELAYED-ASK-TO-BUY',
        ),
      ]);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(await service.isProUnlocked(), isTrue);
      expect(await service.getCachedReceiptToken(), 'DELAYED-ASK-TO-BUY');
      expect(unlockedNotified, 1);
      expect(delayedIap.completedPurchases.map((p) => p.purchaseID).toList(), [
        'RESTORED-AFTER-ERR',
        'DELAYED-ASK-TO-BUY',
      ]);
      await service.dispose();
    });
  });
}
