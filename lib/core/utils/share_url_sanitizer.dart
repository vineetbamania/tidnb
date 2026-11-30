class SharedUrlPayload {
  const SharedUrlPayload({required this.sanitizedUrl, this.suggestedTitle});

  final String sanitizedUrl;
  final String? suggestedTitle;
}

/// Pure on-device parser & privacy sanitizer for URLs shared via OS Share Sheet (§5.2).
class ShareUrlSanitizer {
  static final RegExp _urlRegex = RegExp(
    r'https://[^\s<>\"\x27)]+',
    caseSensitive: false,
  );

  static const Set<String> _exactTrackingParams = {
    'aff_id',
    'affiliate',
    'affiliate_id',
    'tag',
    'ref',
    'ref_',
    'referrer',
    'fbclid',
    'gclid',
    'dclid',
    'yclid',
    'mc_cid',
    'mc_eid',
    'igshid',
    'si',
    'smid',
    'psc',
    'sprefix',
    'crid',
    'dib',
    'dib_tag',
    'srsltid',
  };

  static bool _isTrackingParam(String key) {
    final lower = key.toLowerCase();
    return lower.startsWith('utm_') ||
        lower.startsWith('pf_rd_') ||
        lower.startsWith('pd_rd_') ||
        _exactTrackingParams.contains(lower);
  }

  static String sanitizeUrl(Uri uri) {
    final cleanParams = <String, List<String>>{};
    uri.queryParametersAll.forEach((key, values) {
      if (!_isTrackingParam(key)) {
        cleanParams[key] = values;
      }
    });

    final sanitized = cleanParams.isEmpty
        ? Uri(
            scheme: uri.scheme,
            userInfo: uri.userInfo,
            host: uri.host,
            port: uri.hasPort ? uri.port : null,
            path: uri.path,
            fragment: uri.hasFragment ? uri.fragment : null,
          )
        : uri.replace(queryParameters: cleanParams);
    return sanitized.toString();
  }

  static SharedUrlPayload? parseSharedText(String? rawText) {
    if (rawText == null || rawText.trim().isEmpty) return null;
    final match = _urlRegex.firstMatch(rawText);
    if (match == null) return null;

    var matched = match.group(0) ?? '';
    while (matched.isNotEmpty &&
        '.,;!?'.contains(matched[matched.length - 1])) {
      matched = matched.substring(0, matched.length - 1);
    }

    final parsed = Uri.tryParse(matched);
    if (parsed == null ||
        parsed.scheme.toLowerCase() != 'https' ||
        !parsed.hasAuthority) {
      return null;
    }

    final sanitizedUrl = sanitizeUrl(parsed);
    final beforeUrl = rawText.substring(0, match.start).trim();
    final cleanedPrefix = beforeUrl
        .replaceAll(
          RegExp(r'^(check out|look at|share|buy)\s+', caseSensitive: false),
          '',
        )
        .replaceAll(RegExp(r'[:\-\s]+$'), '')
        .trim();

    String? title;
    if (cleanedPrefix.isNotEmpty) {
      title = cleanedPrefix;
    } else {
      title = _extractTitleFromPath(parsed);
    }

    return SharedUrlPayload(
      sanitizedUrl: sanitizedUrl,
      suggestedTitle: (title != null && title.isNotEmpty) ? title : null,
    );
  }

  static String? _extractTitleFromPath(Uri uri) {
    final segments = uri.pathSegments.where((s) {
      final lower = s.toLowerCase();
      return s.trim().isNotEmpty &&
          lower != 'dp' &&
          lower != 'gp' &&
          lower != 'product' &&
          lower != 'p' &&
          !RegExp(r'^[bB]0[a-zA-Z0-9]{8}$|^\d+$').hasMatch(s);
    }).toList();
    if (segments.isEmpty) return null;

    // Pick longest descriptive slug segment
    segments.sort((a, b) => b.length.compareTo(a.length));
    final slug = Uri.decodeComponent(segments.first)
        .replaceAll(RegExp(r'[-_]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (slug.length < 3) return null;
    return slug.length > 60 ? slug.substring(0, 60).trim() : slug;
  }
}
