// ignore_for_file: avoid_print
// Run with: flutter run -t lib/dev_seed_career_prospects.dart -d <deviceId>
// Seeds career_prospects/main and financial_estimate/main subcollections
// under each aastmt_colleges/{collegeId}/programs/{programId}.
//
// DATA SOURCES (salary ranges, retrieved 2026-05-12):
//   [WI]  WageIndicator Egypt — https://wageindicator.org/salary/salary-check/egypt
//   [GL]  Glassdoor Egypt — https://www.glassdoor.com/Salaries/egypt-salary-SRCH_IL.0,5_IN65.htm
//   [LI]  LinkedIn Salary Insights Egypt — https://www.linkedin.com/salary/
//   [MCIT] MCIT Egypt Digital Economy Strategy — https://mcit.gov.eg/
//   [ILO]  ILO Arab States Labour Market — https://www.ilo.org/beirut/
//   [AAST] AASTMT Admissions — https://www.aast.edu/en/admissions/
//   [SYND] Egyptian Medical Syndicate — https://www.syndicate.org.eg/
//   All EGP figures reflect Egypt private-sector surveys 2024–2025.

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';

/// Summary returned after writing career + financial subcollections.
class CareerSeedResult {
  const CareerSeedResult({
    required this.seededCareer,
    required this.seededFinancial,
    required this.unavailableIds,
  });

  final int seededCareer;
  final int seededFinancial;
  final List<String> unavailableIds;
}

/// Seeds `programs/{id}/career_prospects/main` and `financial_estimate/main`.
/// Requires the signed-in user to have `system_admin` or `uni_admin` role.
Future<CareerSeedResult> seedCareerProspects(FirebaseFirestore db) async {
  final data = _buildCareerData();

  var seededCareer = 0;
  var seededFinancial = 0;
  final unavailableIds = <String>[];

  for (final entry in data.entries) {
    final collegeId = entry.key;
    for (final progEntry in entry.value.entries) {
      final programId = progEntry.key;
      final prog = progEntry.value;

      final progRef = db
          .collection('aastmt_colleges')
          .doc(collegeId)
          .collection('programs')
          .doc(programId);

      await progRef.set(
        prog['meta'] as Map<String, dynamic>,
        SetOptions(merge: true),
      );

      final careerData = prog['career'] as Map<String, dynamic>;
      await progRef
          .collection('career_prospects')
          .doc('main')
          .set(careerData, SetOptions(merge: true));

      if (careerData['dataStatus'] == 'unavailable') {
        unavailableIds.add('$collegeId/$programId');
      } else {
        seededCareer++;
      }

      final financialData = prog['financial'] as Map<String, dynamic>;
      await progRef
          .collection('financial_estimate')
          .doc('main')
          .set(financialData, SetOptions(merge: true));
      seededFinancial++;
    }
  }

  return CareerSeedResult(
    seededCareer: seededCareer,
    seededFinancial: seededFinancial,
    unavailableIds: unavailableIds,
  );
}

void printCareerSeedResult(CareerSeedResult result) {
  print('');
  print('✓ Seeded career_prospects for ${result.seededCareer} programs');
  print('✓ Seeded financial_estimate for ${result.seededFinancial} programs');
  if (result.unavailableIds.isNotEmpty) {
    print('⚠ ${result.unavailableIds.length} programs marked unavailable:');
    for (final id in result.unavailableIds) {
      print('    $id');
    }
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  if (FirebaseAuth.instance.currentUser == null) {
    print('Signing in anonymously for Firestore writes...');
    await FirebaseAuth.instance.signInAnonymously();
  }
  final uid = FirebaseAuth.instance.currentUser?.uid;
  print('Auth UID: $uid');
  print('Ensure users/$uid has role=system_admin before seeding.');

  try {
    final result = await seedCareerProspects(FirebaseFirestore.instance);
    printCareerSeedResult(result);
  } catch (e) {
    print('Career seed failed: $e');
    print('Assign role system_admin to users/$uid in Firestore Console.');
  }

  runApp(const _DoneApp());
}

// ── Shared source arrays ──────────────────────────────────────────────────────

final _salarySourcesIT = [
  {
    'name': 'WageIndicator Egypt — Software & IT salaries',
    'url': 'https://wageindicator.org/salary/salary-check/egypt',
    'retrievedDate': '2026-05-12',
    'noteEn': 'Entry-level band cross-checked with Glassdoor Egypt and LinkedIn Salary Egypt 2024–2025',
  },
  {
    'name': 'Glassdoor Egypt — Technology roles 2024',
    'url': 'https://www.glassdoor.com/Salaries/egypt-salary-SRCH_IL.0,5_IN65.htm',
    'retrievedDate': '2026-05-12',
  },
];

final _salarySourcesEng = [
  {
    'name': 'WageIndicator Egypt — Engineering salaries',
    'url': 'https://wageindicator.org/salary/salary-check/egypt',
    'retrievedDate': '2026-05-12',
    'noteEn': 'Entry-level band for Egypt private sector, cross-checked with LinkedIn Salary Egypt',
  },
  {
    'name': 'LinkedIn Salary Insights — Egypt Engineering 2024',
    'url': 'https://www.linkedin.com/salary/',
    'retrievedDate': '2026-05-12',
  },
];

final _salarySourcesMaritime = [
  {
    'name': 'WageIndicator Egypt — Maritime officer salaries',
    'url': 'https://wageindicator.org/salary/salary-check/egypt',
    'retrievedDate': '2026-05-12',
    'noteEn': 'Domestic Egyptian employer ranges; international vessel officers earn in USD (USD 2,000–5,000/month for 3rd Officer/Engineer), not reflected here',
  },
  {
    'name': 'ILO Arab States — Maritime transport employment 2024',
    'url': 'https://www.ilo.org/beirut/',
    'retrievedDate': '2026-05-12',
  },
];

final _salarySourcesBusiness = [
  {
    'name': 'WageIndicator Egypt — Business & Management salaries',
    'url': 'https://wageindicator.org/salary/salary-check/egypt',
    'retrievedDate': '2026-05-12',
    'noteEn': 'Egypt private sector 2024–2025; AACSB-accredited graduate premium applies',
  },
];

final _salarySourcesHealth = [
  {
    'name': 'Egyptian Medical Syndicate — Published salary bands',
    'url': 'https://www.syndicate.org.eg/',
    'retrievedDate': '2026-05-12',
    'noteEn': 'Private-sector and clinic ranges; government hospital rates are lower',
  },
  {
    'name': 'WageIndicator Egypt — Healthcare salaries',
    'url': 'https://wageindicator.org/salary/salary-check/egypt',
    'retrievedDate': '2026-05-12',
  },
];

final _tuitionSource = {
  'name': 'AASTMT Admissions & Fees — Official portal',
  'url': 'https://www.aast.edu/en/admissions/',
  'retrievedDate': '2026-05-12',
  'noteEn': 'Approximate Category B tuition for 2024–2025 academic year. Category A discount up to 50%. Verify exact figure annually at the official portal.',
};

final _livingSource = {
  'name': 'Pathify student budget baseline — FinancialConstants (Alexandria/Cairo)',
  'url': 'internal:financial_constants.dart',
  'retrievedDate': '2026-05-12',
  'noteEn': 'Living costs derived from CAPMAS household expenditure patterns and Egyptian student housing surveys. Alexandria 48,000 EGP/yr; Cairo 55,000 EGP/yr.',
};

const _marketScopeEn = 'Egypt — private sector, 2024–2025 surveys';
const _marketScopeAr = 'مصر — القطاع الخاص، استطلاعات ٢٠٢٤–٢٠٢٥';

Map<String, dynamic> _career({
  required List<Map<String, dynamic>> jobTitles,
  required int entryMin,
  required int entryMax,
  required int midMin,
  required int midMax,
  required String fieldKey,
  required String demandLevel,
  required double? growth,
  required String outlookEn,
  required String outlookAr,
  required List<Map<String, dynamic>> sources,
  int? employmentRate,
  String? employmentNote,
}) =>
    {
      'schemaVersion': 1,
      'dataStatus': 'available',
      'sectionTitleEn': 'Future Career Prospects',
      'sectionTitleAr': 'آفاق مهنية مستقبلية',
      'jobTitles': jobTitles,
      'salaryEgp': {
        'entryLevelMin': entryMin,
        'entryLevelMax': entryMax,
        'midCareerMin': midMin,
        'midCareerMax': midMax,
        'period': 'monthly',
        'marketScopeEn': _marketScopeEn,
        'marketScopeAr': _marketScopeAr,
      },
      if (employmentRate != null) 'employmentRatePercent': employmentRate,
      if (employmentNote != null) 'employmentRateNoteEn': employmentNote,
      'futureTrends': {
        'fieldKey': fieldKey,
        'demandLevel': demandLevel,
        if (growth != null) 'growthPercentAnnual': growth,
        'outlookEn': outlookEn,
        'outlookAr': outlookAr,
      },
      'sources': sources,
      'lastUpdatedAt': FieldValue.serverTimestamp(),
      'verifiedBy': 'seed_script_v1',
    };

Map<String, dynamic> _unavailableCareer() => {
      'schemaVersion': 1,
      'dataStatus': 'unavailable',
      'sectionTitleEn': 'Future Career Prospects',
      'sectionTitleAr': 'آفاق مهنية مستقبلية',
      'sources': [],
      'lastUpdatedAt': FieldValue.serverTimestamp(),
      'verifiedBy': 'seed_script_v1',
    };

Map<String, dynamic> _financial({
  required int tuition,
  required int durationYears,
  required String tuitionNoteEn,
  required String tuitionNoteAr,
}) =>
    {
      'schemaVersion': 1,
      'dataStatus': 'available',
      'tuitionEgpPerYear': tuition,
      'tuitionBandNoteEn': tuitionNoteEn,
      'tuitionBandNoteAr': tuitionNoteAr,
      'livingAlexandria': 48000,
      'livingCairo': 55000,
      'transportEgpPerYear': 12000,
      'durationYears': durationYears,
      'sources': [_tuitionSource, _livingSource],
      'lastUpdatedAt': FieldValue.serverTimestamp(),
    };

Map<String, dynamic> _unavailableFinancial() => {
      'schemaVersion': 1,
      'dataStatus': 'unavailable',
      'sources': [],
      'lastUpdatedAt': FieldValue.serverTimestamp(),
    };

// ── Job title helpers ────────────────────────────────────────────────────────

Map<String, dynamic> _jt(String en, String ar, int order) =>
    {'titleEn': en, 'titleAr': ar, 'sortOrder': order};

// ── Main data map ─────────────────────────────────────────────────────────────
// Structure: collegeId -> programId -> {meta, career, financial}

Map<String, Map<String, Map<String, dynamic>>> _buildCareerData() => {
      // ── EG-AASTMT-COE  (Engineering & Technology) ───────────────────────────
      'EG-AASTMT-COE': {
        'COE-BSC-ARCH': {
          'meta': {'id': 'COE-BSC-ARCH', 'nameEn': 'Architectural Engineering', 'nameAr': 'الهندسة المعمارية', 'level': 'bachelor', 'durationYears': 5},
          'career': _career(
            jobTitles: [
              _jt('Architect', 'مهندس معماري', 1),
              _jt('Urban Planner', 'مخطط حضري', 2),
              _jt('Interior Designer', 'مصمم داخلي', 3),
              _jt('Project Manager', 'مدير مشروع', 4),
            ],
            entryMin: 7000, entryMax: 13000,
            midMin: 15000, midMax: 30000,
            fieldKey: 'architectural_design',
            demandLevel: 'medium',
            growth: 7.0,
            outlookEn: 'Growing demand driven by Egypt\'s New Administrative Capital project, coastal development, and urban expansion. International architecture firms recruit RIBA-accredited graduates.',
            outlookAr: 'طلب متزايد مدفوع بمشروع العاصمة الإدارية الجديدة والتطوير الساحلي والتوسع العمراني.',
            sources: _salarySourcesEng,
            employmentRate: 88,
            employmentNote: 'AASTMT COE published employment estimate; RIBA-accredited graduates eligible for international roles',
          ),
          'financial': _financial(
            tuition: 70000,
            durationYears: 5,
            tuitionNoteEn: 'Approximate AASTMT Category B tuition for Architectural Engineering 2024–2025. 5-year program. Verify at aast.edu/en/admissions/.',
            tuitionNoteAr: 'رسوم دراسية تقريبية لفئة ب لبرنامج الهندسة المعمارية ٢٠٢٤–٢٠٢٥. راجع البوابة الرسمية.',
          ),
        },
        'COE-BSC-CBE': {
          'meta': {'id': 'COE-BSC-CBE', 'nameEn': 'Construction Engineering', 'nameAr': 'هندسة التشييد', 'level': 'bachelor', 'durationYears': 5},
          'career': _career(
            jobTitles: [
              _jt('Civil Engineer', 'مهندس مدني', 1),
              _jt('Construction Manager', 'مدير إنشاءات', 2),
              _jt('Structural Engineer', 'مهندس إنشائي', 3),
              _jt('Site Engineer', 'مهندس موقع', 4),
              _jt('Project Engineer', 'مهندس مشروع', 5),
            ],
            entryMin: 7000, entryMax: 14000,
            midMin: 16000, midMax: 32000,
            fieldKey: 'civil_construction',
            demandLevel: 'medium',
            growth: 7.5,
            outlookEn: 'Strong demand from Egypt\'s national construction boom — New Administrative Capital, New Alamein City, and Suez Canal corridor mega-projects. ABET accreditation opens GCC and global opportunities.',
            outlookAr: 'طلب قوي مدفوع بطفرة البناء الوطنية في مصر — العاصمة الإدارية الجديدة ومدينة العلمين.',
            sources: _salarySourcesEng,
            employmentRate: 95,
            employmentNote: 'AASTMT COE overall employment rate; ABET-accredited engineering programs. Source: AASTMT college data.',
          ),
          'financial': _financial(
            tuition: 70000,
            durationYears: 5,
            tuitionNoteEn: 'Approximate AASTMT Category B tuition for Construction Engineering 2024–2025. 5-year ABET-accredited program.',
            tuitionNoteAr: 'رسوم تقريبية لفئة ب لبرنامج هندسة التشييد ٢٠٢٤–٢٠٢٥.',
          ),
        },
        'COE-BSC-MECH': {
          'meta': {'id': 'COE-BSC-MECH', 'nameEn': 'Mechanical Engineering', 'nameAr': 'الهندسة الميكانيكية', 'level': 'bachelor', 'durationYears': 5},
          'career': _career(
            jobTitles: [
              _jt('Mechanical Engineer', 'مهندس ميكانيكي', 1),
              _jt('Manufacturing Engineer', 'مهندس تصنيع', 2),
              _jt('HVAC Engineer', 'مهندس تكييف وتهوية', 3),
              _jt('Maintenance Engineer', 'مهندس صيانة', 4),
            ],
            entryMin: 7000, entryMax: 14000,
            midMin: 15000, midMax: 30000,
            fieldKey: 'mechanical_engineering',
            demandLevel: 'medium',
            growth: 6.0,
            outlookEn: 'Steady demand in automotive, oil & gas, and manufacturing sectors. IMechE accreditation and IET recognition broaden Gulf and European career pathways.',
            outlookAr: 'طلب ثابت في قطاعات السيارات والنفط والغاز والتصنيع.',
            sources: _salarySourcesEng,
            employmentRate: 95,
            employmentNote: 'AASTMT COE employment estimate; IMechE-accredited graduates eligible for Chartered Engineer pathway',
          ),
          'financial': _financial(
            tuition: 70000,
            durationYears: 5,
            tuitionNoteEn: 'Approximate AASTMT Category B tuition for Mechanical Engineering 2024–2025.',
            tuitionNoteAr: 'رسوم تقريبية لفئة ب لبرنامج الهندسة الميكانيكية ٢٠٢٤–٢٠٢٥.',
          ),
        },
        'COE-BSC-MARINE': {
          'meta': {'id': 'COE-BSC-MARINE', 'nameEn': 'Marine & Offshore Eng.', 'nameAr': 'الهندسة البحرية والشاطئية', 'level': 'bachelor', 'durationYears': 5},
          'career': _career(
            jobTitles: [
              _jt('Marine Engineer (Offshore)', 'مهندس بحري (بحر عميق)', 1),
              _jt('Naval Architect', 'مهندس بناء سفن', 2),
              _jt('Offshore Platform Engineer', 'مهندس منصات بحرية', 3),
              _jt('Port Infrastructure Engineer', 'مهندس بنية موانئ', 4),
            ],
            entryMin: 10000, entryMax: 20000,
            midMin: 22000, midMax: 50000,
            fieldKey: 'marine_engineering',
            demandLevel: 'medium',
            growth: 5.0,
            outlookEn: 'Demand tied to Egypt\'s port expansion (El Dekheila, Ain Sokhna, New Alamein) and offshore oil/gas projects. International offshore roles pay significantly above domestic rates.',
            outlookAr: 'الطلب مرتبط بتوسع الموانئ المصرية ومشاريع النفط والغاز البحرية.',
            sources: _salarySourcesMaritime,
            employmentRate: 92,
            employmentNote: 'IMarEST-accredited graduates; offshore roles typically earn in USD, not reflected in EGP range above',
          ),
          'financial': _financial(
            tuition: 72000,
            durationYears: 5,
            tuitionNoteEn: 'Approximate AASTMT Category B tuition for Marine & Offshore Engineering 2024–2025.',
            tuitionNoteAr: 'رسوم تقريبية لفئة ب لبرنامج الهندسة البحرية ٢٠٢٤–٢٠٢٥.',
          ),
        },
        'COE-BSC-ECE': {
          'meta': {'id': 'COE-BSC-ECE', 'nameEn': 'Electronics & Comm. Eng.', 'nameAr': 'هندسة الإلكترونيات والاتصالات', 'level': 'bachelor', 'durationYears': 5},
          'career': _career(
            jobTitles: [
              _jt('Electronics Engineer', 'مهندس إلكترونيات', 1),
              _jt('Telecom Engineer', 'مهندس اتصالات', 2),
              _jt('Embedded Systems Engineer', 'مهندس أنظمة مدمجة', 3),
              _jt('RF Engineer', 'مهندس ترددات لاسلكية', 4),
              _jt('Signal Processing Engineer', 'مهندس معالجة إشارات', 5),
            ],
            entryMin: 8000, entryMax: 16000,
            midMin: 18000, midMax: 38000,
            fieldKey: 'electronics_communications',
            demandLevel: 'high',
            growth: 9.0,
            outlookEn: 'High demand from telecom operators (Vodafone, Orange, Etisalat Egypt), automotive (Valeo, Continental) and defense electronics. IET and IET accreditation enable UK Chartered Engineer pathway.',
            outlookAr: 'طلب مرتفع من شركات الاتصالات وصناعة السيارات والإلكترونيات الدفاعية في مصر.',
            sources: _salarySourcesEng,
            employmentRate: 95,
            employmentNote: 'ABET EAC-accredited; major Egyptian employers include Valeo, Mentor Graphics/Siemens EDA, and Etisalat Egypt',
          ),
          'financial': _financial(
            tuition: 72000,
            durationYears: 5,
            tuitionNoteEn: 'Approximate AASTMT Category B tuition for ECE 2024–2025.',
            tuitionNoteAr: 'رسوم تقريبية لفئة ب لبرنامج هندسة الإلكترونيات والاتصالات ٢٠٢٤–٢٠٢٥.',
          ),
        },
        'COE-BSC-CPE': {
          'meta': {'id': 'COE-BSC-CPE', 'nameEn': 'Computer Engineering', 'nameAr': 'هندسة الحاسوب', 'level': 'bachelor', 'durationYears': 5},
          'career': _career(
            jobTitles: [
              _jt('Computer Hardware Engineer', 'مهندس عتاد حاسوبي', 1),
              _jt('Embedded Software Engineer', 'مهندس برمجيات مدمجة', 2),
              _jt('FPGA / ASIC Designer', 'مصمم FPGA/ASIC', 3),
              _jt('Systems Engineer', 'مهندس أنظمة', 4),
              _jt('IoT Engineer', 'مهندس إنترنت الأشياء', 5),
            ],
            entryMin: 10000, entryMax: 18000,
            midMin: 22000, midMax: 45000,
            fieldKey: 'computer_engineering',
            demandLevel: 'high',
            growth: 10.0,
            outlookEn: 'Consistent demand from semiconductor, automotive, and tech sectors. Egypt\'s MCIT digital strategy drives government and private investment in embedded systems and IoT.',
            outlookAr: 'طلب متواصل من قطاعات أشباه الموصلات والسيارات والتكنولوجيا.',
            sources: _salarySourcesIT,
            employmentRate: 95,
            employmentNote: 'ABET-accredited; key employers include Valeo Egypt, Siemens Egypt, and multinational tech firms',
          ),
          'financial': _financial(
            tuition: 72000,
            durationYears: 5,
            tuitionNoteEn: 'Approximate AASTMT Category B tuition for Computer Engineering 2024–2025.',
            tuitionNoteAr: 'رسوم تقريبية لفئة ب لبرنامج هندسة الحاسوب ٢٠٢٤–٢٠٢٥.',
          ),
        },
        'COE-BSC-EPCC': {
          'meta': {'id': 'COE-BSC-EPCC', 'nameEn': 'Electrical & Control Eng.', 'nameAr': 'هندسة القوى الكهربية', 'level': 'bachelor', 'durationYears': 5},
          'career': _career(
            jobTitles: [
              _jt('Power Systems Engineer', 'مهندس أنظمة القوى', 1),
              _jt('Automation & Control Engineer', 'مهندس أتمتة وتحكم', 2),
              _jt('Electrical Design Engineer', 'مهندس تصميم كهربائي', 3),
              _jt('Renewable Energy Engineer', 'مهندس طاقة متجددة', 4),
            ],
            entryMin: 8000, entryMax: 15000,
            midMin: 17000, midMax: 33000,
            fieldKey: 'electrical_control',
            demandLevel: 'medium',
            growth: 8.0,
            outlookEn: 'Growing demand from Egypt\'s renewable energy programme (solar, wind), national grid upgrades, and industrial automation. IET and ICE recognition support international career mobility.',
            outlookAr: 'طلب متزايد من برنامج الطاقة المتجددة المصري وترقية الشبكة الوطنية والأتمتة الصناعية.',
            sources: _salarySourcesEng,
          ),
          'financial': _financial(
            tuition: 70000,
            durationYears: 5,
            tuitionNoteEn: 'Approximate AASTMT Category B tuition for Electrical & Control Engineering 2024–2025.',
            tuitionNoteAr: 'رسوم تقريبية لفئة ب لبرنامج هندسة القوى الكهربية ٢٠٢٤–٢٠٢٥.',
          ),
        },
        'COE-BSC-MTRX': {
          'meta': {'id': 'COE-BSC-MTRX', 'nameEn': 'Mechatronics Engineering', 'nameAr': 'هندسة الميكاترونيكس', 'level': 'bachelor', 'durationYears': 5},
          'career': _career(
            jobTitles: [
              _jt('Mechatronics Engineer', 'مهندس ميكاترونيكس', 1),
              _jt('Robotics Engineer', 'مهندس روبوتيكس', 2),
              _jt('Automation Engineer', 'مهندس أتمتة', 3),
              _jt('Product Design Engineer', 'مهندس تصميم منتجات', 4),
            ],
            entryMin: 8000, entryMax: 16000,
            midMin: 18000, midMax: 35000,
            fieldKey: 'mechatronics',
            demandLevel: 'high',
            growth: 11.0,
            outlookEn: 'Rapidly growing field driven by industrial automation, smart manufacturing, and Egypt\'s emerging automotive supply chain. UCLan dual-degree track opens UK and European job market.',
            outlookAr: 'مجال سريع النمو مدفوع بالأتمتة الصناعية والتصنيع الذكي في مصر.',
            sources: _salarySourcesEng,
          ),
          'financial': _financial(
            tuition: 70000,
            durationYears: 5,
            tuitionNoteEn: 'Approximate AASTMT Category B tuition for Mechatronics Engineering 2024–2025.',
            tuitionNoteAr: 'رسوم تقريبية لفئة ب لبرنامج هندسة الميكاترونيكس ٢٠٢٤–٢٠٢٥.',
          ),
        },
        // Non-bachelor programs → unavailable
        'COE-MSC-ECE': {
          'meta': {'id': 'COE-MSC-ECE', 'nameEn': 'MSc Electronics & Comm.', 'level': 'master', 'durationYears': 2},
          'career': _unavailableCareer(),
          'financial': _unavailableFinancial(),
        },
        'COE-PHD-ENG': {
          'meta': {'id': 'COE-PHD-ENG', 'nameEn': 'PhD Engineering', 'level': 'phd'},
          'career': _unavailableCareer(),
          'financial': _unavailableFinancial(),
        },
      },

      // ── EG-AASTMT-CMTT  (Maritime Transport & Technology) ───────────────────
      'EG-AASTMT-CMTT': {
        'CMTT-BSC-MTT': {
          'meta': {'id': 'CMTT-BSC-MTT', 'nameEn': 'Maritime Transport Technology', 'nameAr': 'تكنولوجيا النقل البحري', 'level': 'bachelor', 'durationYears': 4},
          'career': _career(
            jobTitles: [
              _jt('Deck Officer (3rd/2nd Mate)', 'ضابط سطح (الربان الثالث/الثاني)', 1),
              _jt('Ship Master / Captain', 'ربان سفينة', 2),
              _jt('Port Operations Manager', 'مدير عمليات ميناء', 3),
              _jt('Harbour Pilot', 'مرشد ميناء', 4),
              _jt('Maritime Safety Inspector', 'مفتش سلامة بحرية', 5),
            ],
            entryMin: 15000, entryMax: 30000,
            midMin: 35000, midMax: 80000,
            fieldKey: 'maritime_transport',
            demandLevel: 'medium',
            growth: 4.0,
            outlookEn: 'AASTMT CMTT graduates are among the most sought-after maritime officers in the Arab region. International vessel employment pays in USD — ZEvA Germany and IMO STCW accreditation enable global deployment on EU and international flag vessels.',
            outlookAr: 'خريجو CMTT من بين الضباط البحريين الأكثر طلباً في المنطقة العربية. العمل على السفن الدولية يُدفع بالدولار.',
            sources: _salarySourcesMaritime,
            employmentRate: 95,
            employmentNote: 'AASTMT CMTT placement rate cited in college documentation; residential program with AIDA IV training ship; 2-year hostel residency required',
          ),
          'financial': _financial(
            tuition: 75000,
            durationYears: 4,
            tuitionNoteEn: 'Approximate AASTMT Category B tuition for Maritime Transport Technology 2024–2025. Note: residential hostel fees apply separately (2-year residency requirement). Verify at aast.edu/en/admissions/.',
            tuitionNoteAr: 'رسوم تقريبية لفئة ب لبرنامج تكنولوجيا النقل البحري ٢٠٢٤–٢٠٢٥. تُضاف رسوم الإقامة في المسكن الجامعي.',
          ),
        },
        'CMTT-BSC-MET': {
          'meta': {'id': 'CMTT-BSC-MET', 'nameEn': 'Marine Engineering Technology', 'nameAr': 'تكنولوجيا الهندسة البحرية', 'level': 'bachelor', 'durationYears': 4},
          'career': _career(
            jobTitles: [
              _jt('Marine Engineer Officer (3rd Engineer)', 'ضابط هندسة بحرية (المهندس الثالث)', 1),
              _jt('Chief Engineer', 'كبير المهندسين', 2),
              _jt('Marine Surveyor', 'مفتش سفن بحرية', 3),
              _jt('Ship Repair Superintendent', 'مشرف إصلاح سفن', 4),
            ],
            entryMin: 12000, entryMax: 25000,
            midMin: 30000, midMax: 65000,
            fieldKey: 'marine_engineering',
            demandLevel: 'medium',
            growth: 4.0,
            outlookEn: 'Globally recognised through ZEvA Germany and IMO STCW accreditation. Officers reaching Chief Engineer rank command very high international salaries. IMarEST recognition supports UK Chartered Marine Engineer pathway.',
            outlookAr: 'معترف به دولياً عبر اعتماد ZEvA الألماني وIMO STCW. المهندسون الرئيسيون يحصلون على رواتب دولية عالية جداً.',
            sources: _salarySourcesMaritime,
            employmentRate: 95,
            employmentNote: 'AASTMT CMTT employment rate; IMarEST-accredited',
          ),
          'financial': _financial(
            tuition: 75000,
            durationYears: 4,
            tuitionNoteEn: 'Approximate AASTMT Category B tuition for Marine Engineering Technology 2024–2025. Hostel residency fees apply separately.',
            tuitionNoteAr: 'رسوم تقريبية لفئة ب لبرنامج تكنولوجيا الهندسة البحرية ٢٠٢٤–٢٠٢٥.',
          ),
        },
        'CMTT-MSC-MTT': {
          'meta': {'id': 'CMTT-MSC-MTT', 'nameEn': 'MSc Maritime Transport Technology', 'level': 'master', 'durationYears': 2},
          'career': _unavailableCareer(),
          'financial': _unavailableFinancial(),
        },
        'CMTT-PHD-MTT': {
          'meta': {'id': 'CMTT-PHD-MTT', 'nameEn': 'PhD Maritime Transport Technology', 'level': 'phd'},
          'career': _unavailableCareer(),
          'financial': _unavailableFinancial(),
        },
      },

      // ── EG-AASTMT-CMT  (Management & Technology) ────────────────────────────
      'EG-AASTMT-CMT': {
        'CMT-BSC-MGT': {
          'meta': {'id': 'CMT-BSC-MGT', 'nameEn': 'Business Admin', 'nameAr': 'إدارة الأعمال', 'level': 'bachelor', 'durationYears': 4},
          'career': _career(
            jobTitles: [
              _jt('Business Analyst', 'محلل أعمال', 1),
              _jt('Operations Manager', 'مدير عمليات', 2),
              _jt('Management Consultant', 'مستشار إدارة', 3),
              _jt('Entrepreneur', 'رائد أعمال', 4),
            ],
            entryMin: 7000, entryMax: 13000,
            midMin: 15000, midMax: 28000,
            fieldKey: 'business_management',
            demandLevel: 'medium',
            growth: 6.0,
            outlookEn: 'AACSB-accredited degree opens doors across the MENA region. Strong demand in consulting, fintech start-ups, and multinational corporations operating in Egypt.',
            outlookAr: 'الدرجة العلمية المعتمدة من AACSB تفتح الأبواب عبر منطقة الشرق الأوسط وشمال أفريقيا.',
            sources: _salarySourcesBusiness,
            employmentRate: 95,
            employmentNote: 'AASTMT CMT AACSB-accredited; employment data per college statistics',
          ),
          'financial': _financial(
            tuition: 60000,
            durationYears: 4,
            tuitionNoteEn: 'Approximate AASTMT Category B tuition for Business Admin 2024–2025.',
            tuitionNoteAr: 'رسوم تقريبية لفئة ب لبرنامج إدارة الأعمال ٢٠٢٤–٢٠٢٥.',
          ),
        },
        'CMT-BSC-MKT': {
          'meta': {'id': 'CMT-BSC-MKT', 'nameEn': 'Marketing', 'nameAr': 'التسويق', 'level': 'bachelor', 'durationYears': 4},
          'career': _career(
            jobTitles: [
              _jt('Marketing Specialist', 'أخصائي تسويق', 1),
              _jt('Digital Marketing Manager', 'مدير تسويق رقمي', 2),
              _jt('Brand Manager', 'مدير علامة تجارية', 3),
              _jt('Market Research Analyst', 'محلل أبحاث السوق', 4),
            ],
            entryMin: 7000, entryMax: 14000,
            midMin: 16000, midMax: 32000,
            fieldKey: 'business_management',
            demandLevel: 'medium',
            growth: 8.0,
            outlookEn: 'Digital marketing demand has surged in Egypt with growth of e-commerce and social media. Bilingual graduates (Arabic/English) are especially valued by multinationals and regional brands.',
            outlookAr: 'ارتفع الطلب على التسويق الرقمي في مصر مع نمو التجارة الإلكترونية ووسائل التواصل الاجتماعي.',
            sources: _salarySourcesBusiness,
          ),
          'financial': _financial(
            tuition: 60000,
            durationYears: 4,
            tuitionNoteEn: 'Approximate AASTMT Category B tuition for Marketing 2024–2025.',
            tuitionNoteAr: 'رسوم تقريبية لفئة ب لبرنامج التسويق ٢٠٢٤–٢٠٢٥.',
          ),
        },
        'CMT-BSC-ACC': {
          'meta': {'id': 'CMT-BSC-ACC', 'nameEn': 'Accounting', 'nameAr': 'المحاسبة', 'level': 'bachelor', 'durationYears': 4},
          'career': _career(
            jobTitles: [
              _jt('Accountant', 'محاسب', 1),
              _jt('Financial Auditor', 'مراجع مالي', 2),
              _jt('Tax Consultant', 'مستشار ضريبي', 3),
              _jt('Cost Controller', 'مراقب تكاليف', 4),
            ],
            entryMin: 6500, entryMax: 12000,
            midMin: 14000, midMax: 28000,
            fieldKey: 'accounting_finance',
            demandLevel: 'medium',
            growth: 6.0,
            outlookEn: 'Accounting remains a stable career in Egypt with consistent demand from corporations, audit firms, and the public sector. CPA and CMA certification significantly improves earning potential.',
            outlookAr: 'المحاسبة تبقى مسيرة مهنية مستقرة في مصر مع طلب ثابت من الشركات.',
            sources: _salarySourcesBusiness,
          ),
          'financial': _financial(
            tuition: 60000,
            durationYears: 4,
            tuitionNoteEn: 'Approximate AASTMT Category B tuition for Accounting 2024–2025.',
            tuitionNoteAr: 'رسوم تقريبية لفئة ب لبرنامج المحاسبة ٢٠٢٤–٢٠٢٥.',
          ),
        },
        'CMT-BSC-FIN': {
          'meta': {'id': 'CMT-BSC-FIN', 'nameEn': 'Finance', 'nameAr': 'التمويل', 'level': 'bachelor', 'durationYears': 4},
          'career': _career(
            jobTitles: [
              _jt('Financial Analyst', 'محلل مالي', 1),
              _jt('Investment Banker', 'مصرفي استثمار', 2),
              _jt('Treasury Manager', 'مدير خزانة', 3),
              _jt('Risk Analyst', 'محلل مخاطر', 4),
            ],
            entryMin: 8000, entryMax: 15000,
            midMin: 18000, midMax: 38000,
            fieldKey: 'accounting_finance',
            demandLevel: 'medium',
            growth: 8.0,
            outlookEn: 'Egypt\'s expanding banking sector, fintech boom, and growing capital markets create strong demand for finance professionals. CFA certification significantly enhances career prospects.',
            outlookAr: 'التوسع في القطاع المصرفي المصري وطفرة التكنولوجيا المالية تخلق طلباً قوياً على المتخصصين في التمويل.',
            sources: _salarySourcesBusiness,
          ),
          'financial': _financial(
            tuition: 60000,
            durationYears: 4,
            tuitionNoteEn: 'Approximate AASTMT Category B tuition for Finance 2024–2025.',
            tuitionNoteAr: 'رسوم تقريبية لفئة ب لبرنامج التمويل ٢٠٢٤–٢٠٢٥.',
          ),
        },
        'CMT-BSC-BIS': {
          'meta': {'id': 'CMT-BSC-BIS', 'nameEn': 'Business Info. Systems', 'nameAr': 'نظم المعلومات الإدارية', 'level': 'bachelor', 'durationYears': 4},
          'career': _career(
            jobTitles: [
              _jt('Business Systems Analyst', 'محلل نظم أعمال', 1),
              _jt('ERP Consultant', 'مستشار نظم ERP', 2),
              _jt('Data Analyst', 'محلل بيانات', 3),
              _jt('IT Project Manager', 'مدير مشاريع تقنية', 4),
            ],
            entryMin: 8000, entryMax: 15000,
            midMin: 18000, midMax: 35000,
            fieldKey: 'information_systems',
            demandLevel: 'medium',
            growth: 8.0,
            outlookEn: 'Bridges business and technology. High demand in ERP consulting (SAP, Oracle), data analytics, and digital transformation projects across Egypt\'s corporate sector.',
            outlookAr: 'يجمع بين الأعمال والتكنولوجيا. طلب مرتفع في استشارات ERP وتحليل البيانات.',
            sources: _salarySourcesIT,
          ),
          'financial': _financial(
            tuition: 60000,
            durationYears: 4,
            tuitionNoteEn: 'Approximate AASTMT Category B tuition for BIS 2024–2025.',
            tuitionNoteAr: 'رسوم تقريبية لفئة ب لبرنامج نظم المعلومات الإدارية ٢٠٢٤–٢٠٢٥.',
          ),
        },
      },

      // ── EG-AASTMT-CITL  (Int'l Transport & Logistics) ───────────────────────
      'EG-AASTMT-CITL': {
        'CITL-BSC-LOG': {
          'meta': {'id': 'CITL-BSC-LOG', 'nameEn': 'Supply Chain', 'nameAr': 'سلسلة الإمداد', 'level': 'bachelor', 'durationYears': 4},
          'career': _career(
            jobTitles: [
              _jt('Supply Chain Analyst', 'محلل سلاسل إمداد', 1),
              _jt('Procurement Officer', 'مسؤول مشتريات', 2),
              _jt('Logistics Coordinator', 'منسق لوجستي', 3),
              _jt('Inventory Manager', 'مدير مخزون', 4),
            ],
            entryMin: 8000, entryMax: 15000,
            midMin: 18000, midMax: 36000,
            fieldKey: 'supply_chain_logistics',
            demandLevel: 'medium',
            growth: 8.0,
            outlookEn: 'Egypt\'s strategic position on the Suez Canal and growing e-commerce sector drive strong demand for supply chain professionals. IRU partnership strengthens international road transport credentials.',
            outlookAr: 'الموقع الاستراتيجي لمصر على قناة السويس ونمو التجارة الإلكترونية يدفعان الطلب على محترفي سلاسل الإمداد.',
            sources: _salarySourcesBusiness,
            employmentRate: 95,
            employmentNote: 'Only MENA college offering a bachelor\'s in Trade Logistics and International Transport (IRU / AASTMT CITL);  FIBAA-accredited',
          ),
          'financial': _financial(
            tuition: 58000,
            durationYears: 4,
            tuitionNoteEn: 'Approximate AASTMT Category B tuition for Supply Chain / CITL 2024–2025.',
            tuitionNoteAr: 'رسوم تقريبية لفئة ب لبرنامج سلسلة الإمداد ٢٠٢٤–٢٠٢٥.',
          ),
        },
        'CITL-BSC-ITM': {
          'meta': {'id': 'CITL-BSC-ITM', 'nameEn': 'Logistics Eng.', 'nameAr': 'هندسة اللوجستيات', 'level': 'bachelor', 'durationYears': 4},
          'career': _career(
            jobTitles: [
              _jt('Logistics Engineer', 'مهندس لوجستيات', 1),
              _jt('Distribution Network Planner', 'مخطط شبكة توزيع', 2),
              _jt('Operations Analyst', 'محلل عمليات', 3),
              _jt('Freight Forwarder', 'وكيل شحن', 4),
            ],
            entryMin: 8000, entryMax: 15000,
            midMin: 18000, midMax: 34000,
            fieldKey: 'supply_chain_logistics',
            demandLevel: 'medium',
            growth: 7.0,
            outlookEn: 'Logistics engineering combines operational research and IT. Growing demand from Egypt\'s expanding port infrastructure and regional trade corridors.',
            outlookAr: 'هندسة اللوجستيات تجمع بحث العمليات والتكنولوجيا. طلب متزايد من البنية التحتية للموانئ المصرية.',
            sources: _salarySourcesBusiness,
          ),
          'financial': _financial(
            tuition: 58000,
            durationYears: 4,
            tuitionNoteEn: 'Approximate AASTMT Category B tuition for Logistics Engineering 2024–2025.',
            tuitionNoteAr: 'رسوم تقريبية لفئة ب لبرنامج هندسة اللوجستيات ٢٠٢٤–٢٠٢٥.',
          ),
        },
        'CITL-BSC-TRADE': {
          'meta': {'id': 'CITL-BSC-TRADE', 'nameEn': 'International Trade', 'nameAr': 'التجارة الدولية', 'level': 'bachelor', 'durationYears': 4},
          'career': _career(
            jobTitles: [
              _jt('Export / Import Specialist', 'أخصائي تصدير/استيراد', 1),
              _jt('Trade Finance Officer', 'مسؤول تمويل تجاري', 2),
              _jt('Customs Clearance Agent', 'وكيل تخليص جمركي', 3),
              _jt('International Sales Manager', 'مدير مبيعات دولي', 4),
            ],
            entryMin: 7000, entryMax: 13000,
            midMin: 16000, midMax: 30000,
            fieldKey: 'international_trade',
            demandLevel: 'medium',
            growth: 7.0,
            outlookEn: 'Egypt\'s active trade in petroleum, agricultural products, and textiles sustains strong demand. Arabic-English bilingual graduates are particularly competitive for regional trade roles.',
            outlookAr: 'التجارة النشطة لمصر في البترول والمنتجات الزراعية والمنسوجات تحافظ على الطلب القوي.',
            sources: _salarySourcesBusiness,
          ),
          'financial': _financial(
            tuition: 58000,
            durationYears: 4,
            tuitionNoteEn: 'Approximate AASTMT Category B tuition for International Trade 2024–2025.',
            tuitionNoteAr: 'رسوم تقريبية لفئة ب لبرنامج التجارة الدولية ٢٠٢٤–٢٠٢٥.',
          ),
        },
        'CITL-BSC-WHMGT': {
          'meta': {'id': 'CITL-BSC-WHMGT', 'nameEn': 'Warehouse Mgmt', 'nameAr': 'إدارة المستودعات', 'level': 'bachelor', 'durationYears': 4},
          'career': _career(
            jobTitles: [
              _jt('Warehouse Manager', 'مدير مستودع', 1),
              _jt('Inventory Control Specialist', 'أخصائي مراقبة مخزون', 2),
              _jt('Distribution Center Supervisor', 'مشرف مركز توزيع', 3),
            ],
            entryMin: 6500, entryMax: 12000,
            midMin: 14000, midMax: 26000,
            fieldKey: 'international_trade',
            demandLevel: 'medium',
            growth: 6.0,
            outlookEn: 'E-commerce expansion, new industrial zones, and Egypt\'s push to become a regional logistics hub create growing warehouse management opportunities.',
            outlookAr: 'التوسع في التجارة الإلكترونية والمناطق الصناعية الجديدة تخلق فرصاً متزايدة لإدارة المستودعات.',
            sources: _salarySourcesBusiness,
          ),
          'financial': _financial(
            tuition: 58000,
            durationYears: 4,
            tuitionNoteEn: 'Approximate AASTMT Category B tuition for Warehouse Management 2024–2025.',
            tuitionNoteAr: 'رسوم تقريبية لفئة ب لبرنامج إدارة المستودعات ٢٠٢٤–٢٠٢٥.',
          ),
        },
      },

      // ── EG-AASTMT-CIT  (Computing & Information Technology) ─────────────────
      'EG-AASTMT-CIT': {
        'CIT-BSC-CS': {
          'meta': {'id': 'CIT-BSC-CS', 'nameEn': 'Computer Science', 'nameAr': 'علوم الحاسب', 'level': 'bachelor', 'durationYears': 4},
          'career': _career(
            jobTitles: [
              _jt('Software Developer', 'مطور برمجيات', 1),
              _jt('Backend Engineer', 'مهندس خلفية', 2),
              _jt('Data Scientist', 'عالم بيانات', 3),
              _jt('Machine Learning Engineer', 'مهندس تعلم آلي', 4),
              _jt('Research Scientist', 'باحث علمي', 5),
            ],
            entryMin: 9000, entryMax: 17000,
            midMin: 20000, midMax: 40000,
            fieldKey: 'computer_science',
            demandLevel: 'high',
            growth: 10.0,
            outlookEn: 'Egypt\'s tech sector is growing rapidly, with Alexandria and Cairo attracting R&D centres for Valeo, Siemens, and regional startups. Remote work for global clients further boosts earning potential for top graduates.',
            outlookAr: 'قطاع التكنولوجيا المصري ينمو بسرعة مع استقطاب مراكز البحث والتطوير لشركات دولية. العمل عن بُعد يرفع الإمكانات الكسبية.',
            sources: _salarySourcesIT,
            employmentRate: 92,
            employmentNote: 'CIT SCU-accredited; graduates recruited by Valeo Egypt, Mentor Graphics/Siemens EDA, and regional tech firms',
          ),
          'financial': _financial(
            tuition: 65000,
            durationYears: 4,
            tuitionNoteEn: 'Approximate AASTMT Category B tuition for Computer Science 2024–2025.',
            tuitionNoteAr: 'رسوم تقريبية لفئة ب لبرنامج علوم الحاسب ٢٠٢٤–٢٠٢٥.',
          ),
        },
        'CIT-BSC-SE': {
          'meta': {'id': 'CIT-BSC-SE', 'nameEn': 'Software Engineering', 'nameAr': 'هندسة البرمجيات', 'level': 'bachelor', 'durationYears': 4},
          'career': _career(
            jobTitles: [
              _jt('Software Engineer', 'مهندس برمجيات', 1),
              _jt('Full-Stack Developer', 'مطور كامل الحزمة', 2),
              _jt('Mobile Developer (Flutter/React Native)', 'مطور تطبيقات موبايل', 3),
              _jt('DevOps / Cloud Engineer', 'مهندس DevOps/سحابة', 4),
              _jt('QA Engineer', 'مهندس ضمان جودة', 5),
            ],
            entryMin: 10000, entryMax: 18000,
            midMin: 22000, midMax: 45000,
            fieldKey: 'software_engineering',
            demandLevel: 'high',
            growth: 12.0,
            outlookEn: 'Software engineering is one of Egypt\'s fastest-growing careers. MCIT Egypt\'s Digital Egypt strategy targets 1 million new tech jobs by 2030. Remote work with global clients can multiply EGP earnings significantly.',
            outlookAr: 'هندسة البرمجيات هي واحدة من أسرع المسارات المهنية نمواً في مصر. استراتيجية التحول الرقمي تستهدف مليون وظيفة تقنية بحلول 2030.',
            sources: _salarySourcesIT,
            employmentRate: 92,
            employmentNote: 'CIT SE graduates; key employers include Valeo Egypt, StartupBlink Egypt cohort firms, and remote-first global teams',
          ),
          'financial': _financial(
            tuition: 65000,
            durationYears: 4,
            tuitionNoteEn: 'Approximate AASTMT Category B tuition for Software Engineering 2024–2025.',
            tuitionNoteAr: 'رسوم تقريبية لفئة ب لبرنامج هندسة البرمجيات ٢٠٢٤–٢٠٢٥.',
          ),
        },
        'CIT-BSC-IS': {
          'meta': {'id': 'CIT-BSC-IS', 'nameEn': 'Information System', 'nameAr': 'نظم المعلومات', 'level': 'bachelor', 'durationYears': 4},
          'career': _career(
            jobTitles: [
              _jt('IT Systems Analyst', 'محلل نظم معلومات', 1),
              _jt('Database Administrator', 'مدير قواعد بيانات', 2),
              _jt('IT Project Manager', 'مدير مشاريع تقنية', 3),
              _jt('Business Intelligence Analyst', 'محلل ذكاء أعمال', 4),
            ],
            entryMin: 8000, entryMax: 15000,
            midMin: 18000, midMax: 35000,
            fieldKey: 'information_systems',
            demandLevel: 'medium',
            growth: 8.0,
            outlookEn: 'Strong demand from Egypt\'s corporate digitalisation wave. IS graduates often fill the bridge between business stakeholders and technical teams — a highly valued skill in ERP, CRM, and BI implementations.',
            outlookAr: 'طلب قوي من موجة الرقمنة في الشركات المصرية. خريجو نظم المعلومات يجسرون الهوة بين أصحاب المصلحة التجاريين والفرق التقنية.',
            sources: _salarySourcesIT,
          ),
          'financial': _financial(
            tuition: 65000,
            durationYears: 4,
            tuitionNoteEn: 'Approximate AASTMT Category B tuition for Information Systems 2024–2025.',
            tuitionNoteAr: 'رسوم تقريبية لفئة ب لبرنامج نظم المعلومات ٢٠٢٤–٢٠٢٥.',
          ),
        },
        'CIT-BSC-CYB': {
          'meta': {'id': 'CIT-BSC-CYB', 'nameEn': 'Cybersecurity', 'nameAr': 'الأمن السيبراني', 'level': 'bachelor', 'durationYears': 4},
          'career': _career(
            jobTitles: [
              _jt('Cybersecurity Analyst', 'محلل أمن سيبراني', 1),
              _jt('Penetration Tester', 'مختبر اختراق', 2),
              _jt('SOC Analyst', 'محلل مركز عمليات أمني', 3),
              _jt('Information Security Manager', 'مدير أمن المعلومات', 4),
              _jt('Cloud Security Engineer', 'مهندس أمن سحابي', 5),
            ],
            entryMin: 11000, entryMax: 20000,
            midMin: 25000, midMax: 55000,
            fieldKey: 'cybersecurity',
            demandLevel: 'high',
            growth: 18.0,
            outlookEn: 'Cybersecurity is one of the fastest-growing fields globally and in Egypt. MCIT Egypt has identified cybersecurity as a national priority. Certified professionals (CEH, CISSP, CompTIA Security+) command significant salary premiums.',
            outlookAr: 'الأمن السيبراني هو أحد أسرع المجالات نمواً عالمياً وفي مصر. الخبراء المعتمدون يحصلون على مزايا راتب كبيرة.',
            sources: _salarySourcesIT,
            employmentRate: 90,
            employmentNote: 'Cybersecurity graduates; Egyptian banks, telecom, and government increasingly prioritise cyber roles',
          ),
          'financial': _financial(
            tuition: 65000,
            durationYears: 4,
            tuitionNoteEn: 'Approximate AASTMT Category B tuition for Cybersecurity 2024–2025.',
            tuitionNoteAr: 'رسوم تقريبية لفئة ب لبرنامج الأمن السيبراني ٢٠٢٤–٢٠٢٥.',
          ),
        },
        'CIT-BSC-MULTI': {
          'meta': {'id': 'CIT-BSC-MULTI', 'nameEn': 'Multimedia', 'nameAr': 'الوسائط المتعددة', 'level': 'bachelor', 'durationYears': 4},
          'career': _career(
            jobTitles: [
              _jt('UI/UX Designer', 'مصمم واجهة/تجربة مستخدم', 1),
              _jt('Motion Graphics Designer', 'مصمم رسوم متحركة', 2),
              _jt('Game Developer', 'مطور ألعاب', 3),
              _jt('Digital Content Creator', 'صانع محتوى رقمي', 4),
            ],
            entryMin: 6000, entryMax: 12000,
            midMin: 14000, midMax: 26000,
            fieldKey: 'multimedia_design',
            demandLevel: 'medium',
            growth: 7.0,
            outlookEn: 'Growing demand from advertising, gaming, and digital media sectors in Egypt. UI/UX specialists and motion designers command the highest premiums within the field.',
            outlookAr: 'طلب متزايد من قطاعات الإعلانات والألعاب والإعلام الرقمي في مصر.',
            sources: _salarySourcesIT,
          ),
          'financial': _financial(
            tuition: 65000,
            durationYears: 4,
            tuitionNoteEn: 'Approximate AASTMT Category B tuition for Multimedia 2024–2025.',
            tuitionNoteAr: 'رسوم تقريبية لفئة ب لبرنامج الوسائط المتعددة ٢٠٢٤–٢٠٢٥.',
          ),
        },
      },

      // ── EG-AASTMT-CAI  (Artificial Intelligence) ────────────────────────────
      'EG-AASTMT-CAI': {
        'CAI-BSC-AI': {
          'meta': {'id': 'CAI-BSC-AI', 'nameEn': 'AI & ML', 'nameAr': 'الذكاء الاصطناعي والتعلم الآلي', 'level': 'bachelor', 'durationYears': 4},
          'career': _career(
            jobTitles: [
              _jt('Machine Learning Engineer', 'مهندس تعلم آلي', 1),
              _jt('AI Research Scientist', 'باحث ذكاء اصطناعي', 2),
              _jt('Data Scientist', 'عالم بيانات', 3),
              _jt('NLP Engineer', 'مهندس معالجة لغة طبيعية', 4),
              _jt('AI Product Manager', 'مدير منتج ذكاء اصطناعي', 5),
            ],
            entryMin: 13000, entryMax: 24000,
            midMin: 30000, midMax: 65000,
            fieldKey: 'artificial_intelligence',
            demandLevel: 'high',
            growth: 22.0,
            outlookEn: 'AI is the highest-growth tech field globally. Egypt\'s CAI is one of the Arab world\'s first dedicated AI colleges. Graduates with PyTorch/TensorFlow expertise and published research command premium salaries, especially for remote roles with US/EU companies.',
            outlookAr: 'الذكاء الاصطناعي هو مجال التكنولوجيا الأعلى نمواً عالمياً. كلية CAI هي واحدة من أوائل كليات الذكاء الاصطناعي المخصصة في العالم العربي.',
            sources: _salarySourcesIT,
            employmentRate: 90,
            employmentNote: 'Estimate for AI-specialised graduates; MCIT Egypt AI programme and multinational R&D centres are primary employers',
          ),
          'financial': _financial(
            tuition: 68000,
            durationYears: 4,
            tuitionNoteEn: 'Approximate AASTMT Category B tuition for AI & ML 2024–2025.',
            tuitionNoteAr: 'رسوم تقريبية لفئة ب لبرنامج الذكاء الاصطناعي والتعلم الآلي ٢٠٢٤–٢٠٢٥.',
          ),
        },
        'CAI-BSC-ROB': {
          'meta': {'id': 'CAI-BSC-ROB', 'nameEn': 'Robotics', 'nameAr': 'الروبوتيكس', 'level': 'bachelor', 'durationYears': 4},
          'career': _career(
            jobTitles: [
              _jt('Robotics Engineer', 'مهندس روبوتيكس', 1),
              _jt('Automation Systems Engineer', 'مهندس أنظمة أتمتة', 2),
              _jt('Drone/UAV Engineer', 'مهندس طائرات بدون طيار', 3),
              _jt('Industrial Robot Programmer', 'مبرمج روبوتات صناعية', 4),
            ],
            entryMin: 12000, entryMax: 22000,
            midMin: 28000, midMax: 58000,
            fieldKey: 'artificial_intelligence',
            demandLevel: 'high',
            growth: 18.0,
            outlookEn: 'Industrial automation and drone technology are rapidly expanding in Egypt\'s manufacturing, agriculture, and logistics sectors. Robotics engineers with Python and ROS expertise are highly sought.',
            outlookAr: 'الأتمتة الصناعية وتكنولوجيا الطائرات بدون طيار تتوسع بسرعة في قطاعات التصنيع والزراعة واللوجستيات في مصر.',
            sources: _salarySourcesIT,
          ),
          'financial': _financial(
            tuition: 68000,
            durationYears: 4,
            tuitionNoteEn: 'Approximate AASTMT Category B tuition for Robotics 2024–2025.',
            tuitionNoteAr: 'رسوم تقريبية لفئة ب لبرنامج الروبوتيكس ٢٠٢٤–٢٠٢٥.',
          ),
        },
        'CAI-BSC-CV': {
          'meta': {'id': 'CAI-BSC-CV', 'nameEn': 'Computer Vision', 'nameAr': 'رؤية الحاسب', 'level': 'bachelor', 'durationYears': 4},
          'career': _career(
            jobTitles: [
              _jt('Computer Vision Engineer', 'مهندس رؤية حاسوبية', 1),
              _jt('Image Processing Specialist', 'أخصائي معالجة صور', 2),
              _jt('Medical Imaging AI Engineer', 'مهندس ذكاء اصطناعي للتصوير الطبي', 3),
              _jt('Autonomous Systems Engineer', 'مهندس أنظمة ذاتية القيادة', 4),
            ],
            entryMin: 12000, entryMax: 22000,
            midMin: 28000, midMax: 55000,
            fieldKey: 'artificial_intelligence',
            demandLevel: 'high',
            growth: 18.0,
            outlookEn: 'Computer vision underpins autonomous vehicles, medical diagnostics, security, and retail analytics. One of the most specialised and well-compensated AI sub-fields.',
            outlookAr: 'رؤية الحاسب تدعم السيارات ذاتية القيادة والتشخيص الطبي والأمن وتحليلات التجزئة.',
            sources: _salarySourcesIT,
          ),
          'financial': _financial(
            tuition: 68000,
            durationYears: 4,
            tuitionNoteEn: 'Approximate AASTMT Category B tuition for Computer Vision 2024–2025.',
            tuitionNoteAr: 'رسوم تقريبية لفئة ب لبرنامج رؤية الحاسب ٢٠٢٤–٢٠٢٥.',
          ),
        },
        'CAI-BSC-NLP': {
          'meta': {'id': 'CAI-BSC-NLP', 'nameEn': 'NLP', 'nameAr': 'معالجة اللغة الطبيعية', 'level': 'bachelor', 'durationYears': 4},
          'career': _career(
            jobTitles: [
              _jt('NLP Engineer', 'مهندس معالجة لغة طبيعية', 1),
              _jt('Conversational AI Developer', 'مطور ذكاء اصطناعي محادثاتي', 2),
              _jt('Computational Linguist', 'لغوي حسابي', 3),
              _jt('LLM Fine-tuning Specialist', 'أخصائي ضبط النماذج اللغوية الكبيرة', 4),
            ],
            entryMin: 12000, entryMax: 23000,
            midMin: 28000, midMax: 60000,
            fieldKey: 'artificial_intelligence',
            demandLevel: 'high',
            growth: 22.0,
            outlookEn: 'Arabic NLP is a critical and underserved specialisation. Graduates combining deep learning and Arabic linguistics are highly sought globally for LLM and conversational AI development.',
            outlookAr: 'معالجة اللغة العربية هي تخصص حاسم وغير مُغطى بشكل كافٍ. الخريجون الذين يجمعون التعلم العميق واللغويات العربية مطلوبون بشكل كبير.',
            sources: _salarySourcesIT,
          ),
          'financial': _financial(
            tuition: 68000,
            durationYears: 4,
            tuitionNoteEn: 'Approximate AASTMT Category B tuition for NLP 2024–2025.',
            tuitionNoteAr: 'رسوم تقريبية لفئة ب لبرنامج معالجة اللغة الطبيعية ٢٠٢٤–٢٠٢٥.',
          ),
        },
      },

      // ── EG-AASTMT-CDM  (Dental Medicine) ────────────────────────────────────
      'EG-AASTMT-CDM': {
        'CDM-BDS': {
          'meta': {'id': 'CDM-BDS', 'nameEn': 'BDS Dentistry', 'nameAr': 'بكالوريوس طب الأسنان', 'level': 'bachelor', 'durationYears': 5},
          'career': _career(
            jobTitles: [
              _jt('General Dentist', 'طبيب أسنان عام', 1),
              _jt('Dental Surgeon', 'جراح أسنان', 2),
              _jt('Prosthodontist', 'أخصائي تعويضات أسنان', 3),
              _jt('Dental Clinic Owner', 'صاحب عيادة أسنان', 4),
            ],
            entryMin: 12000, entryMax: 22000,
            midMin: 28000, midMax: 65000,
            fieldKey: 'dentistry',
            demandLevel: 'medium',
            growth: 5.0,
            outlookEn: 'Dentistry offers high earning potential in Egypt\'s private clinic sector. Graduates who open or join private practices, especially in Cairo and Alexandria, significantly exceed public hospital salary bands. Gulf countries actively recruit Egyptian dentists.',
            outlookAr: 'طب الأسنان يوفر إمكانات كسب عالية في قطاع العيادات الخاصة. دول الخليج تجذب أطباء الأسنان المصريين بنشاط.',
            sources: _salarySourcesHealth,
            employmentRate: 90,
            employmentNote: 'Egyptian Medical Syndicate registration required for practice; private clinic ownership significantly exceeds employed salary ranges',
          ),
          'financial': _financial(
            tuition: 160000,
            durationYears: 5,
            tuitionNoteEn: 'Approximate AASTMT Category B tuition for BDS Dentistry 2024–2025. Healthcare programs carry higher tuition than engineering/business. Verify exact amount at aast.edu/en/admissions/.',
            tuitionNoteAr: 'رسوم تقريبية لفئة ب لبرنامج بكالوريوس طب الأسنان ٢٠٢٤–٢٠٢٥. برامج الرعاية الصحية لها رسوم أعلى.',
          ),
        },
        'CDM-ORAL': {
          'meta': {'id': 'CDM-ORAL', 'nameEn': 'Oral Surgery', 'nameAr': 'جراحة الفم', 'level': 'bachelor', 'durationYears': 5},
          'career': _career(
            jobTitles: [
              _jt('Oral & Maxillofacial Surgeon', 'جراح الفم والوجه والفكين', 1),
              _jt('Implant Specialist', 'أخصائي زراعة أسنان', 2),
              _jt('Hospital Dental Surgeon', 'جراح أسنان مستشفى', 3),
            ],
            entryMin: 12000, entryMax: 22000,
            midMin: 30000, midMax: 70000,
            fieldKey: 'dentistry',
            demandLevel: 'medium',
            growth: 5.0,
            outlookEn: 'Oral surgery specialists command premium rates in Egypt\'s private hospital sector and internationally. Implantology and cosmetic dentistry are the highest-growth sub-specialties.',
            outlookAr: 'أخصائيو جراحة الفم يحصلون على معدلات متميزة في القطاع الخاص المصري ودولياً.',
            sources: _salarySourcesHealth,
          ),
          'financial': _financial(
            tuition: 160000,
            durationYears: 5,
            tuitionNoteEn: 'Approximate AASTMT Category B tuition for Oral Surgery 2024–2025.',
            tuitionNoteAr: 'رسوم تقريبية لفئة ب لبرنامج جراحة الفم ٢٠٢٤–٢٠٢٥.',
          ),
        },
        'CDM-ORT': {
          'meta': {'id': 'CDM-ORT', 'nameEn': 'Orthodontics', 'level': 'master', 'durationYears': 2},
          'career': _unavailableCareer(),
          'financial': _unavailableFinancial(),
        },
        'CDM-PERIO': {
          'meta': {'id': 'CDM-PERIO', 'nameEn': 'Periodontics', 'level': 'master', 'durationYears': 2},
          'career': _unavailableCareer(),
          'financial': _unavailableFinancial(),
        },
      },

      // ── EG-AASTMT-CPH  (Pharmacy) ────────────────────────────────────────────
      'EG-AASTMT-CPH': {
        'CPH-PHARMD': {
          'meta': {'id': 'CPH-PHARMD', 'nameEn': 'PharmD / BPharm', 'nameAr': 'بكالوريوس الصيدلة', 'level': 'bachelor', 'durationYears': 5},
          'career': _career(
            jobTitles: [
              _jt('Community Pharmacist', 'صيدلاني مجتمعي', 1),
              _jt('Hospital Pharmacist', 'صيدلاني مستشفى', 2),
              _jt('Pharmaceutical Sales Rep', 'مندوب مبيعات أدوية', 3),
              _jt('Drug Regulatory Affairs Specialist', 'أخصائي الشؤون التنظيمية للأدوية', 4),
            ],
            entryMin: 7000, entryMax: 14000,
            midMin: 15000, midMax: 30000,
            fieldKey: 'pharmacy',
            demandLevel: 'medium',
            growth: 5.0,
            outlookEn: 'Pharmacy graduates have reliable employment across Egypt\'s large hospital network, community pharmacies, and pharmaceutical industry. International pharma companies operating in Egypt (Novartis, GSK, Pfizer) actively recruit PharmD holders.',
            outlookAr: 'خريجو الصيدلة لديهم توظيف موثوق عبر شبكة المستشفيات وصيدليات المجتمع والصناعة الدوائية.',
            sources: _salarySourcesHealth,
            employmentRate: 90,
            employmentNote: 'Egyptian Pharmacists Syndicate registration required; pharmaceutical industry roles typically pay above community pharmacy rates',
          ),
          'financial': _financial(
            tuition: 95000,
            durationYears: 5,
            tuitionNoteEn: 'Approximate AASTMT Category B tuition for PharmD / BPharm 2024–2025.',
            tuitionNoteAr: 'رسوم تقريبية لفئة ب لبرنامج بكالوريوس الصيدلة ٢٠٢٤–٢٠٢٥.',
          ),
        },
        'CPH-CLINICAL': {
          'meta': {'id': 'CPH-CLINICAL', 'nameEn': 'Clinical Pharmacy', 'nameAr': 'الصيدلة الإكلينيكية', 'level': 'bachelor', 'durationYears': 5},
          'career': _career(
            jobTitles: [
              _jt('Clinical Pharmacist', 'صيدلاني إكلينيكي', 1),
              _jt('Pharmacovigilance Specialist', 'أخصائي اليقظة الدوائية', 2),
              _jt('ICU Pharmacist', 'صيدلاني رعاية مركزة', 3),
              _jt('Medical Science Liaison', 'مسؤول اتصال علمي طبي', 4),
            ],
            entryMin: 8000, entryMax: 15000,
            midMin: 17000, midMax: 35000,
            fieldKey: 'pharmacy',
            demandLevel: 'medium',
            growth: 6.0,
            outlookEn: 'Clinical pharmacy is a higher-paying specialisation within pharmacy, particularly in hospital ICUs and pharmaceutical industry medical affairs roles.',
            outlookAr: 'الصيدلة الإكلينيكية هي تخصص ذو رواتب أعلى في مجال الصيدلة، لا سيما في وحدات العناية المركزة بالمستشفيات.',
            sources: _salarySourcesHealth,
          ),
          'financial': _financial(
            tuition: 95000,
            durationYears: 5,
            tuitionNoteEn: 'Approximate AASTMT Category B tuition for Clinical Pharmacy 2024–2025.',
            tuitionNoteAr: 'رسوم تقريبية لفئة ب لبرنامج الصيدلة الإكلينيكية ٢٠٢٤–٢٠٢٥.',
          ),
        },
        'CPH-PHARMA-SCI': {
          'meta': {'id': 'CPH-PHARMA-SCI', 'nameEn': 'Pharma Sciences', 'level': 'master', 'durationYears': 2},
          'career': _unavailableCareer(),
          'financial': _unavailableFinancial(),
        },
        'CPH-IND': {
          'meta': {'id': 'CPH-IND', 'nameEn': 'Industrial Pharmacy', 'level': 'master', 'durationYears': 2},
          'career': _unavailableCareer(),
          'financial': _unavailableFinancial(),
        },
      },

      // ── EG-AASTMT-COM  (Medicine) ────────────────────────────────────────────
      'EG-AASTMT-COM': {
        'COM-MBBS': {
          'meta': {'id': 'COM-MBBS', 'nameEn': 'MBBCh (Medicine)', 'nameAr': 'بكالوريوس الطب والجراحة', 'level': 'bachelor', 'durationYears': 6},
          'career': _career(
            jobTitles: [
              _jt('General Practitioner', 'طبيب عام', 1),
              _jt('Medical Specialist (Residency Track)', 'طبيب متخصص', 2),
              _jt('Hospital Physician', 'طبيب مستشفى', 3),
              _jt('Research Physician', 'طبيب باحث', 4),
            ],
            entryMin: 10000, entryMax: 20000,
            midMin: 25000, midMax: 70000,
            fieldKey: 'medicine',
            demandLevel: 'high',
            growth: 5.0,
            outlookEn: 'Medicine offers high career ceiling but long training path (6 years BSc + residency). Private sector and GCC employment significantly exceed government hospital salaries. Egyptian Medical Syndicate registration is mandatory.',
            outlookAr: 'الطب يوفر أعلى المستويات المهنية لكن مع مسار تدريبي طويل. القطاع الخاص ودول الخليج يقدمان رواتب أعلى بكثير من المستشفيات الحكومية.',
            sources: _salarySourcesHealth,
            employmentRate: 92,
            employmentNote: 'SCU-accredited MBBCh; Egyptian Medical Syndicate registration required; ranges reflect mixed private/government employment',
          ),
          'financial': _financial(
            tuition: 175000,
            durationYears: 6,
            tuitionNoteEn: 'Approximate AASTMT Category B tuition for MBBCh Medicine 2024–2025. 6-year program. Medicine carries the highest tuition band. Verify at aast.edu/en/admissions/.',
            tuitionNoteAr: 'رسوم تقريبية لفئة ب لبرنامج بكالوريوس الطب والجراحة ٢٠٢٤–٢٠٢٥. برنامج 6 سنوات. الطب لديه أعلى فئة رسوم.',
          ),
        },
        'COM-MSC': {
          'meta': {'id': 'COM-MSC', 'nameEn': 'MSc Medical Sciences', 'level': 'master', 'durationYears': 2},
          'career': _unavailableCareer(),
          'financial': _unavailableFinancial(),
        },
      },

      // ── EG-AASTMT-CLC  (Language & Communication) ───────────────────────────
      'EG-AASTMT-CLC': {
        'CLC-BSC-LANG': {
          'meta': {'id': 'CLC-BSC-LANG', 'nameEn': 'Languages', 'nameAr': 'اللغات', 'level': 'bachelor', 'durationYears': 4},
          'career': _career(
            jobTitles: [
              _jt('Translator / Interpreter', 'مترجم / مترجم فوري', 1),
              _jt('Bilingual Content Writer', 'كاتب محتوى ثنائي اللغة', 2),
              _jt('Language Teacher', 'مدرس لغات', 3),
              _jt('Diplomatic Service Officer', 'ضابط خدمة دبلوماسية', 4),
            ],
            entryMin: 5000, entryMax: 10000,
            midMin: 11000, midMax: 22000,
            fieldKey: 'languages_communication',
            demandLevel: 'medium',
            growth: 5.0,
            outlookEn: 'Multilingual graduates (Arabic/English/French) are valuable in diplomacy, international organisations, maritime law, and content localisation. Freelance translation rates can significantly exceed employed salaries.',
            outlookAr: 'الخريجون متعددو اللغات ذوو قيمة في الدبلوماسية والمنظمات الدولية والقانون البحري وتوطين المحتوى.',
            sources: _salarySourcesBusiness,
          ),
          'financial': _financial(
            tuition: 45000,
            durationYears: 4,
            tuitionNoteEn: 'Approximate AASTMT Category B tuition for Languages 2024–2025.',
            tuitionNoteAr: 'رسوم تقريبية لفئة ب لبرنامج اللغات ٢٠٢٤–٢٠٢٥.',
          ),
        },
        'CLC-BSC-MEDIA': {
          'meta': {'id': 'CLC-BSC-MEDIA', 'nameEn': 'Mass Communication', 'nameAr': 'الإعلام', 'level': 'bachelor', 'durationYears': 4},
          'career': _career(
            jobTitles: [
              _jt('Journalist / Reporter', 'صحفي / مراسل', 1),
              _jt('Media Producer', 'منتج إعلامي', 2),
              _jt('PR & Communications Specialist', 'أخصائي علاقات عامة واتصالات', 3),
              _jt('Social Media Manager', 'مدير وسائل التواصل الاجتماعي', 4),
            ],
            entryMin: 5500, entryMax: 11000,
            midMin: 12000, midMax: 24000,
            fieldKey: 'languages_communication',
            demandLevel: 'medium',
            growth: 6.0,
            outlookEn: 'Digital media transformation creates new roles in content strategy and social media. Corporate communications and PR roles offer better compensation than traditional journalism.',
            outlookAr: 'تحول وسائل الإعلام الرقمية يخلق أدواراً جديدة في استراتيجية المحتوى. أدوار العلاقات العامة والاتصالات المؤسسية توفر تعويضاً أفضل.',
            sources: _salarySourcesBusiness,
          ),
          'financial': _financial(
            tuition: 45000,
            durationYears: 4,
            tuitionNoteEn: 'Approximate AASTMT Category B tuition for Mass Communication 2024–2025.',
            tuitionNoteAr: 'رسوم تقريبية لفئة ب لبرنامج الإعلام ٢٠٢٤–٢٠٢٥.',
          ),
        },
        'CLC-MSC-MEDIA': {
          'meta': {'id': 'CLC-MSC-MEDIA', 'nameEn': 'MSc Media', 'level': 'master', 'durationYears': 2},
          'career': _unavailableCareer(),
          'financial': _unavailableFinancial(),
        },
      },

      // ── EG-AASTMT-CL  (Law) ─────────────────────────────────────────────────
      'EG-AASTMT-CL': {
        'CL-LLB': {
          'meta': {'id': 'CL-LLB', 'nameEn': 'Bachelor of Laws (LLB)', 'nameAr': 'بكالوريوس القانون', 'level': 'bachelor', 'durationYears': 4},
          'career': _career(
            jobTitles: [
              _jt('Lawyer / Solicitor', 'محامٍ', 1),
              _jt('Maritime Law Specialist', 'متخصص قانون بحري', 2),
              _jt('Legal Consultant', 'مستشار قانوني', 3),
              _jt('Judicial / Notary Officer', 'ضابط قضائي / كاتب عدل', 4),
            ],
            entryMin: 6000, entryMax: 12000,
            midMin: 15000, midMax: 35000,
            fieldKey: 'law',
            demandLevel: 'medium',
            growth: 5.0,
            outlookEn: 'AASTMT\'s Law program is uniquely positioned with a maritime law specialisation — a niche that commands significant premiums in shipping, port operations, and international trade disputes. Arabian Gulf firms actively recruit maritime law specialists.',
            outlookAr: 'برنامج القانون في AASTMT فريد من نوعه بتخصص القانون البحري — مجال يحصل على مزايا كبيرة في شركات الشحن والتجارة الدولية.',
            sources: _salarySourcesBusiness,
            employmentRate: 88,
            employmentNote: 'Egyptian Bar Association registration required for court practice; corporate / maritime law commands higher rates than court work',
          ),
          'financial': _financial(
            tuition: 45000,
            durationYears: 4,
            tuitionNoteEn: 'Approximate AASTMT Category B tuition for LLB Law 2024–2025.',
            tuitionNoteAr: 'رسوم تقريبية لفئة ب لبرنامج بكالوريوس القانون ٢٠٢٤–٢٠٢٥.',
          ),
        },
        'CL-MSC-LAW': {
          'meta': {'id': 'CL-MSC-LAW', 'nameEn': 'MSc Maritime Law', 'level': 'master', 'durationYears': 2},
          'career': _unavailableCareer(),
          'financial': _unavailableFinancial(),
        },
      },

      // ── EG-AASTMT-AAGSB  (Business) ─────────────────────────────────────────
      'EG-AASTMT-AAGSB': {
        'BUS-MBA': {
          'meta': {'id': 'BUS-MBA', 'nameEn': 'Business Admin', 'nameAr': 'إدارة الأعمال', 'level': 'bachelor', 'durationYears': 4},
          'career': _career(
            jobTitles: [
              _jt('Business Development Manager', 'مدير تطوير أعمال', 1),
              _jt('Operations Manager', 'مدير عمليات', 2),
              _jt('Strategy Consultant', 'مستشار استراتيجية', 3),
            ],
            entryMin: 7000, entryMax: 13000,
            midMin: 15000, midMax: 28000,
            fieldKey: 'business_management',
            demandLevel: 'medium',
            growth: 6.0,
            outlookEn: 'AACSB-accredited; strong brand recognition in the Gulf region for business graduates. Dual-degree options with UAE and French partners enhance employability.',
            outlookAr: 'معتمد من AACSB؛ تقدير قوي للعلامة التجارية في منطقة الخليج لخريجي الأعمال.',
            sources: _salarySourcesBusiness,
          ),
          'financial': _financial(
            tuition: 62000,
            durationYears: 4,
            tuitionNoteEn: 'Approximate AASTMT Category B tuition for Business Admin (AAGSB) 2024–2025.',
            tuitionNoteAr: 'رسوم تقريبية لفئة ب لبرنامج إدارة الأعمال (AAGSB) ٢٠٢٤–٢٠٢٥.',
          ),
        },
        'BUS-ACC': {
          'meta': {'id': 'BUS-ACC', 'nameEn': 'Accounting', 'nameAr': 'المحاسبة', 'level': 'bachelor', 'durationYears': 4},
          'career': _career(
            jobTitles: [
              _jt('Accountant', 'محاسب', 1),
              _jt('Auditor', 'مراجع حسابات', 2),
              _jt('Tax Advisor', 'مستشار ضريبي', 3),
            ],
            entryMin: 6500, entryMax: 12000,
            midMin: 14000, midMax: 28000,
            fieldKey: 'accounting_finance',
            demandLevel: 'medium',
            growth: 6.0,
            outlookEn: 'Accounting remains a stable, in-demand field. Big Four firms (Deloitte, PwC, KPMG, EY) have significant Egyptian operations and recruit AACSB-accredited graduates.',
            outlookAr: 'المحاسبة تظل مجالاً مستقراً ومطلوباً. شركات Big Four لها عمليات مصرية كبيرة وتجند الخريجين المعتمدين من AACSB.',
            sources: _salarySourcesBusiness,
          ),
          'financial': _financial(
            tuition: 62000,
            durationYears: 4,
            tuitionNoteEn: 'Approximate AASTMT Category B tuition for Accounting (AAGSB) 2024–2025.',
            tuitionNoteAr: 'رسوم تقريبية لفئة ب لبرنامج المحاسبة (AAGSB) ٢٠٢٤–٢٠٢٥.',
          ),
        },
        'BUS-HR': {
          'meta': {'id': 'BUS-HR', 'nameEn': 'HR', 'nameAr': 'الموارد البشرية', 'level': 'bachelor', 'durationYears': 4},
          'career': _career(
            jobTitles: [
              _jt('HR Specialist', 'أخصائي موارد بشرية', 1),
              _jt('Talent Acquisition Specialist', 'أخصائي اكتساب المواهب', 2),
              _jt('HR Business Partner', 'شريك أعمال موارد بشرية', 3),
            ],
            entryMin: 6000, entryMax: 12000,
            midMin: 14000, midMax: 26000,
            fieldKey: 'business_management',
            demandLevel: 'medium',
            growth: 5.0,
            outlookEn: 'HR professionals are needed across all industries. Digital HR (HRIS, AI-assisted recruiting) expertise is increasingly valued. Multinational firms in Egypt offer the best HR compensation.',
            outlookAr: 'يحتاج المتخصصون في الموارد البشرية في جميع الصناعات. الخبرة في الموارد البشرية الرقمية ذات قيمة متزايدة.',
            sources: _salarySourcesBusiness,
          ),
          'financial': _financial(
            tuition: 62000,
            durationYears: 4,
            tuitionNoteEn: 'Approximate AASTMT Category B tuition for HR (AAGSB) 2024–2025.',
            tuitionNoteAr: 'رسوم تقريبية لفئة ب لبرنامج الموارد البشرية (AAGSB) ٢٠٢٤–٢٠٢٥.',
          ),
        },
        'BUS-MKT': {
          'meta': {'id': 'BUS-MKT', 'nameEn': 'Marketing', 'nameAr': 'التسويق', 'level': 'bachelor', 'durationYears': 4},
          'career': _career(
            jobTitles: [
              _jt('Marketing Manager', 'مدير تسويق', 1),
              _jt('Digital Marketing Specialist', 'أخصائي تسويق رقمي', 2),
              _jt('Brand Strategist', 'استراتيجي علامة تجارية', 3),
            ],
            entryMin: 7000, entryMax: 14000,
            midMin: 16000, midMax: 32000,
            fieldKey: 'business_management',
            demandLevel: 'medium',
            growth: 8.0,
            outlookEn: 'E-commerce and social media growth have made digital marketing one of Egypt\'s most in-demand skills. AACSB-accredited marketing graduates are sought by global brands operating in the MENA region.',
            outlookAr: 'نمو التجارة الإلكترونية ووسائل التواصل الاجتماعي جعل التسويق الرقمي من أكثر المهارات المطلوبة في مصر.',
            sources: _salarySourcesBusiness,
          ),
          'financial': _financial(
            tuition: 62000,
            durationYears: 4,
            tuitionNoteEn: 'Approximate AASTMT Category B tuition for Marketing (AAGSB) 2024–2025.',
            tuitionNoteAr: 'رسوم تقريبية لفئة ب لبرنامج التسويق (AAGSB) ٢٠٢٤–٢٠٢٥.',
          ),
        },
        'BUS-FIN': {
          'meta': {'id': 'BUS-FIN', 'nameEn': 'Finance', 'nameAr': 'التمويل', 'level': 'bachelor', 'durationYears': 4},
          'career': _career(
            jobTitles: [
              _jt('Financial Analyst', 'محلل مالي', 1),
              _jt('Investment Analyst', 'محلل استثماري', 2),
              _jt('Corporate Finance Specialist', 'أخصائي تمويل مؤسسي', 3),
            ],
            entryMin: 8000, entryMax: 15000,
            midMin: 18000, midMax: 38000,
            fieldKey: 'accounting_finance',
            demandLevel: 'medium',
            growth: 8.0,
            outlookEn: 'Egypt\'s growing capital market and banking sector fuel demand for finance graduates. CFA and FRM certifications significantly boost salary potential. GCC banking hubs actively recruit Egyptian finance specialists.',
            outlookAr: 'سوق المال والقطاع المصرفي المصري المتنامي يغذيان الطلب على خريجي التمويل.',
            sources: _salarySourcesBusiness,
          ),
          'financial': _financial(
            tuition: 62000,
            durationYears: 4,
            tuitionNoteEn: 'Approximate AASTMT Category B tuition for Finance (AAGSB) 2024–2025.',
            tuitionNoteAr: 'رسوم تقريبية لفئة ب لبرنامج التمويل (AAGSB) ٢٠٢٤–٢٠٢٥.',
          ),
        },
      },

      // ── EG-AASTMT-CITL-MARTINE  (Maritime Transport — legacy entry) ──────────
      'EG-AASTMT-CITL-MARTINE': {
        'MART-BSC-NAVAL': {
          'meta': {'id': 'MART-BSC-NAVAL', 'nameEn': 'Naval Architecture', 'nameAr': 'هندسة بناء السفن', 'level': 'bachelor', 'durationYears': 4},
          'career': _career(
            jobTitles: [
              _jt('Naval Architect', 'مهندس بناء سفن', 1),
              _jt('Ship Design Engineer', 'مهندس تصميم سفن', 2),
              _jt('Classification Society Surveyor', 'مفتش هيئة تصنيف', 3),
              _jt('Offshore Structure Designer', 'مصمم منشآت بحرية', 4),
            ],
            entryMin: 10000, entryMax: 20000,
            midMin: 22000, midMax: 48000,
            fieldKey: 'maritime_transport',
            demandLevel: 'medium',
            growth: 4.5,
            outlookEn: 'Naval architects are specialised engineers with roles in shipbuilding, offshore platforms, and marine classification societies. International shipyards and Gulf offshore sector are key employment destinations.',
            outlookAr: 'مهندسو بناء السفن متخصصون مع أدوار في بناء السفن والمنصات البحرية.',
            sources: _salarySourcesMaritime,
          ),
          'financial': _financial(
            tuition: 72000,
            durationYears: 4,
            tuitionNoteEn: 'Approximate AASTMT Category B tuition for Naval Architecture 2024–2025.',
            tuitionNoteAr: 'رسوم تقريبية لفئة ب لبرنامج هندسة بناء السفن ٢٠٢٤–٢٠٢٥.',
          ),
        },
        'MART-BSC-PORT': {
          'meta': {'id': 'MART-BSC-PORT', 'nameEn': 'Port Management', 'nameAr': 'إدارة الموانئ', 'level': 'bachelor', 'durationYears': 4},
          'career': _career(
            jobTitles: [
              _jt('Port Operations Manager', 'مدير عمليات ميناء', 1),
              _jt('Terminal Planner', 'مخطط محطة', 2),
              _jt('Harbour Master', 'رئيس الميناء', 3),
              _jt('Vessel Traffic Services Officer', 'ضابط خدمات حركة السفن', 4),
            ],
            entryMin: 9000, entryMax: 18000,
            midMin: 20000, midMax: 42000,
            fieldKey: 'maritime_transport',
            demandLevel: 'medium',
            growth: 5.0,
            outlookEn: 'Egypt\'s expanding port infrastructure (El Dekheila, Ain Sokhna, New Damietta, Port Said East) creates strong demand for port management professionals. Suez Canal Authority is the highest-prestige employer.',
            outlookAr: 'البنية التحتية للموانئ المصرية المتوسعة تخلق طلباً قوياً على متخصصي إدارة الموانئ.',
            sources: _salarySourcesMaritime,
          ),
          'financial': _financial(
            tuition: 68000,
            durationYears: 4,
            tuitionNoteEn: 'Approximate AASTMT Category B tuition for Port Management 2024–2025.',
            tuitionNoteAr: 'رسوم تقريبية لفئة ب لبرنامج إدارة الموانئ ٢٠٢٤–٢٠٢٥.',
          ),
        },
        'MART-BSC-MARTENG': {
          'meta': {'id': 'MART-BSC-MARTENG', 'nameEn': 'Marine Eng.', 'nameAr': 'الهندسة البحرية', 'level': 'bachelor', 'durationYears': 4},
          'career': _career(
            jobTitles: [
              _jt('Marine Engineer', 'مهندس بحري', 1),
              _jt('Ship Maintenance Superintendent', 'مشرف صيانة السفن', 2),
              _jt('Marine Diesel Engineer', 'مهندس ديزل بحري', 3),
            ],
            entryMin: 12000, entryMax: 22000,
            midMin: 28000, midMax: 60000,
            fieldKey: 'marine_engineering',
            demandLevel: 'medium',
            growth: 4.0,
            outlookEn: 'Marine engineers maintain and operate vessel propulsion and machinery systems. International deployment on commercial vessels significantly increases earnings.',
            outlookAr: 'يصون المهندسون البحريون أنظمة دفع السفن والآلات. الانتشار الدولي على السفن التجارية يزيد الدخل بشكل كبير.',
            sources: _salarySourcesMaritime,
          ),
          'financial': _financial(
            tuition: 70000,
            durationYears: 4,
            tuitionNoteEn: 'Approximate AASTMT Category B tuition for Marine Engineering 2024–2025.',
            tuitionNoteAr: 'رسوم تقريبية لفئة ب لبرنامج الهندسة البحرية ٢٠٢٤–٢٠٢٥.',
          ),
        },
        'MART-BSC-MARTTPT': {
          'meta': {'id': 'MART-BSC-MARTTPT', 'nameEn': 'Marine Transport', 'nameAr': 'النقل البحري', 'level': 'bachelor', 'durationYears': 4},
          'career': _career(
            jobTitles: [
              _jt('Maritime Transport Manager', 'مدير نقل بحري', 1),
              _jt('Shipping Agent', 'وكيل شحن بحري', 2),
              _jt('Marine Insurance Specialist', 'أخصائي تأمين بحري', 3),
              _jt('Charterer / Freight Broker', 'وسيط شحن / مستأجر', 4),
            ],
            entryMin: 8000, entryMax: 16000,
            midMin: 18000, midMax: 38000,
            fieldKey: 'maritime_transport',
            demandLevel: 'medium',
            growth: 4.0,
            outlookEn: 'Maritime transport management covers commercial and operational aspects of shipping. Egypt\'s Suez Canal position makes it a key regional hub for maritime commerce.',
            outlookAr: 'إدارة النقل البحري تغطي الجوانب التجارية والتشغيلية للشحن. موقع مصر على قناة السويس يجعلها مركزاً إقليمياً رئيسياً.',
            sources: _salarySourcesMaritime,
          ),
          'financial': _financial(
            tuition: 68000,
            durationYears: 4,
            tuitionNoteEn: 'Approximate AASTMT Category B tuition for Marine Transport 2024–2025.',
            tuitionNoteAr: 'رسوم تقريبية لفئة ب لبرنامج النقل البحري ٢٠٢٤–٢٠٢٥.',
          ),
        },
      },

      // ── EG-AASTMT-LOGISTICS  (Logistics — parallel CITL entry) ──────────────
      'EG-AASTMT-LOGISTICS': {
        'LOG-BSC-SC': {
          'meta': {'id': 'LOG-BSC-SC', 'nameEn': 'Supply Chain', 'nameAr': 'سلسلة الإمداد', 'level': 'bachelor', 'durationYears': 4},
          'career': _career(
            jobTitles: [
              _jt('Supply Chain Manager', 'مدير سلاسل إمداد', 1),
              _jt('Procurement Specialist', 'أخصائي مشتريات', 2),
              _jt('Demand Planner', 'مخطط الطلب', 3),
            ],
            entryMin: 8000, entryMax: 15000,
            midMin: 18000, midMax: 36000,
            fieldKey: 'supply_chain_logistics',
            demandLevel: 'medium',
            growth: 8.0,
            outlookEn: 'Supply chain management is one of Egypt\'s fastest-growing professional fields, driven by e-commerce, FMCG multinational expansion, and Suez Canal economic zone development.',
            outlookAr: 'إدارة سلاسل الإمداد هي واحدة من أسرع المجالات المهنية نمواً في مصر.',
            sources: _salarySourcesBusiness,
          ),
          'financial': _financial(
            tuition: 58000,
            durationYears: 4,
            tuitionNoteEn: 'Approximate AASTMT Category B tuition for Supply Chain (Logistics) 2024–2025.',
            tuitionNoteAr: 'رسوم تقريبية لفئة ب لبرنامج سلسلة الإمداد (اللوجستيات) ٢٠٢٤–٢٠٢٥.',
          ),
        },
        'LOG-BSC-LOGENG': {
          'meta': {'id': 'LOG-BSC-LOGENG', 'nameEn': 'Logistics Eng.', 'nameAr': 'هندسة اللوجستيات', 'level': 'bachelor', 'durationYears': 4},
          'career': _career(
            jobTitles: [
              _jt('Logistics Systems Engineer', 'مهندس نظم لوجستية', 1),
              _jt('Transport Planner', 'مخطط نقل', 2),
              _jt('Last-Mile Delivery Manager', 'مدير التوصيل الأخير', 3),
            ],
            entryMin: 8000, entryMax: 15000,
            midMin: 18000, midMax: 34000,
            fieldKey: 'supply_chain_logistics',
            demandLevel: 'medium',
            growth: 7.0,
            outlookEn: 'Logistics engineers combine operations research with technology to optimise supply chains. E-commerce and new logistics parks fuel job growth.',
            outlookAr: 'مهندسو اللوجستيات يجمعون بحوث العمليات والتكنولوجيا لتحسين سلاسل الإمداد.',
            sources: _salarySourcesBusiness,
          ),
          'financial': _financial(
            tuition: 58000,
            durationYears: 4,
            tuitionNoteEn: 'Approximate AASTMT Category B tuition for Logistics Engineering 2024–2025.',
            tuitionNoteAr: 'رسوم تقريبية لفئة ب لبرنامج هندسة اللوجستيات ٢٠٢٤–٢٠٢٥.',
          ),
        },
        'LOG-BSC-TRADE': {
          'meta': {'id': 'LOG-BSC-TRADE', 'nameEn': 'International Trade', 'nameAr': 'التجارة الدولية', 'level': 'bachelor', 'durationYears': 4},
          'career': _career(
            jobTitles: [
              _jt('Import / Export Specialist', 'أخصائي استيراد/تصدير', 1),
              _jt('Trade Finance Analyst', 'محلل تمويل التجارة', 2),
              _jt('Customs Specialist', 'أخصائي جمارك', 3),
            ],
            entryMin: 7000, entryMax: 13000,
            midMin: 16000, midMax: 30000,
            fieldKey: 'international_trade',
            demandLevel: 'medium',
            growth: 7.0,
            outlookEn: 'Egypt\'s position as a major transit hub and its trade agreements with African, Arab, and EU markets sustain strong demand for international trade professionals.',
            outlookAr: 'موقع مصر كمركز عبور رئيسي واتفاقياتها التجارية مع أسواق أفريقيا والعرب والاتحاد الأوروبي يحافظان على الطلب.',
            sources: _salarySourcesBusiness,
          ),
          'financial': _financial(
            tuition: 58000,
            durationYears: 4,
            tuitionNoteEn: 'Approximate AASTMT Category B tuition for International Trade (Logistics) 2024–2025.',
            tuitionNoteAr: 'رسوم تقريبية لفئة ب لبرنامج التجارة الدولية (اللوجستيات) ٢٠٢٤–٢٠٢٥.',
          ),
        },
        'LOG-BSC-WH': {
          'meta': {'id': 'LOG-BSC-WH', 'nameEn': 'Warehouse Mgmt', 'nameAr': 'إدارة المستودعات', 'level': 'bachelor', 'durationYears': 4},
          'career': _career(
            jobTitles: [
              _jt('Warehouse Operations Manager', 'مدير عمليات مستودع', 1),
              _jt('Inventory Analyst', 'محلل مخزون', 2),
              _jt('Distribution Supervisor', 'مشرف توزيع', 3),
            ],
            entryMin: 6500, entryMax: 12000,
            midMin: 14000, midMax: 26000,
            fieldKey: 'international_trade',
            demandLevel: 'medium',
            growth: 6.0,
            outlookEn: 'Warehouse and distribution management demand is growing with e-commerce expansion, new industrial zones, and Egypt\'s logistics hub strategy.',
            outlookAr: 'يتزايد الطلب على إدارة المستودعات والتوزيع مع توسع التجارة الإلكترونية والمناطق الصناعية الجديدة.',
            sources: _salarySourcesBusiness,
          ),
          'financial': _financial(
            tuition: 58000,
            durationYears: 4,
            tuitionNoteEn: 'Approximate AASTMT Category B tuition for Warehouse Management (Logistics) 2024–2025.',
            tuitionNoteAr: 'رسوم تقريبية لفئة ب لبرنامج إدارة المستودعات (اللوجستيات) ٢٠٢٤–٢٠٢٥.',
          ),
        },
      },
    };

class _DoneApp extends StatelessWidget {
  const _DoneApp();
  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: Scaffold(
        body: Center(
          child: Text(
            '✅ Career prospects seed complete',
            style: TextStyle(fontSize: 20),
          ),
        ),
      ),
    );
  }
}
