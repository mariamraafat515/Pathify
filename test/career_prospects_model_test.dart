import 'package:flutter_test/flutter_test.dart';
import 'package:pathify/data/models/career_prospects.dart';
import 'package:pathify/data/models/program_financial_estimate.dart';

void main() {
  group('CareerProspects', () {
    test('parses available document with salary and trends', () {
      final raw = {
        'schemaVersion': 1,
        'dataStatus': 'available',
        'sectionTitleEn': 'Future Career Prospects',
        'sectionTitleAr': 'آفاق مهنية مستقبلية',
        'jobTitles': [
          {'titleEn': 'Software Engineer', 'titleAr': 'مهندس برمجيات', 'sortOrder': 1},
          {'titleEn': 'DevOps Engineer', 'titleAr': 'مهندس DevOps', 'sortOrder': 2},
        ],
        'salaryEgp': {
          'entryLevelMin': 10000,
          'entryLevelMax': 18000,
          'midCareerMin': 22000,
          'midCareerMax': 45000,
          'period': 'monthly',
          'marketScopeEn': 'Egypt — private sector, 2024–2025',
          'marketScopeAr': 'مصر — القطاع الخاص',
        },
        'employmentRatePercent': 92,
        'employmentRateNoteEn': 'CIT placement estimate',
        'futureTrends': {
          'fieldKey': 'software_engineering',
          'demandLevel': 'high',
          'growthPercentAnnual': 12.0,
          'outlookEn': 'Strong demand for cloud and AI skills.',
          'outlookAr': 'طلب قوي.',
        },
        'sources': [
          {
            'name': 'WageIndicator Egypt',
            'url': 'https://wageindicator.org/salary/salary-check/egypt',
            'retrievedDate': '2026-05-12',
          }
        ],
      };

      final cp = CareerProspects.fromMap(raw);

      expect(cp.isAvailable, isTrue);
      expect(cp.jobTitles.length, 2);
      expect(cp.jobTitles.first.titleEn, 'Software Engineer');
      expect(cp.jobTitles.first.titleAr, 'مهندس برمجيات');
      expect(cp.salaryEgp, isNotNull);
      expect(cp.salaryEgp!.entryLevelMin, 10000);
      expect(cp.salaryEgp!.entryLevelMax, 18000);
      expect(cp.salaryEgp!.midCareerMin, 22000);
      expect(cp.salaryEgp!.midCareerMax, 45000);
      expect(cp.salaryEgp!.period, 'monthly');
      expect(cp.employmentRatePercent, 92);
      expect(cp.futureTrends, isNotNull);
      expect(cp.futureTrends!.fieldKey, 'software_engineering');
      expect(cp.futureTrends!.demandLevel, 'high');
      expect(cp.futureTrends!.growthPercentAnnual, 12.0);
      expect(cp.sources.length, 1);
      expect(cp.sources.first.name, 'WageIndicator Egypt');
      expect(cp.sources.first.retrievedDate, '2026-05-12');
    });

    test('unavailable state has no salary data and isAvailable == false', () {
      final raw = {
        'schemaVersion': 1,
        'dataStatus': 'unavailable',
        'sectionTitleEn': 'Future Career Prospects',
        'sectionTitleAr': 'آفاق مهنية مستقبلية',
        'sources': <Map>[],
      };

      final cp = CareerProspects.fromMap(raw);

      expect(cp.isAvailable, isFalse);
      expect(cp.salaryEgp, isNull);
      expect(cp.employmentRatePercent, isNull);
      expect(cp.futureTrends, isNull);
      expect(cp.jobTitles, isEmpty);
    });

    test('static unavailable sentinel matches pattern', () {
      expect(CareerProspects.unavailable.isAvailable, isFalse);
      expect(CareerProspects.unavailable.dataStatus, 'unavailable');
    });

    test('toMap round-trips for available state', () {
      final cp = CareerProspects(
        dataStatus: 'available',
        jobTitles: [
          const JobTitle(titleEn: 'Data Scientist', titleAr: 'عالم بيانات', sortOrder: 1),
        ],
        salaryEgp: const SalaryBandEgp(
          entryLevelMin: 13000,
          entryLevelMax: 24000,
          midCareerMin: 30000,
          midCareerMax: 65000,
          marketScopeEn: 'Egypt',
          marketScopeAr: 'مصر',
        ),
        sources: [
          const DataSource(
            name: 'WageIndicator Egypt',
            url: 'https://wageindicator.org/salary/salary-check/egypt',
            retrievedDate: '2026-05-12',
          ),
        ],
      );

      final m = cp.toMap();
      // Re-parse — Timestamps not checked here (serverTimestamp not available in tests)
      expect(m['dataStatus'], 'available');
      expect((m['jobTitles'] as List).first['titleEn'], 'Data Scientist');
      expect((m['salaryEgp'] as Map)['entryLevelMin'], 13000);
    });
  });

  group('ProgramFinancialEstimate', () {
    test('parses available document', () {
      final raw = {
        'schemaVersion': 1,
        'dataStatus': 'available',
        'tuitionEgpPerYear': 65000,
        'tuitionBandNoteEn': 'Category B estimate',
        'livingAlexandria': 48000,
        'livingCairo': 55000,
        'transportEgpPerYear': 12000,
        'durationYears': 4,
        'sources': <Map>[],
      };

      final fe = ProgramFinancialEstimate.fromMap(raw);

      expect(fe.isAvailable, isTrue);
      expect(fe.tuitionEgpPerYear, 65000);
      expect(fe.durationYears, 4);
    });

    test('totalPerYear Alexandria = tuition + living + transport', () {
      final raw = {
        'schemaVersion': 1,
        'dataStatus': 'available',
        'tuitionEgpPerYear': 65000,
        'livingAlexandria': 48000,
        'livingCairo': 55000,
        'transportEgpPerYear': 12000,
        'durationYears': 4,
        'sources': <Map>[],
      };

      final fe = ProgramFinancialEstimate.fromMap(raw);

      expect(fe.totalPerYear(cairo: false), 65000 + 48000 + 12000); // 125000
      expect(fe.totalPerYear(cairo: true), 65000 + 55000 + 12000);  // 132000
    });

    test('totalProgramCost = totalPerYear × durationYears', () {
      final raw = {
        'schemaVersion': 1,
        'dataStatus': 'available',
        'tuitionEgpPerYear': 65000,
        'livingAlexandria': 48000,
        'livingCairo': 55000,
        'transportEgpPerYear': 12000,
        'durationYears': 4,
        'sources': <Map>[],
      };

      final fe = ProgramFinancialEstimate.fromMap(raw);

      expect(fe.totalProgramCost(cairo: false), 125000 * 4); // 500000
      expect(fe.totalProgramCost(cairo: true), 132000 * 4);  // 528000
    });

    test('unavailable state has isAvailable == false and null total', () {
      expect(ProgramFinancialEstimate.unavailable.isAvailable, isFalse);
      expect(ProgramFinancialEstimate.unavailable.tuitionEgpPerYear, isNull);
      expect(ProgramFinancialEstimate.unavailable.totalProgramCost(), isNull);
    });
  });
}
