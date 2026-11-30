import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../domain/models/ghost_portfolio.dart';
import '../../domain/models/user_baseline.dart';

/// Generates a high-contrast Neo-Brutalist PDF transaction slip
/// documenting the user's monthly unspent principal and resisted urges.
class PdfSlipGenerator {
  const PdfSlipGenerator();

  static const String _regularFontAsset = 'assets/fonts/RobotoMono-Regular.ttf';
  static const String _boldFontAsset = 'assets/fonts/RobotoMono-Bold.ttf';

  Future<(pw.Font, pw.Font, bool)> _resolveFonts() async {
    try {
      final regularData = await rootBundle.load(_regularFontAsset);
      final boldData = await rootBundle.load(_boldFontAsset);
      return (pw.Font.ttf(regularData), pw.Font.ttf(boldData), true);
    } catch (_) {
      return (pw.Font.courier(), pw.Font.courierBold(), false);
    }
  }

  /// Normalizes strings for PDF fonts so emojis, `₹`, smart quotes, or control
  /// characters never trigger missing-glyph exceptions or broken boxes.
  static String sanitizePdfText(String raw, {bool unicodeFont = true}) {
    var normalized = raw
        .replaceAll('₹', 'INR ')
        .replaceAll('“', '"')
        .replaceAll('”', '"')
        .replaceAll('‘', "'")
        .replaceAll('’', "'")
        .replaceAll('—', '-')
        .replaceAll('–', '-')
        .replaceAll('…', '...');

    final buffer = StringBuffer();
    for (final rune in normalized.runes) {
      if (rune < 0x20 || (rune >= 0x7F && rune <= 0x9F)) {
        buffer.write(' ');
        continue;
      }
      if (unicodeFont) {
        // RobotoMono covers BMP Latin, punctuation, symbols cleanly; drop astral emojis.
        if (rune <= 0x2BFF) {
          buffer.writeCharCode(rune);
        }
      } else {
        // Standard PDF Type1 Courier supports printable ASCII (0x20..0x7E) reliably.
        if (rune >= 0x20 && rune <= 0x7E) {
          buffer.writeCharCode(rune);
        }
      }
    }
    return buffer.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  Future<Uint8List> generate({
    required GhostPortfolioSummary portfolio,
    UserBaseline? baseline,
    DateTime? generatedAt,
  }) async {
    final pdf = pw.Document();
    final now = generatedAt ?? DateTime.now();
    final timestampStr = DateFormat('yyyy-MM-dd HH:mm').format(now);

    final (fontBody, fontBold, hasUnicodeFont) = await _resolveFonts();
    final fontHeadline = fontBold;

    String safe(String value) =>
        sanitizePdfText(value, unicodeFont: hasUnicodeFont);

    final currencyFormat = NumberFormat('#,##,###.##', 'en_IN');
    String formatMoney(double val) {
      if (!val.isFinite) return 'INR 0';
      return 'INR ${currencyFormat.format(val)}';
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(36),
        theme: pw.ThemeData.withFont(base: fontBody, bold: fontBold),
        footer: (pw.Context ctx) => pw.Column(
          mainAxisSize: pw.MainAxisSize.min,
          children: [
            pw.Divider(thickness: 1, color: PdfColors.black),
            pw.SizedBox(height: 8),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  '100% ON-DEVICE SQLITE | DETERMINISTIC ENGINE V1 | ZERO SERVER DATA',
                  style: pw.TextStyle(
                    font: fontBody,
                    fontSize: 7,
                    color: PdfColors.grey700,
                  ),
                ),
                pw.Text(
                  'tidnb.app • PAGE ${ctx.pageNumber}/${ctx.pagesCount}',
                  style: pw.TextStyle(
                    font: fontBold,
                    fontSize: 8,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
        build: (pw.Context ctx) => [
          // 1. Top Header Banner
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'THINGS I DID NOT BUY (TIDNB)',
                    style: pw.TextStyle(
                      font: fontHeadline,
                      fontSize: 16,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text(
                    'OFFLINE BEHAVIORAL WEALTH STATEMENT',
                    style: pw.TextStyle(
                      font: fontBody,
                      fontSize: 10,
                      color: PdfColors.grey700,
                    ),
                  ),
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text(
                    safe(portfolio.monthLabel),
                    style: pw.TextStyle(font: fontBold, fontSize: 12),
                  ),
                  pw.SizedBox(height: 2),
                  pw.Text(
                    'ISSUED: $timestampStr',
                    style: pw.TextStyle(
                      font: fontBody,
                      fontSize: 8,
                      color: PdfColors.grey700,
                    ),
                  ),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 12),
          pw.Divider(thickness: 2, color: PdfColors.black),
          pw.SizedBox(height: 16),

          // 2. Unspent Principal Hero Box
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.all(16),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.black, width: 2),
              color: PdfColors.grey100,
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'UNSPENT PRINCIPAL THIS MONTH',
                  style: pw.TextStyle(
                    font: fontBold,
                    fontSize: 10,
                    color: PdfColors.grey800,
                  ),
                ),
                pw.SizedBox(height: 6),
                pw.Text(
                  formatMoney(portfolio.totalUnspentPrincipal),
                  style: pw.TextStyle(
                    font: fontHeadline,
                    fontSize: 26,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 12),
                pw.Divider(thickness: 1, color: PdfColors.grey400),
                pw.SizedBox(height: 10),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    _buildSummaryItem(
                      title: 'FREEDOM DAYS WON',
                      value:
                          '+${portfolio.freedomDaysEarned.isFinite ? portfolio.freedomDaysEarned.toStringAsFixed(1) : '0.0'} DAYS',
                      fontBold: fontBold,
                      fontBody: fontBody,
                    ),
                    _buildSummaryItem(
                      title: 'AVOIDED MONTHLY EMI',
                      value: '${formatMoney(portfolio.avoidedMonthlyEmi)}/MO',
                      fontBold: fontBold,
                      fontBody: fontBody,
                    ),
                    _buildSummaryItem(
                      title: '5-YR ALT-REALITY (12%)',
                      value: formatMoney(portfolio.projectedFiveYearValue),
                      fontBold: fontBold,
                      fontBody: fontBody,
                    ),
                  ],
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 24),

          // 3. Resisted Impulses Table
          pw.Text(
            'DEFEATED IMPULSES LEDGER (${portfolio.resistedItems.length})',
            style: pw.TextStyle(
              font: fontBold,
              fontSize: 11,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 8),

          if (portfolio.resistedItems.isEmpty) ...[
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.all(20),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.grey400),
              ),
              child: pw.Center(
                child: pw.Text(
                  'NO TEMPTATIONS RECORDED THIS MONTH. VAULT IS CLEAR.',
                  style: pw.TextStyle(font: fontBody, fontSize: 10),
                ),
              ),
            ),
          ] else ...[
            pw.TableHelper.fromTextArray(
              headers: [
                'DATE',
                'ITEM / TEMPTATION',
                'CATEGORY',
                'VERDICT',
                'SAVED AMOUNT',
              ],
              data: portfolio.resistedItems.map((item) {
                final dateStr = DateFormat('dd MMM').format(item.createdAt);
                return [
                  dateStr,
                  safe(item.title),
                  safe(item.category.label),
                  safe(item.verdict.stampLabel),
                  formatMoney(item.price),
                ];
              }).toList(),
              headerStyle: pw.TextStyle(
                font: fontBold,
                fontSize: 8,
                fontWeight: pw.FontWeight.bold,
              ),
              cellStyle: pw.TextStyle(font: fontBody, fontSize: 8),
              headerDecoration: const pw.BoxDecoration(
                color: PdfColors.grey200,
              ),
              rowDecoration: const pw.BoxDecoration(
                border: pw.Border(
                  bottom: pw.BorderSide(color: PdfColors.grey300),
                ),
              ),
              cellPadding: const pw.EdgeInsets.symmetric(
                vertical: 6,
                horizontal: 6,
              ),
              cellAlignments: {
                0: pw.Alignment.centerLeft,
                1: pw.Alignment.centerLeft,
                2: pw.Alignment.centerLeft,
                3: pw.Alignment.centerLeft,
                4: pw.Alignment.centerRight,
              },
            ),
          ],
        ],
      ),
    );

    return pdf.save();
  }

  pw.Widget _buildSummaryItem({
    required String title,
    required String value,
    required pw.Font fontBold,
    required pw.Font fontBody,
  }) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          title,
          style: pw.TextStyle(
            font: fontBody,
            fontSize: 7,
            color: PdfColors.grey700,
          ),
        ),
        pw.SizedBox(height: 2),
        pw.Text(
          value,
          style: pw.TextStyle(
            font: fontBold,
            fontSize: 9,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
