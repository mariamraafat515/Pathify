import 'package:flutter/material.dart';

class University {
  final String id;
  final String name;
  final String imageAsset;
  final Color accentColor;

  const University({
    required this.id,
    required this.name,
    required this.imageAsset,
    required this.accentColor,
  });

  factory University.fromMap(String id, Map<String, dynamic> m) {
    final argb = (m['accentArgb'] as num?)?.toInt() ?? 0xFF1E3A8A;
    return University(
      id: id,
      name: (m['name'] as String?) ?? '',
      imageAsset: (m['imageAsset'] as String?) ?? 'assets/images/logo.png',
      accentColor: Color(argb),
    );
  }

  String get description =>
      (const {
        'engineering':
            'Programs blending theory and practice in engineering disciplines, labs, and industry partnerships.',
        'transport_logistics':
            'Global trade, supply chains, ports, and multimodal transport systems.',
        'maritime':
            'Maritime operations, naval architecture, port management, and shipping.',
        'management':
            'Business leadership, strategy, innovation, and organizational development.',
        'ai':
            'Machine learning, robotics, intelligent systems, and applied AI research.',
        'computing':
            'Software engineering, networks, cybersecurity, and information systems.',
        'dentistry':
            'Clinical dentistry, oral health sciences, and dental technology.',
        'pharmacy':
            'Pharmaceutical sciences, clinical pharmacy, and drug development.',
      })[id] ??
      'Explore programs, faculty, and opportunities in this college.';
}
