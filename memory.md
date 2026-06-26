# Pathify — specification memory

This file summarizes the graduation project documentation: **`Graduation_Project_pathify__CCIT  (2).pdf`** (AASTMT CCIT, Alexandria, 2026). Use it for implementation planning, AI context, and traceability to the thesis/SRS.

---

## Document source

- **Path:** `Graduation_Project_pathify__CCIT  (2).pdf` (project root)
- **Institution:** Arab Academy for Science, Technology and Maritime Transport (AASTMT), College of Computing and Information Technology, Alexandria
- **Supervisor:** Dr. Hagar Hussein
- **Standards referenced:** IEEE 12207 (lifecycle), IEEE 830 (SRS — Appendix A), IEEE 829 (test plan — Appendix B), UML (Chapters 4–5), WCAG 2.1, ISO/IEC 27001 and GDPR-style principles

---

## Product summary

**Pathify** is a **web and mobile decision-support system** for Egyptian **high-school students**, with emphasis on **Alexandria** and **AASTMT**, and data scope described as **Alexandria and Cairo**. It:

- Centralizes university/program data (admissions, fees, facilities, campus life, language, scholarships, career outcomes).
- Provides **search**, **filtering**, **side-by-side comparison**, a **multi-section questionnaire** for profiling, an **AI-based recommendation engine** (with justifications and confidence), **reviews/ratings/Q&A**, **career and financial estimation**, **notifications**, **Arabic and English (RTL)**, **RBAC**, and **limited offline** access to essential content.

---

## User roles (RBAC)

1. **Student** (primary)
2. **Reviewer** (current student or alumni)
3. **University administrator**
4. **System administrator**

---

## Technology stack (as specified in the PDF)

| Layer | Choice in document |
|--------|---------------------|
| Backend | **Django (Python)**, REST APIs |
| Frontend (web) | **Vue.js** |
| Database | **MySQL** or **PostgreSQL** |
| Recommendations | **SVD** (collaborative filtering / matrix factorization); **Scikit-learn**, **Surprise** (SRS) |
| Chatbot | **RAG** over educational data + **generative AI APIs** |
| Auth | Email/password; optional **Google/Facebook** OAuth; JWT-style session description |
| Tooling | Git/GitHub, draw.io/Lucidchart, Agile; testing: Postman, Selenium/Appium, JMeter, Jira |

**Implementation note:** If the repository uses a different stack (e.g. Flutter only), treat this document as the **academic spec** and either implement to match or record **deliberate deviations** in project docs.

---

## High-level objectives (thesis)

1. Data collection and structuring (universities, majors, admissions, fees, facilities, life, location, language, scholarships).
2. Student profiling (questionnaire: strengths, interests, personality, soft skills, budget, etc.).
3. AI recommendation engine (ranked list, justifications, confidence, alternatives).
4. Comparison tools (multi-dimensional).
5. Reviews, alumni feedback, outcome data where available.
6. Alerts and notifications (deadlines, scholarships, requirement changes).
7. Multilingual, accessible UI; optional offline for key content.
8. Usability evaluation with real students.
9. Future job market insights.
10. Security, privacy, ethical handling of student data.

---

## Major constraints (thesis)

- Data accuracy and availability depend on universities and admins.
- Bilingual (Arabic/English) and accessibility expectations.
- Web + mobile performance with AI, search, comparison, limited offline.
- Security and privacy (sensitive student data).
- Fixed graduation timeline and budget (scope, hosting, paid AI).
- Egyptian regulatory and educational context.
- Maintainability and extensibility (new universities/cities without full rewrite).
- Recommendations limited by data, model assumptions, and edge cases.
- Balancing stakeholders (students, reviewers, uni admins, system admins).

---

## Design approach (thesis)

- **Alternatives considered:** static directory; rule-based recommender; **AI-based (chosen)** — **SVD** selected over heavier deep learning for accuracy vs. explainability vs. effort within schedule.
- **Patterns:** MVC, Repository, Strategy (recommendation algorithms), Observer (notifications), Factory (roles/components).
- **Iterative phases (summary):**
  1. Foundation: auth, roles, data store, browse/search, early questionnaire.
  2. Personalization: profiling + **SVD** + clearer explanations and presentation.
  3. Comparison, career insights, financial tools, i18n, UX/accessibility.
  4. Reviews, Q&A, mentoring, notifications, moderation, performance and security hardening.

---

## Functional requirements (Chapter 4 — condensed)

- **Authentication:** signup/sign-in (email/password), optional social login; profiles (name, school, grades, preferences).
- **Roles:** Student, Reviewer, University admin, System admin; RBAC.
- **Data:** Central DB for universities, campuses, colleges, departments, programs, admissions, fees, facilities, contacts, media; admin CRUD.
- **Search/filter:** name, city, keywords, category; tuition, location, ranking, program type, language, facilities.
- **Comparison:** side-by-side across cost, admissions, facilities, career outcomes, etc.
- **Questionnaire:** multi-section; stored in profile; drives recommendations.
- **AI recommendations:** ranked universities/programs; justification, confidence, alternatives.
- **Reviews/Q&A:** submit, moderate (flagging, admin approval).
- **Career/finance:** career paths, salaries, employment signals; cost estimation (tuition, living, transport).
- **Notifications:** deadlines, scholarships, updates; email and in-app; user preferences.
- **i18n:** Arabic and English, RTL where needed; essential offline content (favorites, questionnaire results).
- **Social/mentoring:** optional messaging or forums.
- **Import:** batch CSV/Excel; optional external APIs for official data.
- **Security/privacy:** password reset, optional 2FA, consent, deletion, export.

---

## Non-functional requirements (Chapter 4 — condensed)

- Performance: ~95% of pages in **2–3 seconds** under normal conditions (thesis); SRS adds numeric targets (see below).
- Scalability, availability, backups, recovery.
- Security: regulations, consent, access control.
- Data freshness: sources, last-updated, stale detection.
- Usability and **WCAG 2.1 AA**.
- Maintainability, modularity, automated testing where possible.
- Logging and monitoring.
- Browser and mobile OS compatibility, responsive design.

---

## SRS module summary (Appendix A — Section 3)

- 3.1 Authentication and profile management  
- 3.2 Student aptitude and preference assessment  
- 3.3 Centralized university and program database  
- 3.4 Advanced search and filtering  
- 3.5 Side-by-side comparison  
- 3.6 AI-based recommendation engine (**SVD**)  
- 3.7 AI-powered **RAG** chatbot  
- 3.8 Career insights and financial estimation  
- 3.9 Reviews, ratings, mentoring  
- 3.10 Notifications and academic alerts  

---

## Key SRS functional requirement IDs (for traceability)

### Student profiling (5.1.x)

- Multi-section questionnaire; validation (email format, numeric ranges).
- Errors block submission until fixed.
- On success: save profile as **Complete**; allow **partial save and resume** (REQ-5.1.6).
- Profile data encrypted / privacy-compliant (REQ-5.1.7).

### AI recommendations (5.2.x)

- On **Complete** profile: run analysis with **SVD** (REQ-5.2.1).
- Produce ranked list of **at least five** universities/majors (REQ-5.2.2).
- Show **confidence** per item (REQ-5.2.3).
- Show **text justification** tied to attributes (REQ-5.2.4).
- **Re-run** when profile updates (REQ-5.2.5).
- If no matches: message to broaden/adjust criteria (REQ-5.2.6).

### Search and information (5.3.x)

- Keyword search on name, major, description (REQ-5.3.1).
- Combined filters (REQ-5.3.2).
- Bilingual retrieval without losing search context (REQ-5.3.3).
- Admin updates overwrite record and **audit log** (REQ-5.3.4).
- Detail pages: admissions, facilities, images, language (REQ-5.3.5).

### Comparison (5.4.x)

- **Minimum 2, maximum 3** items; warn on fourth (REQ-5.4.1, REQ-5.4.2).
- Compare table: tuition, duration, location, admission score, etc. (REQ-5.4.3).
- Financial estimation: tuition + estimated living costs (REQ-5.4.4).
- Visual emphasis for quantitative differences (REQ-5.4.5).

### Reviews (5.5.x)

- Star rating (1–5) + text (REQ-5.5.1).
- Profanity/prohibited language → reject + notify (REQ-5.5.2).
- Pending approval + notify admins (REQ-5.5.3).
- On approval: publish + update **mean** aggregate rating (REQ-5.5.4, REQ-5.5.5).

### Notifications (5.6.x)

- **24 hours** before deadline: email users who **favorited** the program (REQ-5.6.1).
- New scholarship: notify matching profiles (REQ-5.6.2).
- Email failure: **log + retry up to three times** (REQ-5.6.3).
- Settings: opt out of non-essential; keep essential deadline alerts (REQ-5.6.4).

### Career insights (5.7.x)

- Program page: “Future Career Prospects”, job titles, salary ranges (REQ-5.7.1, REQ-5.7.2).
- Data from verified external or admin-uploaded sources (REQ-5.7.3).
- If missing: show “Data Currently Unavailable”, not zeros (REQ-5.7.4).

---

## SRS non-functional IDs (Appendix A — Section 6 — condensed)

- **NF-1.x Performance:** search/filter **&lt; 3 s**; recommendations **&lt; 5 s** after submit; **500** concurrent students in peak; progressive media loading.
- **NF-2.x Security:** strong password hashing (e.g. bcrypt/Argon2); RBAC; **HTTPS TLS ≥ 1.2**; SQLi/XSS mitigations; privacy principles.
- **NF-3.x Usability:** intuitive first use; bilingual switch; **WCAG 2.1 AA**; consistent web/mobile layout.
- **NF-4.x Reliability:** **99.9%** availability in critical pre-deadline window; automated backups; admin data validation before publish.
- **NF-5.x Maintainability:** modular architecture; extensible schema; coding standards and API docs.
- **NF-6.x Portability:** latest Chrome, Firefox, Safari, Edge; Android and iOS; responsive layout.

---

## External interfaces (SRS — summary)

- **GUI:** Vue.js, responsive, Arabic/English, RTL, forms, filters, feedback states.
- **Hardware:** standard desktop/mobile I/O; JSON over REST/HTTPS; session cookies/tokens; optional caching.
- **Protocols:** HTTP/HTTPS; optional **WebSockets** for real-time notifications.
- **DB:** RDBMS via ORM; SSL to DB; no direct client SQL.
- **AI module:** student profile vector (JSON) in → ranked recommendations + confidence + justifications out; sync/async; preprocessing and caching.
- **Notifications:** email/SMS gateways, queues, retries, consent.
- **Auth:** OAuth 2.0 / JWT-style tokens, RBAC, token expiry.
- **Data ingestion:** CSV/admin tools; validate against Pathify schema.

---

## Testing (Chapter 7 + Appendix B — summary)

- **Environment:** Windows 10/11, Android 11+, browsers Chrome/Edge/Firefox; staging-like server; relational DB.
- **Levels:** unit, integration, system, UAT, regression.
- **Types:** functional, usability, performance, security, compatibility.
- **Feature test IDs (examples):** FE-01 profiling, FE-02 SVD engine (&lt; 5s), FE-03 search, FE-04 comparison, FE-05 reviews, FE-06 notifications, FE-07 security, FE-08 usability/bilingual.
- **Pass criteria:** P1/P2 bugs resolved; critical paths 100% pass; NF-1.1 search time; UAT score **&gt; 4/5**.
- **Out of scope examples:** third-party SMTP uptime only; legacy IE; raw hardware thermals.

---

## Implementation chapter highlights (thesis)

- Multi-tier architecture; frontend ↔ backend via **REST**.
- Backend: auth, RBAC, CRUD, APIs for search, comparison, recommendations, recommendation logic.
- Frontend: registration/login, questionnaire, search/filter/compare, recommendation UI, API integration.
- AI: questionnaire → **weighted scoring** narrative appears alongside **SVD** in design sections; ranked output + confidence + alternatives.
- Chatbot: RAG over DB for Q&amp;A and guidance.
- DB entities mentioned: Students, Universities, Programs, Reviews, Notifications; normalized with relationships.
- Deployment: responsive web/mobile, SSL, CI/CD, cloud-ready.

---

## Conclusion and future work (thesis)

- Outcomes: clearer decisions, less uncertainty, better alignment with abilities and goals.
- Future: nationwide coverage, richer labor-market analytics, stronger AI, more languages, deeper offline, continuous feedback loops.

---

## Ethical and social themes (Appendix C)

- Privacy, consent, transparency of data use and advisory nature of recommendations.
- Bias mitigation: validated data, balanced criteria, multiple alternatives, not prestige-only.
- Supportive tone; no replacement for human counselors; security and testing for trust.

---

## Known PDF placeholders / inconsistencies

- Some chapters: “Add sections as required” or broken bookmarks.
- Abbreviations list stub; symbols section looks like a generic template.
- SRS header/version uses template placeholders (`«…»`).
- Appendix C “Team Organization” left as instructions, not final narrative.
- **Stack:** thesis specifies **Django + Vue.js**; your repo may differ—track explicitly in implementation.

---

## Related work / ML context (brief)

- Literature emphasizes **collaborative filtering**, **SVD**, **hybrid** (CBF + CF/BPR), **XGBoost** on tabular features, and **deep NCF** for ranking—the project **commits to SVD** for the core engine in-scope, with **RAG** for conversational layer.

---

*Generated as a working memory from the Pathify graduation PDF. Update this file if the spec or implementation diverges.*
