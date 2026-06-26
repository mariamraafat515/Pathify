# Career Insights & Financial Estimation — Data Methodology

## REQ Traceability

| REQ | SRS Description | Implementation |
|-----|----------------|----------------|
| REQ-5.7.1 | Future Career Prospects section on program page | `program_career_section.dart` — job title chips, `career_prospects/main` doc |
| REQ-5.7.2 | Entry-level + mid-career salary ranges (EGP) | `SalaryBandEgp` model; shown in `_SheetBody` salary card |
| REQ-5.7.3 | `sources[]` array with name, URL, retrievedDate | Every `career_prospects/main` and `financial_estimate/main` doc has `sources[]` |
| REQ-5.7.4 | "Data Currently Unavailable" when data absent | `dataStatus: "unavailable"` → `careerDataUnavailable` l10n string shown |
| REQ-5.4.4 | Financial estimation on Compare/program view | `ProgramFinancialEstimate` model; city toggle (Alexandria/Cairo); total program cost |

---

## Firestore Schema

```
aastmt_colleges/{collegeId}
  └── programs/{programId}          ← mirrors embedded programs[] array
        ├── career_prospects/main   ← CareerProspects model
        └── financial_estimate/main ← ProgramFinancialEstimate model
```

Same pattern for `arab_institutions/{instId}/programs/{programId}/...`

---

## Salary Data Sources

All salary figures are in **EGP/month**, Egypt **private sector**, surveys **2024–2025**.

| Source | URL | Used for |
|--------|-----|----------|
| WageIndicator Egypt | https://wageindicator.org/salary/salary-check/egypt | IT, Engineering, Business, Maritime, Healthcare |
| Glassdoor Egypt | https://www.glassdoor.com/Salaries/egypt-salary-SRCH_IL.0,5_IN65.htm | IT, Engineering cross-check |
| LinkedIn Salary Egypt | https://www.linkedin.com/salary/ | Engineering, IT cross-check |
| Egyptian Medical Syndicate | https://www.syndicate.org.eg/ | Dentistry, Pharmacy, Medicine |
| ILO Arab States | https://www.ilo.org/beirut/ | Maritime, Labour market |
| MCIT Egypt | https://mcit.gov.eg/ | Tech demand / growth trends |
| AASTMT Admissions | https://www.aast.edu/en/admissions/ | Tuition bands |

---

## Tuition Data

AASTMT tuition is tiered by high-school grade band (Category A/B/C).
Category A graduates receive up to ~50% discount.  
**All figures below are approximate Category B for 2024–2025. Verify annually at https://www.aast.edu/en/admissions/**

| College | Approx. Category B Tuition (EGP/yr) | Program Duration |
|---------|-------------------------------------|-----------------|
| COE (Engineering) | 70,000–72,000 | 5 years |
| CMTT (Maritime) | 75,000 + hostel fees | 4 years |
| CMT (Management) | 60,000 | 4 years |
| CITL (Intl Transport) | 58,000 | 4 years |
| CIT (Computing/IT) | 65,000 | 4 years |
| CAI (AI) | 68,000 | 4 years |
| CDM (Dentistry) | 160,000 | 5 years |
| CPH (Pharmacy) | 95,000 | 5 years |
| COM (Medicine) | 175,000 | 6 years |
| CLC (Language) | 45,000 | 4 years |
| CL (Law) | 45,000 | 4 years |
| AAGSB (Business) | 62,000 | 4 years |

Living costs: Alexandria 48,000 EGP/yr · Cairo 55,000 EGP/yr · Transport 12,000 EGP/yr  
(Source: CAPMAS household expenditure patterns + Egyptian student housing surveys)

---

## Program Data Reference Table

| Program ID | College | Level | Entry Salary EGP/mo | Mid Salary EGP/mo | Data Status |
|-----------|---------|-------|--------------------|--------------------|-------------|
| COE-BSC-ARCH | COE | Bachelor | 7K–13K | 15K–30K | available |
| COE-BSC-CBE | COE | Bachelor | 7K–14K | 16K–32K | available |
| COE-BSC-MECH | COE | Bachelor | 7K–14K | 15K–30K | available |
| COE-BSC-MARINE | COE | Bachelor | 10K–20K | 22K–50K | available |
| COE-BSC-ECE | COE | Bachelor | 8K–16K | 18K–38K | available |
| COE-BSC-CPE | COE | Bachelor | 10K–18K | 22K–45K | available |
| COE-BSC-EPCC | COE | Bachelor | 8K–15K | 17K–33K | available |
| COE-BSC-MTRX | COE | Bachelor | 8K–16K | 18K–35K | available |
| COE-MSC-ECE | COE | Master | — | — | unavailable |
| COE-PHD-ENG | COE | PhD | — | — | unavailable |
| CMTT-BSC-MTT | CMTT | Bachelor | 15K–30K | 35K–80K | available |
| CMTT-BSC-MET | CMTT | Bachelor | 12K–25K | 30K–65K | available |
| CMTT-MSC-MTT | CMTT | Master | — | — | unavailable |
| CMTT-PHD-MTT | CMTT | PhD | — | — | unavailable |
| CMT-BSC-MGT | CMT | Bachelor | 7K–13K | 15K–28K | available |
| CMT-BSC-MKT | CMT | Bachelor | 7K–14K | 16K–32K | available |
| CMT-BSC-ACC | CMT | Bachelor | 6.5K–12K | 14K–28K | available |
| CMT-BSC-FIN | CMT | Bachelor | 8K–15K | 18K–38K | available |
| CMT-BSC-BIS | CMT | Bachelor | 8K–15K | 18K–35K | available |
| CITL-BSC-LOG | CITL | Bachelor | 8K–15K | 18K–36K | available |
| CITL-BSC-ITM | CITL | Bachelor | 8K–15K | 18K–34K | available |
| CITL-BSC-TRADE | CITL | Bachelor | 7K–13K | 16K–30K | available |
| CITL-BSC-WHMGT | CITL | Bachelor | 6.5K–12K | 14K–26K | available |
| CIT-BSC-CS | CIT | Bachelor | 9K–17K | 20K–40K | available |
| CIT-BSC-SE | CIT | Bachelor | 10K–18K | 22K–45K | available |
| CIT-BSC-IS | CIT | Bachelor | 8K–15K | 18K–35K | available |
| CIT-BSC-CYB | CIT | Bachelor | 11K–20K | 25K–55K | available |
| CIT-BSC-MULTI | CIT | Bachelor | 6K–12K | 14K–26K | available |
| CAI-BSC-AI | CAI | Bachelor | 13K–24K | 30K–65K | available |
| CAI-BSC-ROB | CAI | Bachelor | 12K–22K | 28K–58K | available |
| CAI-BSC-CV | CAI | Bachelor | 12K–22K | 28K–55K | available |
| CAI-BSC-NLP | CAI | Bachelor | 12K–23K | 28K–60K | available |
| CDM-BDS | CDM | Bachelor | 12K–22K | 28K–65K | available |
| CDM-ORAL | CDM | Bachelor | 12K–22K | 30K–70K | available |
| CDM-ORT | CDM | Master | — | — | unavailable |
| CDM-PERIO | CDM | Master | — | — | unavailable |
| CPH-PHARMD | CPH | Bachelor | 7K–14K | 15K–30K | available |
| CPH-CLINICAL | CPH | Bachelor | 8K–15K | 17K–35K | available |
| CPH-PHARMA-SCI | CPH | Master | — | — | unavailable |
| CPH-IND | CPH | Master | — | — | unavailable |
| COM-MBBS | COM | Bachelor | 10K–20K | 25K–70K | available |
| COM-MSC | COM | Master | — | — | unavailable |
| CLC-BSC-LANG | CLC | Bachelor | 5K–10K | 11K–22K | available |
| CLC-BSC-MEDIA | CLC | Bachelor | 5.5K–11K | 12K–24K | available |
| CLC-MSC-MEDIA | CLC | Master | — | — | unavailable |
| CL-LLB | CL | Bachelor | 6K–12K | 15K–35K | available |
| CL-MSC-LAW | CL | Master | — | — | unavailable |
| BUS-MBA | AAGSB | Bachelor | 7K–13K | 15K–28K | available |
| BUS-ACC | AAGSB | Bachelor | 6.5K–12K | 14K–28K | available |
| BUS-HR | AAGSB | Bachelor | 6K–12K | 14K–26K | available |
| BUS-MKT | AAGSB | Bachelor | 7K–14K | 16K–32K | available |
| BUS-FIN | AAGSB | Bachelor | 8K–15K | 18K–38K | available |
| MART-BSC-NAVAL | CITL-MARTINE | Bachelor | 10K–20K | 22K–48K | available |
| MART-BSC-PORT | CITL-MARTINE | Bachelor | 9K–18K | 20K–42K | available |
| MART-BSC-MARTENG | CITL-MARTINE | Bachelor | 12K–22K | 28K–60K | available |
| MART-BSC-MARTTPT | CITL-MARTINE | Bachelor | 8K–16K | 18K–38K | available |
| LOG-BSC-SC | LOGISTICS | Bachelor | 8K–15K | 18K–36K | available |
| LOG-BSC-LOGENG | LOGISTICS | Bachelor | 8K–15K | 18K–34K | available |
| LOG-BSC-TRADE | LOGISTICS | Bachelor | 7K–13K | 16K–30K | available |
| LOG-BSC-WH | LOGISTICS | Bachelor | 6.5K–12K | 14K–26K | available |

**Total: 42 bachelor programs with `available` data · 12 postgrad programs marked `unavailable`**

---

## Refresh Cadence

Salary data should be refreshed every **6 months** (January and July) to reflect EGP exchange rate changes and market surveys.  
Tuition figures should be verified **annually** at the start of each academic year.

---

## Seed Commands

```bash
# Seed career prospects and financial estimate subcollections
flutter run -t lib/dev_seed_career_prospects.dart -d <deviceId>

# Seed all collections (colleges + career data combined)
flutter run -t lib/dev_seed_all.dart -d <deviceId>
```

Requires a Firestore user with `system_admin` or `uni_admin` role.  
Assign the role via Firestore Console → `users/{uid}` → set `role: "system_admin"` before running.

---

## Notes

- Maritime Transport (CMTT-BSC-MTT) EGP ranges reflect **domestic employer rates**.  
  International vessel officers are typically paid in USD; a 3rd Officer earns approximately USD 2,000–5,000/month depending on flag state and company — not reflected in the EGP band.
- All healthcare salary ranges are for **private sector / clinic employment**.  
  Government hospital rates are lower. Egyptian Medical Syndicate registration is required for independent practice.
- AACSB and ABET accreditation for CMT/COE programs typically commands a **10–20% salary premium** in the Egyptian market.
