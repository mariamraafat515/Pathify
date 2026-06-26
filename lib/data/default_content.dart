import 'package:flutter/material.dart';

import 'models/career_insight.dart';
import 'models/community_story.dart';
import 'models/feedback_entry.dart';
import 'models/internship.dart';
import 'models/university.dart';

/// Bundled defaults when Firestore has no documents or returns errors.
abstract final class DefaultContent {
  static const List<University> universities = [
    University(
      id: 'engineering',
      name: 'College of Engineering\n& Technology',
      imageAsset: 'assets/images/college_engineering.png',
      accentColor: Color(0xFFFF8F00),
    ),
    University(
      id: 'transport_logistics',
      name: 'International Transport\n& Logistics',
      imageAsset: 'assets/images/college_transport_logistics.png',
      accentColor: Color(0xFF26C6DA),
    ),
    University(
      id: 'maritime',
      name: 'College of Maritime\nTransport & Technology',
      imageAsset: 'assets/images/college_maritime.png',
      accentColor: Color(0xFF78909C),
    ),
    University(
      id: 'management',
      name: 'College of Management\n& Technology',
      imageAsset: 'assets/images/college_management.png',
      accentColor: Color(0xFFCE93D8),
    ),
    University(
      id: 'ai',
      name: 'College of Artificial\nIntelligence',
      imageAsset: 'assets/images/college_ai.png',
      accentColor: Color(0xFF40C4FF),
    ),
    University(
      id: 'computing',
      name: 'College of Computing\n& Information Technology',
      imageAsset: 'assets/images/college_computing.png',
      accentColor: Color(0xFF69F0AE),
    ),
    University(
      id: 'dentistry',
      name: 'College of\nDentistry',
      imageAsset: 'assets/images/college_dentistry.png',
      accentColor: Color(0xFF80DEEA),
    ),
    University(
      id: 'pharmacy',
      name: 'College of\nPharmacy',
      imageAsset: 'assets/images/college_pharmacy.png',
      accentColor: Color(0xFFA5D6A7),
    ),
  ];

  static final Map<String, University> _uniById = {
    for (final u in universities) u.id: u,
  };

  static University? universityById(String id) => _uniById[id];

  static const List<Internship> internships = [
    Internship(
      id: 'tech_google',
      title: 'Tech Internship',
      company: 'Google',
      duration: '3 months',
      iconEmoji: '💻',
      description:
          'Work with engineers on scalable systems, code reviews, and product launches. Strong CS fundamentals expected.',
    ),
    Internship(
      id: 'design_meta',
      title: 'Product Design',
      company: 'Meta',
      duration: '6 months',
      iconEmoji: '🎨',
      description:
          'Collaborate on UX research, prototyping, and design systems for consumer products.',
    ),
    Internship(
      id: 'ds_microsoft',
      title: 'Data Science',
      company: 'Microsoft',
      duration: '3 months',
      iconEmoji: '📊',
      description:
          'Analyze large datasets, build models, and communicate insights to partner teams.',
    ),
    Internship(
      id: 'marketing_amazon',
      title: 'Marketing',
      company: 'Amazon',
      duration: '6 months',
      iconEmoji: '📱',
      description:
          'Support campaigns, experimentation, and growth metrics across regional markets.',
    ),
  ];

  static final Map<String, Internship> _internById = {
    for (final i in internships) i.id: i,
  };

  static Internship? internshipById(String id) => _internById[id];

  static const List<CareerInsight> careerInsights = [
    CareerInsight(
      id: 'build_career',
      title: 'How to Build a Successful Career',
      author: 'Sarah Johnson',
      viewsLabel: '12.5K views',
      iconEmoji: '📈',
    ),
    CareerInsight(
      id: 'skills_2024',
      title: 'Top 10 Skills for 2026',
      author: 'Mark Chen',
      viewsLabel: '8.3K views',
      iconEmoji: '🎯',
    ),
    CareerInsight(
      id: 'transition',
      title: 'Navigating Your Career Transition',
      author: 'Emma Wilson',
      viewsLabel: '15.2K views',
      iconEmoji: '🚀',
    ),
    CareerInsight(
      id: 'balance',
      title: 'Work-Life Balance Tips',
      author: 'David Miller',
      viewsLabel: '9.8K views',
      iconEmoji: '⚖️',
    ),
  ];

  static final Map<String, CareerInsight> _insightById = {
    for (final c in careerInsights) c.id: c,
  };

  static CareerInsight? insightById(String id) => _insightById[id];

  static const List<CommunityStory> communityStories = [
    CommunityStory(
      id: 'ahmed',
      name: 'Ahmed Hassan',
      headline: 'From College to Senior Engineer',
      avatarEmoji: '👨‍💼',
      dateLabel: '2 days ago',
      likes: 234,
      comments: 45,
    ),
    CommunityStory(
      id: 'noor',
      name: 'Noor Fatima',
      headline: 'Breaking into Product Management',
      avatarEmoji: '👩‍💼',
      dateLabel: '5 days ago',
      likes: 189,
      comments: 32,
    ),
    CommunityStory(
      id: 'omar',
      name: 'Omar Saleh',
      headline: 'Building a Startup While Working',
      avatarEmoji: '👨‍🚀',
      dateLabel: '1 week ago',
      likes: 412,
      comments: 67,
    ),
    CommunityStory(
      id: 'layla',
      name: 'Layla Ahmed',
      headline: 'My Journey to Tech Leadership',
      avatarEmoji: '👩‍💻',
      dateLabel: '10 days ago',
      likes: 156,
      comments: 28,
    ),
  ];

  static final Map<String, CommunityStory> _storyById = {
    for (final s in communityStories) s.id: s,
  };

  static CommunityStory? storyById(String id) => _storyById[id];

  /// Sample rows used by `lib/dev_seed_feedbacks.dart` (Firestore `feedbacks`).
  static const List<FeedbackEntry> feedbacks = [
    FeedbackEntry(
      id: 'fatima_ahmed',
      name: 'Fatima Ahmed',
      stars: 5,
      sortOrder: 0,
      review:
          'Computer Science Academy provided a strong academic environment that supported our learning and helped us build solid technical and teamwork skills.',
    ),
    FeedbackEntry(
      id: 'fatima_suliman',
      name: 'Fatima Suliman',
      stars: 5,
      sortOrder: 1,
      review:
          'Pharmacy Academy offered quality education and guidance, helping students develop scientific knowledge and professional responsibility for their future careers.',
    ),
    FeedbackEntry(
      id: 'omar_khaled',
      name: 'Omar Khaled',
      stars: 4,
      sortOrder: 2,
      review:
          'Pathify made comparing faculties simple. The career insights helped me narrow programs before applying.',
    ),
  ];
}
