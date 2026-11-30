import 'package:flutter_test/flutter_test.dart';
import 'package:tidnb/core/utils/share_url_sanitizer.dart';

void main() {
  group('ShareUrlSanitizer', () {
    test('strips known tracking parameters and keeps product query params', () {
      const raw =
          'https://shop.example.com/item?sku=42&utm_source=ig&fbclid=xyz&gclid=123&aff_id=99&ref=share';
      final payload = ShareUrlSanitizer.parseSharedText(raw);

      expect(payload, isNotNull);
      expect(payload?.sanitizedUrl, 'https://shop.example.com/item?sku=42');
    });

    test('strips all query params cleanly without trailing question mark', () {
      const raw =
          'Check out Sony WH-1000XM5: https://amazon.in/dp/B09XS7JWHH?tag=aff-21&pf_rd_r=XYZ&utm_campaign=deal';
      final payload = ShareUrlSanitizer.parseSharedText(raw);

      expect(payload, isNotNull);
      expect(payload?.sanitizedUrl, 'https://amazon.in/dp/B09XS7JWHH');
      expect(payload?.suggestedTitle, 'Sony WH-1000XM5');
    });

    test('extracts readable slug title from URL path when share has no prefix', () {
      const raw =
          'https://store.example.com/sony-a7-iv-mirrorless-camera/dp/B09JZT6YK5?si=abc123';
      final payload = ShareUrlSanitizer.parseSharedText(raw);

      expect(payload, isNotNull);
      expect(
        payload?.sanitizedUrl,
        'https://store.example.com/sony-a7-iv-mirrorless-camera/dp/B09JZT6YK5',
      );
      expect(payload?.suggestedTitle, 'sony a7 iv mirrorless camera');
    });

    test('rejects insecure http:// and other non-HTTPS schemes', () {
      expect(
        ShareUrlSanitizer.parseSharedText('http://shop.example.com/item'),
        isNull,
      );
      expect(ShareUrlSanitizer.parseSharedText('javascript:alert(1)'), isNull);
      expect(
        ShareUrlSanitizer.parseSharedText('ftp://files.example.com/item'),
        isNull,
      );
    });

    test('returns null for blank or non-URL strings', () {
      expect(ShareUrlSanitizer.parseSharedText(null), isNull);
      expect(ShareUrlSanitizer.parseSharedText('   '), isNull);
      expect(
        ShareUrlSanitizer.parseSharedText('just plain notes without links'),
        isNull,
      );
    });
  });
}
