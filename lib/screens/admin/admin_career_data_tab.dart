import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/career_program_catalog_repository.dart';
import '../../l10n/app_localizations.dart';

class AdminCareerDataTab extends StatelessWidget {
  const AdminCareerDataTab({super.key, required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<CareerProgramListing>>(
      stream: CareerProgramCatalogRepository.instance.watchUnavailablePrograms(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final items = snap.data ?? [];
        if (items.isEmpty) {
          return Center(
            child: Text(
              l10n.adminNoCareerDataGaps,
              style: const TextStyle(color: Color(0xFF888888)),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          itemBuilder: (context, i) {
            final item = items[i];
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.pathKey,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF888888),
                      fontFamily: 'monospace',
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.programNameEn,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    item.collegeNameEn,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF666666),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.careerDataUnavailable,
                    style: const TextStyle(fontSize: 12, height: 1.4),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: () => context.push(
                      '/college/${item.collegeId}/program/${item.programId}',
                    ),
                    icon: const Icon(Icons.open_in_new, size: 16),
                    label: Text(l10n.adminViewProgram),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
