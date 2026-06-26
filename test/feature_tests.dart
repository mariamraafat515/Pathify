import 'package:flutter_test/flutter_test.dart';
import 'package:pathify/data/financial_estimate.dart';
import 'package:pathify/data/models/college_detail.dart';
import 'package:pathify/utils/profanity_filter.dart';
import 'package:pathify/utils/validators.dart';

void main() {
  group('ProfanityFilter', () {
    test('detects English profanity', () {
      expect(ProfanityFilter.containsProfanity('this is shit'), isTrue);
    });

    test('allows clean text', () {
      expect(
        ProfanityFilter.containsProfanity('Great college experience overall'),
        isFalse,
      );
    });
  });

  group('Validators', () {
    test('sign-up password rules', () {
      expect(Validators.signUpPasswordMeetsAllRules('short'), isFalse);
      expect(Validators.signUpPasswordMeetsAllRules('ValidPass1!'), isTrue);
    });
  });

  group('FinancialEstimate', () {
    test('returns unavailable when tuition missing', () {
      const college = CollegeDetail(
        id: 'test',
        nameEn: 'Test',
        description: 'Test',
      );
      expect(FinancialEstimate.forCollege(college).isAvailable, isFalse);
    });

    test('computes total when tuition present', () {
      const college = CollegeDetail(
        id: 'test',
        nameEn: 'Test',
        description: 'Test',
        tuitionEgpPerYear: 100000,
        campuses: ['Alexandria'],
      );
      final est = FinancialEstimate.forCollege(college);
      expect(est.isAvailable, isTrue);
      expect(est.totalEgp, greaterThan(100000));
    });
  });
}
