import re
from pathlib import Path

text = Path("lib/dev_seed_career_prospects.dart").read_text(encoding="utf-8")
college = None
prog = None
levels: dict[str, str] = {}

for line in text.splitlines():
    m_college = re.match(r"\s+'(EG-AASTMT-[^']+)': \{", line)
    if m_college:
        college = m_college.group(1)
        prog = None
        continue

    if college and re.match(r"\s+'[A-Z][^']+': \{", line):
        m_prog = re.match(r"\s+'([A-Z][^']+)': \{", line)
        if m_prog:
            prog = m_prog.group(1)
        continue

    if "'meta':" in line and "'id':" in line:
        m_id = re.search(r"'id': '([^']+)'", line)
        if m_id:
            prog = m_id.group(1)

    m_demand = re.search(r"demandLevel: '(high|medium|low)'", line)
    if college and prog and m_demand:
        levels[f"{college}/{prog}"] = m_demand.group(1)
        prog = None

# App catalog IDs that differ from seed doc IDs.
aliases = {
    "EG-AASTMT-CITL/CITL-BSC-WH": "EG-AASTMT-CITL/CITL-BSC-WHMGT",
}

out = Path("lib/data/local_career_demand.dart")
lines = [
    "// Generated from lib/dev_seed_career_prospects.dart — do not edit by hand.",
    "// Regenerate: python tool/extract_demand_levels.py",
    "",
    "/// Bundled labor-market demand levels for offline INSIGHTS filters.",
    "abstract final class LocalCareerDemand {",
    "  static const Map<String, String> _byProgramPath = {",
]
for k in sorted(levels.keys()):
    lines.append(f"    '{k}': '{levels[k]}',")
lines += [
    "  };",
    "",
    "  /// Maps explore-catalog program IDs to seed paths when they differ.",
    "  static const Map<String, String> _pathAliases = {",
]
for app_key, seed_key in sorted(aliases.items()):
    target = levels.get(seed_key, "medium")
    lines.append(f"    '{app_key}': '{target}',")
lines += [
    "  };",
    "",
    "  static String demandLevelFor(String collegeId, String programId) {",
    "    final key = '$collegeId/$programId';",
    "    return _pathAliases[key] ??",
    "        _byProgramPath[key] ??",
    "        'medium';",
    "  }",
    "}",
    "",
]
out.write_text("\n".join(lines), encoding="utf-8")
high = sum(1 for v in levels.values() if v == "high")
print(f"Wrote {len(levels)} seed entries (+{len(aliases)} aliases) to {out}")
print(f"high={high}, medium={sum(1 for v in levels.values() if v == 'medium')}")
