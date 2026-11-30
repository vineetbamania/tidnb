import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../domain/models/ghost_portfolio.dart';
import '../../domain/models/user_baseline.dart';

/// Generates a high-contrast Neo-Brutalist PDF transaction slip
/// documenting the user's monthly unspent principal and resisted urges.
class PdfSlipGenerator {
  const PdfSlipGenerator();

  Future<Uint8List> generate({
    required GhostPortfolioSummary portfolio,
    UserBaseline? baseline,
    DateTime? generatedAt,
  }) async {
    final pdf = pw.Document();
    final now = generatedAt ?? DateTime.now();
    final timestampStr = DateFormat('yyyy-MM-dd HH:mm').format(now);

    final fontHeadline = pw.Font.courierBold();
    final fontBody = pw.Font.courier();
    final fontBold = pw.Font.courierBold();

    final currencyFormat = NumberFormat('#,##,###.##', 'en_IN');
    String formatMoney(double val) => 'INR ${currencyFormat.format(val)}';

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(36),
        theme: pw.ThemeData.withFont(base: fontBody, bold: fontBold),
        build: (pw.Context ctx) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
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
                        portfolio.monthLabel,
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
                              '+${portfolio.freedomDaysEarned.toStringAsFixed(1)} DAYS',
                          fontBold: fontBold,
                          fontBody: fontBody,
                        ),
                        _buildSummaryItem(
                          title: 'AVOIDED MONTHLY EMI',
                          value:
                              '${formatMoney(portfolio.avoidedMonthlyEmi)}/MO',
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
                      item.title,
                      item.category.label,
                      item.verdict.stampLabel,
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

              pw.Spacer(),

              // 4. Footer & Zero-Server Verification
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
                    'tidnb.app',
                    style: pw.TextStyle(
                      font: fontBold,
                      fontSize: 8,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          );
        },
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
