import 'package:intl/intl.dart';

/// Indian Rupee (`₹`) formatting utilities for TIDNB.
class CurrencyFormatter {
  CurrencyFormatter._();

  static final NumberFormat _exactInr = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  /// Formats an amount using Indian numbering commas, e.g., `₹42,500` or `₹1,50,000`.
  static String formatExact(double amount) {
    if (amount.isNaN || amount.isInfinite) return '₹0';
    return _exactInr.format(amount.round());
  }

  /// Formats large amounts compactly (Lakhs/Crores) for tight editorial spaces.
  /// Example: `180000` -> `₹1.8L`, `42500` -> `₹42,500`.
  static String formatCompact(double amount) {
    if (amount.isNaN || amount.isInfinite) return '₹0';
    if (amount >= 10000000) {
      final crores = amount / 10000000;
      return '₹${_trimTrailingZero(crores)}Cr';
    }
    if (amount >= 100000) {
      final lakhs = amount / 100000;
      return '₹${_trimTrailingZero(lakhs)}L';
    }
    return formatExact(amount);
  }

  static String _trimTrailingZero(double value) {
    final fixed = value.toStringAsFixed(1);
    return fixed.endsWith('.0') ? fixed.substring(0, fixed.length - 2) : fixed;
  }
}
