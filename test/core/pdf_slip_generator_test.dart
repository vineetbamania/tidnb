import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:tidnb/core/services/pdf_slip_generator.dart';
import 'package:tidnb/domain/models/ghost_portfolio.dart';
import 'package:tidnb/domain/models/urge_item.dart';
import 'package:tidnb/domain/models/user_baseline.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('PdfSlipGenerator', () {
    const generator = PdfSlipGenerator();

    final testBaseline = UserBaseline(
      monthlyTakeHome: 120000,
      fixedCommitments: 50000,
      freeHoursPerWeek: 10,
      updatedAt: DateTime(2026, 11, 1),
    );

    final testItems = [
      UrgeItem(
        id: 'urge_1',
        title: 'Sony WH-1000XM5 Headphones',
        price: 29990,
        usageFrequency: UsageFrequency.daily,
        paymentMode: PaymentMode.emi,
        category: UrgeCategory.gadgetsElectronics,
        verdict: VerdictStamp.emiTrap,
        status: UrgeStatus.killed,
        createdAt: DateTime(2026, 11, 10, 14, 30),
        unlockAt: DateTime(2026, 12, 25, 14, 30),
        cravingsResistedCount: 3,
      ),
      UrgeItem(
        id: 'urge_2',
        title: 'Espresso Machine Pro',
        price: 45000,
        usageFrequency: UsageFrequency.weekends,
        paymentMode: PaymentMode.cashUpi,
        category: UrgeCategory.hobbyRecreational,
        verdict: VerdictStamp.dustCollector,
        status: UrgeStatus.survivedWithoutAction,
        createdAt: DateTime(2026, 11, 15, 22, 15),
        unlockAt: DateTime(2026, 12, 15, 22, 15),
        cravingsResistedCount: 1,
      ),
    ];

    test('generates valid PDF document with resisted items', () async {
      final portfolio = GhostPortfolioSummary(
        monthLabel: 'NOVEMBER 2026',
        totalUnspentPrincipal: 74990,
        avoidedMonthlyEmi: 4998,
        freedomDaysEarned: 11.2,
        projectedOneYearValue: 83988.8,
        projectedFiveYearValue: 132157.38,
        resistedItems: testItems,
      );

      final pdfBytes = await generator.generate(
        portfolio: portfolio,
        baseline: testBaseline,
        generatedAt: DateTime(2026, 11, 30, 16, 0),
      );

      expect(pdfBytes, isNotNull);
      expect(pdfBytes.isNotEmpty, isTrue);
      // Valid PDF files start with %PDF-
      final header = ascii.decode(pdfBytes.sublist(0, 5));
      expect(header, equals('%PDF-'));
      expect(pdfBytes.lengthInBytes, greaterThan(2000));
    });

    test(
      'generates valid PDF document with empty resisted items list',
      () async {
        const emptyPortfolio = GhostPortfolioSummary(
          monthLabel: 'DECEMBER 2026',
          totalUnspentPrincipal: 0,
          avoidedMonthlyEmi: 0,
          freedomDaysEarned: 0,
          projectedOneYearValue: 0,
          projectedFiveYearValue: 0,
          resistedItems: [],
        );

        final pdfBytes = await generator.generate(
          portfolio: emptyPortfolio,
          baseline: testBaseline,
        );

        expect(pdfBytes, isNotNull);
        expect(pdfBytes.isNotEmpty, isTrue);
        final header = ascii.decode(pdfBytes.sublist(0, 5));
        expect(header, equals('%PDF-'));
      },
    );

    test(
      'paginates cleanly past 35 items and sanitizes Unicode emojis & symbols',
      () async {
        expect(
          PdfSlipGenerator.sanitizePdfText('“Sony” ₹999 — Pro 🔥\nItem'),
          equals('"Sony" INR 999 - Pro Item'),
        );
        expect(
          PdfSlipGenerator.sanitizePdfText(
            'Café • Item ₹500',
            unicodeFont: false,
          ),
          equals('Caf Item INR 500'),
        );

        final manyItems = List<UrgeItem>.generate(
          38,
          (i) => UrgeItem(
            id: 'multi_$i',
            title: '🔥 Impulse “Item” #$i — ₹12000',
            price: 12000,
            usageFrequency: UsageFrequency.rarely,
            paymentMode: PaymentMode.cashUpi,
            category: UrgeCategory.gadgetsElectronics,
            verdict: VerdictStamp.dustCollector,
            status: UrgeStatus.killed,
            createdAt: DateTime(2026, 11, (i % 28) + 1, 10, 0),
            unlockAt: DateTime(2026, 12, (i % 28) + 1, 10, 0),
          ),
        );

        final largePortfolio = GhostPortfolioSummary(
          monthLabel: 'NOVEMBER 2026',
          totalUnspentPrincipal: 456000,
          avoidedMonthlyEmi: 0,
          freedomDaysEarned: double.nan,
          projectedOneYearValue: 510720,
          projectedFiveYearValue: double.infinity,
          resistedItems: manyItems,
        );

        final pdfBytes = await generator.generate(
          portfolio: largePortfolio,
          baseline: testBaseline,
          generatedAt: DateTime(2026, 11, 30, 18, 0),
        );

        expect(ascii.decode(pdfBytes.sublist(0, 5)), equals('%PDF-'));
        final rawPdfText = latin1.decode(pdfBytes);
        final pageCount = RegExp(r'/Type\s*/Page(?!s)\b')
            .allMatches(rawPdfText)
            .length;
        expect(pageCount, greaterThanOrEqualTo(2));
      },
    );
  });
}
