// Generated from lib/dev_seed_career_prospects.dart — do not edit by hand.
// Regenerate: python tool/extract_demand_levels.py

/// Bundled labor-market demand levels for offline INSIGHTS filters.
abstract final class LocalCareerDemand {
  static const Map<String, String> _byProgramPath = {
    'EG-AASTMT-AAGSB/BUS-ACC': 'medium',
    'EG-AASTMT-AAGSB/BUS-FIN': 'medium',
    'EG-AASTMT-AAGSB/BUS-HR': 'medium',
    'EG-AASTMT-AAGSB/BUS-MBA': 'medium',
    'EG-AASTMT-AAGSB/BUS-MKT': 'medium',
    'EG-AASTMT-CAI/CAI-BSC-AI': 'high',
    'EG-AASTMT-CAI/CAI-BSC-CV': 'high',
    'EG-AASTMT-CAI/CAI-BSC-NLP': 'high',
    'EG-AASTMT-CAI/CAI-BSC-ROB': 'high',
    'EG-AASTMT-CDM/CDM-BDS': 'medium',
    'EG-AASTMT-CDM/CDM-ORAL': 'medium',
    'EG-AASTMT-CIT/CIT-BSC-CS': 'high',
    'EG-AASTMT-CIT/CIT-BSC-CYB': 'high',
    'EG-AASTMT-CIT/CIT-BSC-IS': 'medium',
    'EG-AASTMT-CIT/CIT-BSC-MULTI': 'medium',
    'EG-AASTMT-CIT/CIT-BSC-SE': 'high',
    'EG-AASTMT-CITL-MARTINE/MART-BSC-MARTENG': 'medium',
    'EG-AASTMT-CITL-MARTINE/MART-BSC-MARTTPT': 'medium',
    'EG-AASTMT-CITL-MARTINE/MART-BSC-NAVAL': 'medium',
    'EG-AASTMT-CITL-MARTINE/MART-BSC-PORT': 'medium',
    'EG-AASTMT-CITL/CITL-BSC-ITM': 'medium',
    'EG-AASTMT-CITL/CITL-BSC-LOG': 'medium',
    'EG-AASTMT-CITL/CITL-BSC-TRADE': 'medium',
    'EG-AASTMT-CITL/CITL-BSC-WHMGT': 'medium',
    'EG-AASTMT-CL/CL-LLB': 'medium',
    'EG-AASTMT-CLC/CLC-BSC-LANG': 'medium',
    'EG-AASTMT-CLC/CLC-BSC-MEDIA': 'medium',
    'EG-AASTMT-CMT/CMT-BSC-ACC': 'medium',
    'EG-AASTMT-CMT/CMT-BSC-BIS': 'medium',
    'EG-AASTMT-CMT/CMT-BSC-FIN': 'medium',
    'EG-AASTMT-CMT/CMT-BSC-MGT': 'medium',
    'EG-AASTMT-CMT/CMT-BSC-MKT': 'medium',
    'EG-AASTMT-CMTT/CMTT-BSC-MET': 'medium',
    'EG-AASTMT-CMTT/CMTT-BSC-MTT': 'medium',
    'EG-AASTMT-COE/COE-BSC-ARCH': 'medium',
    'EG-AASTMT-COE/COE-BSC-CBE': 'medium',
    'EG-AASTMT-COE/COE-BSC-CPE': 'high',
    'EG-AASTMT-COE/COE-BSC-ECE': 'high',
    'EG-AASTMT-COE/COE-BSC-EPCC': 'medium',
    'EG-AASTMT-COE/COE-BSC-MARINE': 'medium',
    'EG-AASTMT-COE/COE-BSC-MECH': 'medium',
    'EG-AASTMT-COE/COE-BSC-MTRX': 'high',
    'EG-AASTMT-COM/COM-MBBS': 'high',
    'EG-AASTMT-CPH/CPH-CLINICAL': 'medium',
    'EG-AASTMT-CPH/CPH-PHARMD': 'medium',
    'EG-AASTMT-LOGISTICS/LOG-BSC-LOGENG': 'medium',
    'EG-AASTMT-LOGISTICS/LOG-BSC-SC': 'medium',
    'EG-AASTMT-LOGISTICS/LOG-BSC-TRADE': 'medium',
    'EG-AASTMT-LOGISTICS/LOG-BSC-WH': 'medium',
  };

  /// Maps explore-catalog program IDs to seed paths when they differ.
  static const Map<String, String> _pathAliases = {
    'EG-AASTMT-CITL/CITL-BSC-WH': 'medium',
  };

  static String demandLevelFor(String collegeId, String programId) {
    final key = '$collegeId/$programId';
    return _pathAliases[key] ??
        _byProgramPath[key] ??
        'medium';
  }
}
