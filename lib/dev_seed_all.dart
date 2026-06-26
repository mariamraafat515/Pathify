// ignore_for_file: avoid_print
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart';

import 'data/default_content.dart';
import 'data/local_explore_data.dart';
import 'dev_seed_career_prospects.dart';
import 'firebase_options.dart';

/// Seeds ALL Firestore collections with full enriched data.
///
/// Run: `flutter run -t lib/dev_seed_all.dart -d emulator-5554 --no-hot`
/// Requires Anonymous sign-in enabled in Firebase Auth.
/// Wait for "Done." then press q to quit.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  if (FirebaseAuth.instance.currentUser == null) {
    print('Signing in anonymously for Firestore writes...');
    await FirebaseAuth.instance.signInAnonymously();
  }

  final db = FirebaseFirestore.instance;

  // ── 1. aastmt_colleges ───────────────────────────────────────────────────
  print('Seeding aastmt_colleges...');
  var batch = db.batch();
  for (final college in LocalExploreData.aastmtColleges) {
    batch.set(
      db.collection('aastmt_colleges').doc(college.id),
      college.toMap(),
      SetOptions(merge: true),
    );
  }
  await batch.commit();
  print('  ✓ ${LocalExploreData.aastmtColleges.length} colleges written');

  // ── 2. arab_institutions ─────────────────────────────────────────────────
  print('Seeding arab_institutions...');
  batch = db.batch();
  for (final inst in LocalExploreData.arabInstitutions) {
    batch.set(
      db.collection('arab_institutions').doc(inst.id),
      inst.toMap(),
      SetOptions(merge: true),
    );
  }
  await batch.commit();
  print('  ✓ ${LocalExploreData.arabInstitutions.length} institutions written');

  // ── 3. universities ──────────────────────────────────────────────────────
  print('Seeding universities...');
  batch = db.batch();
  for (var i = 0; i < DefaultContent.universities.length; i++) {
    final u = DefaultContent.universities[i];
    batch.set(
      db.collection('universities').doc(u.id),
      {
        'name': u.name,
        'imageAsset': u.imageAsset,
        'accentArgb': u.accentColor.toARGB32(),
        'sortOrder': i,
        'description': u.description,
      },
      SetOptions(merge: true),
    );
  }
  await batch.commit();
  print('  ✓ ${DefaultContent.universities.length} universities written');

  // ── 4. internships ───────────────────────────────────────────────────────
  print('Seeding internships...');
  final applyUrls = <String, String>{
    'tech_google': 'https://careers.google.com',
    'design_meta': 'https://metacareers.com',
    'ds_microsoft': 'https://careers.microsoft.com',
    'marketing_amazon': 'https://amazon.jobs',
  };

  final extraInternships = <Map<String, dynamic>>[
    {
      'id': 'pharma_novartis',
      'title': 'Pharma Research Intern',
      'company': 'Novartis Egypt',
      'duration': '3 months',
      'iconEmoji': '💊',
      'description':
          "Support pharmaceutical research and clinical trials at one of Egypt's leading pharma operations.",
      'applyUrl': 'https://novartis.com/careers',
      'sortOrder': 5,
    },
    {
      'id': 'eng_orascom',
      'title': 'Civil Engineering Intern',
      'company': 'Orascom Construction',
      'duration': '6 months',
      'iconEmoji': '🏗️',
      'description':
          'Gain hands-on experience in large-scale infrastructure and construction project management across Egypt.',
      'applyUrl': 'https://orascomconstruction.com',
      'sortOrder': 6,
    },
    {
      'id': 'maritime_suezcanal',
      'title': 'Maritime Operations Intern',
      'company': 'Suez Canal Authority',
      'duration': '3 months',
      'iconEmoji': '⚓',
      'description':
          "Learn port and vessel operations at one of the world's most strategic waterways.",
      'applyUrl': 'https://suezcanal.gov.eg',
      'sortOrder': 7,
    },
    {
      'id': 'logistics_dhl',
      'title': 'Supply Chain Intern',
      'company': 'DHL Egypt',
      'duration': '4 months',
      'iconEmoji': '📦',
      'description':
          'Work on logistics operations, route optimization, and supply chain analytics at a global leader.',
      'applyUrl': 'https://dhl.com/careers',
      'sortOrder': 8,
    },
  ];

  batch = db.batch();
  for (var i = 0; i < DefaultContent.internships.length; i++) {
    final job = DefaultContent.internships[i];
    final data = {
      ...job.toMap(),
      'sortOrder': i,
    };
    if (applyUrls.containsKey(job.id)) {
      data['applyUrl'] = applyUrls[job.id]!;
    }
    batch.set(
      db.collection('internships').doc(job.id),
      data,
      SetOptions(merge: true),
    );
  }
  for (final extra in extraInternships) {
    final id = extra['id'] as String;
    final data = Map<String, dynamic>.from(extra)..remove('id');
    batch.set(
      db.collection('internships').doc(id),
      data,
      SetOptions(merge: true),
    );
  }
  await batch.commit();
  print(
    '  ✓ ${DefaultContent.internships.length + extraInternships.length} internships written',
  );

  // ── 5. career_insights ───────────────────────────────────────────────────
  print('Seeding career_insights...');
  final insightBodies = <String, String>{
    'build_career':
        'Building a successful career starts with understanding your strengths and aligning them with market demand. '
            'Consistently invest in upskilling — whether through formal education, online courses, or mentorship programs.\n\n'
            'Networking remains one of the most underutilized tools for career advancement. Attend industry events, join '
            'professional associations, and connect with alumni who can open doors you did not know existed.\n\n'
            'Finally, embrace lifelong learning. The careers that will exist in 2030 may not exist today — stay curious, '
            'stay adaptable, and remember that every setback is a data point for growth.',
    'skills_2024':
        'The top skills employers seek in 2026 span both technical and human domains. On the technical side, data literacy, '
            'AI prompt engineering, cybersecurity awareness, and cloud computing proficiency top the list.\n\n'
            'Soft skills have never been more critical: communication across cultures, critical thinking, and the ability to '
            'work in agile cross-functional teams are rated as highly as technical expertise by leading employers.\n\n'
            'In Egypt specifically, bilingual fluency (Arabic and English), maritime and logistics expertise, and knowledge '
            'of regional trade routes give graduates a distinct competitive edge in the MENA job market.',
    'transition':
        'Career transitions are more common than ever — the average professional changes careers 2-3 times in their lifetime. '
            'The key is to treat a transition as a project: define your target role, audit your transferable skills, and create a 90-day plan.\n\n'
            'Seek out communities of people who made the same jump. Their experiences will save you months of trial and error '
            'and will give you a realistic picture of what the new path demands.\n\n'
            'Financially, plan for 6-12 months of runway if possible. A career transition made from a position of financial '
            'stability leads to better decisions than one made under pressure.',
    'balance':
        'Work-life balance is not a destination — it is a daily practice. The most effective professionals are not those who '
            'work the most hours but those who work the most intentional hours.\n\n'
            'Set clear boundaries: define your working hours, communicate them to colleagues, and protect your recovery time '
            'as fiercely as you protect your deadlines. Recovery is not laziness — it is performance maintenance.\n\n'
            'In the Egyptian professional context, where family and social obligations are central to wellbeing, integrating '
            'personal life with professional aspirations is both a cultural expectation and a strategic advantage.',
  };

  final extraInsights = <Map<String, dynamic>>[
    {
      'id': 'maritime_careers',
      'title': 'Career Paths in Maritime & Logistics',
      'author': 'Capt. Khaled Rashid',
      'viewsLabel': '6.1K views',
      'iconEmoji': '⚓',
      'sortOrder': 5,
      'body':
          "Egypt's strategic position along the Suez Canal makes maritime and logistics careers exceptionally valuable. "
              'Officers who graduate from accredited programs like AASTMT\'s CMTT can earn internationally competitive '
              'salaries from their very first posting.\n\n'
              'Career progression in maritime typically moves from Third Officer or Third Engineer through senior ranks to '
              'Captain or Chief Engineer. With the right certifications (STCW, DP, GMDSS), officers can work for global '
              'shipping companies and sail on vessels trading worldwide.\n\n'
              'Ashore careers in port management, maritime law, and logistics operations are growing rapidly as Egypt expands '
              'its port infrastructure at Ain Sokhna, El Dekheila, and the New Alamein economic zones.',
    },
    {
      'id': 'tech_careers_egypt',
      'title': 'Tech Careers in Egypt: Opportunities & Growth',
      'author': 'Eng. Sara Mahmoud',
      'viewsLabel': '11.3K views',
      'iconEmoji': '💻',
      'sortOrder': 6,
      'body':
          "Egypt's technology sector is booming, with Cairo and Alexandria emerging as regional hubs for software development, "
              'AI research, and fintech. Multinational companies like Valeo, Mentor Graphics, and Microsoft are actively '
              'recruiting Egyptian engineering graduates.\n\n'
              'Entry-level software engineers in Egypt earn between EGP 8,000 and 20,000 per month, with senior roles and '
              'remote positions for global companies pushing salaries significantly higher. The remote work revolution has '
              'been especially impactful for Egyptian tech graduates.\n\n'
              'Specializations in demand include mobile development (Flutter, React Native), cloud engineering (AWS, Azure, '
              'GCP), cybersecurity, and data science. AASTMT\'s CIT and CAI colleges are particularly well-positioned to '
              'supply these roles.',
    },
  ];

  batch = db.batch();
  for (var i = 0; i < DefaultContent.careerInsights.length; i++) {
    final insight = DefaultContent.careerInsights[i];
    batch.set(
      db.collection('career_insights').doc(insight.id),
      {
        ...insight.toMap(),
        'sortOrder': i,
        if (insightBodies.containsKey(insight.id))
          'body': insightBodies[insight.id]!,
      },
      SetOptions(merge: true),
    );
  }
  for (final extra in extraInsights) {
    final id = extra['id'] as String;
    final data = Map<String, dynamic>.from(extra)..remove('id');
    batch.set(
      db.collection('career_insights').doc(id),
      data,
      SetOptions(merge: true),
    );
  }
  await batch.commit();
  print(
    '  ✓ ${DefaultContent.careerInsights.length + extraInsights.length} career insights written',
  );

  // ── 6. community_stories ─────────────────────────────────────────────────
  print('Seeding community_stories...');
  final storyBodies = <String, String>{
    'ahmed':
        "I graduated from AASTMT's College of Computing and Information Technology in 2018 with a specialization in Software "
            'Engineering. My first job was a junior developer role at a local startup — it was intense, but I learned more '
            'in 6 months than in two years of coursework.\n\n'
            'The turning point came when I started contributing to open-source projects. A maintainer of a well-known '
            'JavaScript library noticed my pull requests and connected me with his team lead at a multinational. That '
            'referral led directly to my current role as a Senior Software Engineer.\n\n'
            'My advice: do not wait until you feel "ready." Start building, start contributing, and start connecting now. '
            'Your degree opens the door — what you do with your skills keeps you in the room.',
    'noor':
        'Breaking into Product Management from a logistics background was not a straight line. After graduating from '
            "AASTMT's CITL college, I spent three years in supply chain operations before I realized I wanted to build "
            'products, not just manage them.\n\n'
            'I took an intensive PM bootcamp online, built two side projects, and documented every user research session I '
            'conducted. That portfolio — not my degree — landed me my first PM interview.\n\n'
            'Product Management in Egypt is still a young discipline, which means there is enormous room to grow. If you '
            'can combine domain expertise (logistics, healthcare, fintech) with product thinking, you will be one of the '
            'most valuable people in any room.',
    'omar':
        'Running a startup while working full-time nearly broke me — but it also made me who I am. I co-founded a B2B '
            'logistics platform while working as a supply chain analyst at a large FMCG company. The first 18 months were '
            'grueling: evenings, weekends, every spare hour.\n\n'
            'The key to surviving the dual commitment was ruthless prioritization. I said no to almost everything that was '
            'not directly advancing either the startup or my professional development. Sleep, exercise, and one family day '
            'per week were non-negotiable.\n\n'
            'We eventually raised a seed round and I transitioned full-time to the startup. The lesson is that building '
            'while employed lets you validate your idea without existential financial pressure — the perfect proving ground.',
    'layla':
        'My journey from junior developer to Tech Lead at 28 was not about being the most talented person in the room. '
            'It was about being the most consistent.\n\n'
            'I made it a rule early on: every quarter, I would take on one project that scared me. A new programming '
            'language, leading a team for the first time, presenting at a conference. Discomfort was my compass.\n\n'
            'For women in tech in Egypt specifically: the landscape is changing, but you will still encounter resistance. '
            'Build your technical credibility so high that it becomes impossible to ignore. Find your allies — they exist '
            'in every organization. And mentor the women coming up behind you, because that rising tide lifts everyone.',
  };

  batch = db.batch();
  for (final story in DefaultContent.communityStories) {
    batch.set(
      db.collection('community_stories').doc(story.id),
      {
        ...story.toMap(),
        if (storyBodies.containsKey(story.id)) 'body': storyBodies[story.id]!,
      },
      SetOptions(merge: true),
    );
  }
  await batch.commit();
  print(
    '  ✓ ${DefaultContent.communityStories.length} community stories written',
  );

  // ── 10. career_prospects + financial_estimate (nested programs) ────────
  print('Seeding career_prospects + financial_estimate...');
  final uid = FirebaseAuth.instance.currentUser?.uid;
  print('  Auth UID: $uid (needs role=system_admin in users/$uid)');
  try {
    final careerResult = await seedCareerProspects(db);
    print('  ✓ career_prospects: ${careerResult.seededCareer} available');
    print('  ✓ financial_estimate: ${careerResult.seededFinancial} programs');
    if (careerResult.unavailableIds.isNotEmpty) {
      print('  ⚠ unavailable: ${careerResult.unavailableIds.length} postgrad programs');
    }
  } catch (e) {
    print('  ✗ Career seed failed: $e');
    print('  Assign role system_admin to users/$uid then re-run this script.');
  }

  print('');
  print('Done. All collections seeded successfully.');
  print('Quit with `q` in this terminal (exit() is not supported on web).');

  try {
    exit(0);
  } catch (_) {
    // On web exit() is not available — user presses q to quit.
  }
}
