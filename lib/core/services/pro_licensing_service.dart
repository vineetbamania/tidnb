import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Result from a StoreKit / Google Play restore attempt.
class ProRestoreResult {
  const ProRestoreResult({
    required this.isRestored,
    required this.message,
    this.receiptToken,
  });

  final bool isRestored;
  final String message;
  final String? receiptToken;
}

/// Abstract contract for TIDNB Pro Lifetime unlock operations (Module 8).
abstract class ProLicensingService {
  static const String proProductId = 'tidnb_pro_lifetime';

  Future<bool> isProUnlocked();
  Future<String?> fetchLocalizedPrice();
  Future<bool> purchaseProLifetime();
  Future<ProRestoreResult> restorePurchases();
  Future<String?> getCachedReceiptToken();
  void startListening({void Function()? onProUnlocked});
  Future<void> dispose();
  Future<void> resetProForTesting();
}

/// Production implementation using SharedPreferences and verified InAppPurchase streams.
class LocalProLicensingService implements ProLicensingService {
  LocalProLicensingService({
    this.preferences,
    this.billing,
    this.purchaseTimeout = const Duration(seconds: 60),
    this.restoreTimeout = const Duration(seconds: 6),
  });

  SharedPreferences? preferences;
  final InAppPurchase? billing;
  final Duration purchaseTimeout;
  final Duration restoreTimeout;
  StreamSubscription<List<PurchaseDetails>>? _backgroundSubscription;
  void Function()? _onProUnlockedCallback;
  int _activeFlowCount = 0;

  static const String keyProUnlocked = 'tidnb_pro_lifetime_unlocked';
  static const String keyProReceipt = 'tidnb_pro_receipt_token';
  static const String keyProReceiptTag = 'tidnb_pro_receipt_tag';
  static const String keyProPurchasedAt = 'tidnb_pro_purchased_at';

  /// Computes a deterministic local consistency tag binding [receiptToken]
  /// to [ProLicensingService.proProductId] so bare boolean preference flips
  /// cannot grant Pro entitlement without a verified store token.
  static String computeReceiptTag(String receiptToken) {
    final bytes = utf8.encode(
      '${ProLicensingService.proProductId}::$receiptToken::TIDNB-ENTITLEMENT-V1',
    );
    var h1 = 0x811c9dc5;
    var h2 = 0x9e3779b9;
    for (final b in bytes) {
      h1 = ((h1 ^ b) * 0x01000193) & 0xffffffff;
      h2 = ((h2 + b + (h1 & 0xff)) * 0x85ebca6b) & 0xffffffff;
    }
    final p1 = h1.toRadixString(16).padLeft(8, '0');
    final p2 = h2.toRadixString(16).padLeft(8, '0');
    return '$p1$p2';
  }

  InAppPurchase? _resolveBilling() {
    if (billing != null) return billing;
    final supportedPlatform =
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.macOS;
    if (!supportedPlatform) return null;
    try {
      return InAppPurchase.instance;
    } catch (_) {
      return null;
    }
  }

  Future<SharedPreferences?> _getPrefs() async {
    if (preferences != null) return preferences;
    try {
      preferences = await SharedPreferences.getInstance().timeout(
        const Duration(milliseconds: 500),
      );
      return preferences;
    } catch (_) {
      return null;
    }
  }

  bool _hasValidLocalEntitlement(SharedPreferences? prefs) {
    final unlocked = prefs?.getBool(keyProUnlocked) ?? false;
    final token = prefs?.getString(keyProReceipt)?.trim() ?? '';
    final tag = prefs?.getString(keyProReceiptTag)?.trim() ?? '';
    if (!unlocked || token.isEmpty || tag.isEmpty) return false;
    return tag == computeReceiptTag(token);
  }

  @override
  Future<String?> fetchLocalizedPrice() async {
    final iap = _resolveBilling();
    if (iap == null) return null;
    try {
      final available = await iap.isAvailable();
      if (!available) return null;
      final response = await iap
          .queryProductDetails({ProLicensingService.proProductId})
          .timeout(const Duration(seconds: 5));
      if (response.productDetails.isEmpty) return null;
      final price = response.productDetails.first.price.trim();
      return price.isEmpty ? null : price;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<bool> isProUnlocked() async {
    final prefs = await _getPrefs();
    return _hasValidLocalEntitlement(prefs);
  }

  @override
  Future<String?> getCachedReceiptToken() async {
    final prefs = await _getPrefs();
    if (!_hasValidLocalEntitlement(prefs)) return null;
    return prefs?.getString(keyProReceipt);
  }

  bool _hasValidVerificationData(PurchaseDetails details) {
    return details.verificationData.localVerificationData.trim().isNotEmpty ||
        details.verificationData.serverVerificationData.trim().isNotEmpty;
  }

  Future<void> _persistVerifiedPurchase(
    SharedPreferences? prefs,
    PurchaseDetails details,
  ) async {
    final id = details.purchaseID?.trim();
    final token = (id != null && id.isNotEmpty)
        ? id
        : 'TIDNB-PRO-${details.transactionDate ?? DateTime.now().millisecondsSinceEpoch}';
    await prefs?.setBool(keyProUnlocked, true);
    await prefs?.setString(keyProReceipt, token);
    await prefs?.setString(keyProReceiptTag, computeReceiptTag(token));
    await prefs?.setString(keyProPurchasedAt, DateTime.now().toIso8601String());
  }

  Future<PurchaseDetails?> _runWithPurchaseStream({
    required InAppPurchase iap,
    required Future<bool> Function() trigger,
    required Set<PurchaseStatus> acceptedStatuses,
    required Duration timeout,
    bool abortOnErrorOrCancel = true,
  }) async {
    final completer = Completer<PurchaseDetails?>();
    late final StreamSubscription<List<PurchaseDetails>> sub;

    sub = iap.purchaseStream.listen(
      (purchases) async {
        for (final purchase in purchases) {
          if (purchase.productID != ProLicensingService.proProductId) {
            continue;
          }
          if (purchase.status == PurchaseStatus.pending) {
            continue;
          }

          if (acceptedStatuses.contains(purchase.status)) {
            if (purchase.pendingCompletePurchase) {
              try {
                await iap.completePurchase(purchase);
              } catch (_) {}
            }
            if (!completer.isCompleted) {
              completer.complete(
                _hasValidVerificationData(purchase) ? purchase : null,
              );
            }
            return;
          }

          if (purchase.status == PurchaseStatus.error ||
              purchase.status == PurchaseStatus.canceled) {
            if (purchase.pendingCompletePurchase) {
              try {
                await iap.completePurchase(purchase);
              } catch (_) {}
            }
            if (abortOnErrorOrCancel && !completer.isCompleted) {
              completer.complete(null);
              return;
            }
          }
        }
      },
      onError: (_) {
        if (!completer.isCompleted) {
          completer.complete(null);
        }
      },
    );

    _activeFlowCount++;
    try {
      final launched = await trigger();
      if (!launched) {
        return null;
      }
      return await completer.future.timeout(timeout, onTimeout: () => null);
    } finally {
      _activeFlowCount = math.max(0, _activeFlowCount - 1);
      await sub.cancel();
    }
  }

  @override
  Future<bool> purchaseProLifetime() async {
    final prefs = await _getPrefs();
    final iap = _resolveBilling();
    if (iap == null) {
      return false;
    }

    try {
      final available = await iap.isAvailable();
      if (!available) return false;

      final response = await iap
          .queryProductDetails({ProLicensingService.proProductId})
          .timeout(const Duration(seconds: 5));
      if (response.productDetails.isEmpty) return false;

      final purchaseParam = PurchaseParam(
        productDetails: response.productDetails.first,
      );

      final verified = await _runWithPurchaseStream(
        iap: iap,
        acceptedStatuses: const {
          PurchaseStatus.purchased,
          PurchaseStatus.restored,
        },
        timeout: purchaseTimeout,
        trigger: () => iap.buyNonConsumable(purchaseParam: purchaseParam),
      );

      if (verified == null) {
        return false;
      }

      await _persistVerifiedPurchase(prefs, verified);
      return true;
    } catch (e) {
      debugPrint('InAppPurchase execution note: $e');
      return false;
    }
  }

  @override
  Future<ProRestoreResult> restorePurchases() async {
    final prefs = await _getPrefs();
    final hasValidCache = _hasValidLocalEntitlement(prefs);
    final cachedToken = hasValidCache ? prefs?.getString(keyProReceipt) : null;

    final iap = _resolveBilling();
    if (iap != null) {
      try {
        final available = await iap.isAvailable();
        if (available) {
          final restored = await _runWithPurchaseStream(
            iap: iap,
            acceptedStatuses: const {
              PurchaseStatus.restored,
              PurchaseStatus.purchased,
            },
            timeout: restoreTimeout,
            abortOnErrorOrCancel: false,
            trigger: () async {
              await iap.restorePurchases();
              return true;
            },
          );

          if (restored != null) {
            await _persistVerifiedPurchase(prefs, restored);
            final savedToken = prefs?.getString(keyProReceipt);
            return ProRestoreResult(
              isRestored: true,
              message: 'Pro Lifetime restored from store receipt.',
              receiptToken: savedToken,
            );
          }

          if (hasValidCache && cachedToken != null) {
            return ProRestoreResult(
              isRestored: true,
              message: 'Pro Lifetime verified from device receipt cache.',
              receiptToken: cachedToken,
            );
          }

          return const ProRestoreResult(
            isRestored: false,
            message:
                'No previous TIDNB Pro purchase found for this store account.',
          );
        }
      } catch (_) {
        // Fall through to cached check if store call fails offline.
      }
    }

    if (hasValidCache && cachedToken != null) {
      return ProRestoreResult(
        isRestored: true,
        message: 'Pro Lifetime verified from device receipt cache.',
        receiptToken: cachedToken,
      );
    }

    return const ProRestoreResult(
      isRestored: false,
      message: 'App store unavailable. Connect to internet to refresh.',
    );
  }

  @override
  void startListening({void Function()? onProUnlocked}) {
    _onProUnlockedCallback = onProUnlocked;
    if (_backgroundSubscription != null) return;
    final iap = _resolveBilling();
    if (iap == null) return;
    _backgroundSubscription = iap.purchaseStream.listen((purchases) async {
      if (_activeFlowCount > 0) return;
      for (final purchase in purchases) {
        if (purchase.productID != ProLicensingService.proProductId) continue;
        if ((purchase.status == PurchaseStatus.purchased ||
                purchase.status == PurchaseStatus.restored) &&
            _hasValidVerificationData(purchase)) {
          if (purchase.pendingCompletePurchase) {
            try {
              await iap.completePurchase(purchase);
            } catch (_) {}
          }
          final prefs = await _getPrefs();
          await _persistVerifiedPurchase(prefs, purchase);
          _onProUnlockedCallback?.call();
        }
      }
    }, onError: (_) {});
  }

  @override
  Future<void> dispose() async {
    await _backgroundSubscription?.cancel();
    _backgroundSubscription = null;
    _onProUnlockedCallback = null;
  }

  @override
  Future<void> resetProForTesting() async {
    final prefs = await _getPrefs();
    await prefs?.remove(keyProUnlocked);
    await prefs?.remove(keyProReceipt);
    await prefs?.remove(keyProReceiptTag);
    await prefs?.remove(keyProPurchasedAt);
  }
}

/// In-memory mock service for deterministic testing.
class MockProLicensingService implements ProLicensingService {
  MockProLicensingService({
    bool initialPro = false,
    this.purchaseShouldSucceed = true,
    this.restoreShouldSucceed = true,
    this.customRestoreMessage,
    this.receiptToken,
    this.localizedPrice = '₹1,999',
  }) : _isUnlocked = initialPro;

  bool _isUnlocked;
  bool purchaseShouldSucceed;
  bool restoreShouldSucceed;
  String? customRestoreMessage;
  String? receiptToken;
  String? localizedPrice;

  @override
  Future<String?> fetchLocalizedPrice() async => localizedPrice;

  @override
  Future<bool> isProUnlocked() async => _isUnlocked;

  @override
  Future<String?> getCachedReceiptToken() async => receiptToken;

  @override
  Future<bool> purchaseProLifetime() async {
    if (purchaseShouldSucceed) {
      _isUnlocked = true;
      receiptToken ??= 'MOCK-RECEIPT-PRO-LIFETIME';
      return true;
    }
    return false;
  }

  @override
  Future<ProRestoreResult> restorePurchases() async {
    if (restoreShouldSucceed) {
      _isUnlocked = true;
      receiptToken ??= 'MOCK-RESTORED-RECEIPT';
      return ProRestoreResult(
        isRestored: true,
        message:
            customRestoreMessage ??
            'Pro Lifetime restored successfully. Welcome back.',
        receiptToken: receiptToken,
      );
    } else {
      return ProRestoreResult(
        isRestored: false,
        message:
            customRestoreMessage ??
            'No cached purchase found. Connect to internet to refresh.',
      );
    }
  }

  @override
  void startListening({void Function()? onProUnlocked}) {}

  @override
  Future<void> dispose() async {}

  @override
  Future<void> resetProForTesting() async {
    _isUnlocked = false;
    receiptToken = null;
  }
}
