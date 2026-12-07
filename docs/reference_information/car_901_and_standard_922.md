# Canadian Aviation Regulations Part IX (901.67–901.96) and Standard 922 – RPAS Safety Assurance

> **Purpose:** reference text for AI-assisted requirement review of the Flight Control Hardware (FCH). Each provision gives a **Summary** (paraphrase; may omit detail) and the **Original text** (verbatim from the official source). **Where they differ, the original text governs.**

## Sources

| Item | Source | Version / date |
|------|--------|----------------|
| CARs SOR/96-433, sections 901.67–901.96 (Subpart 901, Division V (part) and Division VI) | https://laws-lois.justice.gc.ca/eng/XML/SOR-96-433.xml (HTML: https://laws-lois.justice.gc.ca/eng/regulations/SOR-96-433/FullText.html) | Consolidation 2026-06-18 (current to 2026-06-17); provisions in force 2025-04-01 (SOR/2025-70) |
| Standard 922 – RPAS Safety Assurance | https://tc.canada.ca/en/corporate-services/acts-regulations/list-regulations/canadian-aviation-regulations-sor-96-433/standards/standard-922-rpas-safety-assurance | Page dated 2025-04-01 |

Retrieved 2026-12-06. Guidance on means of compliance: `TC AC_922-001_ISSUE_02.pdf` and `TC AC_901-001.pdf` in this folder. Re-fetch the sources before relying on this copy for regulatory submissions.

## How the pieces fit

1. CAR 901.69 (advanced operations, Division V) and CAR 901.95 (level 1 complex operations, Division VI) forbid the listed operations unless the RPAS **model** has a **declaration** (CAR 901.194) against each applicable **Standard 922** technical requirement.
2. Standard 922.01 **Table 1** states which Standard 922 sections apply to which operation, and whether an Acceptance Letter is required.
3. CAR 901.70 / 901.96 extend this to **modified** systems.

### Operation → CAR → Standard 922 map (summary of 922.01 Table 1)

| CAR ref. | RPA size | Operation | Declare against | Acceptance letter |
|---|---|---|---|---|
| 901.69(a) | Small | VLOS, controlled airspace | 922.04 | No |
| 901.69(b) | Small | VLOS, 5–30 m from uninvolved persons | 922.05 | No |
| 901.69(c) | Small | VLOS, <5 m from uninvolved persons | 922.06 | No |
| 901.69(d) | Small | Sheltered operation, controlled airspace | 922.04 | No |
| 901.69(e) | Medium | VLOS, ≥152.4 m from uninvolved persons | 922.08(1, 2) | No |
| 901.69(f) | Medium | VLOS, 30–152.4 m from uninvolved persons | 922.07 | Yes |
| 901.69(g) | Medium | VLOS, <30 m from uninvolved persons | 922.07 | Yes |
| 901.69(h) | Medium | VLOS, controlled airspace | 922.04, 922.08(1, 2) | No |
| 901.87(a) | Small | BVLOS, uncontrolled airspace, ≥1 km from populated area | 922.08(1, 2), 922.09, 922.10*, 922.11 | No |
| 901.87(a) | Medium | BVLOS, uncontrolled airspace, ≥1 km from populated area | 922.08(3–6), 922.09, 922.10*, 922.11 | No |
| 901.87(b) | Small | BVLOS, uncontrolled airspace, sparsely populated area or <1 km from populated area | 922.07, 922.09, 922.10*, 922.11, 922.12 | Yes |

\* 922.10 declaration not required in atypical airspace (AC 903-001) or when operating per Standard 923 with a visual observer (CAR 901.95(2)).

---

## Part 1 – Canadian Aviation Regulations (SOR/96-433), Part IX, sections 901.67 to 901.96

### Subpart 1 — Small Remotely Piloted Aircraft and Medium Remotely Piloted Aircraft

#### Division V — Advanced Operations (extract: 901.67–901.75)


##### CAR 901.67 — Examination Rules

**Summary:** Cheating on an examination taken under Division V is prohibited (copying/removing exam text, giving or accepting help unless authorised, or sitting the exam for someone else – the acts listed in 901.58(a)–(c)). Pilot-certification rule; no hardware impact.

**Original text:**

**901.67** No person shall commit an act referred to in paragraphs 901.58(a) to (c) in respect of an examination taken under this Division.

*Historical note: SOR/2019-11, s. 23; SOR/2025-70, s. 88(F)*

##### CAR 901.68 — Retaking of an Examination or Flight Review

**Summary:** A person who fails an exam or flight review under Division V must wait 24 hours before retaking it. Pilot-certification rule; no hardware impact.

**Original text:**

**901.68** No person who fails an examination or a flight review taken under this Division shall retake the examination or flight review for a period of 24 hours after the examination or review.

*Historical note: SOR/2019-11, s. 23; SOR/2025-70, s. 89*

##### CAR 901.69 — Declaration — Permitted Operations

**Summary:** **Key section.** An advanced-operations pilot may conduct the eight listed operations (a)–(h) only if a declaration under 901.194 has been made to the Minister for that RPAS *model* against **each applicable Standard 922 technical requirement**. (a) small RPA VLOS in controlled airspace; (b) small VLOS 5–30 m from uninvolved persons; (c) small VLOS <5 m from uninvolved persons; (d) small RPA sheltered operation in controlled airspace; (e) medium RPA VLOS ≥152.4 m (500 ft) from uninvolved persons; (f) medium VLOS 30–152.4 m; (g) medium VLOS <30 m; (h) medium RPA VLOS in controlled airspace. Mapping to Standard 922 sections is in 922.01 Table 1.

**Original text:**

**901.69**

No pilot shall operate a remotely piloted aircraft system under this Division to conduct any of the following operations unless a declaration to the Minister has been made in accordance with section 901.194 in respect of that model of system and in respect of each of the technical requirements set out in Standard 922 that is applicable to the operation:

- (a) the VLOS operation of a small remotely piloted aircraft in controlled airspace;
- (b) the VLOS operation of a small remotely piloted aircraft at a distance of less than 100 feet (30 m) but not less than 16.4 feet (5 m), measured horizontally and at any altitude, from any person not involved in the operation;
- (c) the VLOS operation of a small remotely piloted aircraft at a distance of less than 16.4 feet (5 m), measured horizontally and at any altitude, from any person not involved in the operation;
- (d) the operation of a small remotely piloted aircraft to conduct a sheltered operation in controlled airspace;
- (e) the VLOS operation of a medium remotely piloted aircraft at a distance of 500 feet (152.4 m) or more, measured horizontally and at any altitude, from any person not involved in the operation;
- (f) the VLOS operation of a medium remotely piloted aircraft at a distance of less than 500 feet (152.4 m) but not less than 100 feet (30 m), measured horizontally and at any altitude, from any person not involved in the operation;
- (g) the VLOS operation of a medium remotely piloted aircraft at a distance of less than 100 feet (30 m), measured horizontally and at any altitude, from any person not involved in the operation; or
- (h) the VLOS operation of a medium remotely piloted aircraft in controlled airspace.

*Historical note: SOR/2019-11, s. 23; SOR/2025-70, s. 89*

##### CAR 901.70 — Operation of a Modified Remotely Piloted Aircraft System

**Summary:** If the RPAS has been modified in any way, the pilot must (1) be able to demonstrate to the Minister that it still meets the applicable Standard 922 requirements and, where applicable, that the modification followed the manufacturer's instructions for the part/equipment used. (2) For operations 901.69(f) or (g) (medium RPA close to people) the modification must in addition follow the instructions of the declarant. => Design implication: the declarant must be able to specify what modifications are permitted; configurable elements are in scope of the declaration.

**Original text:**

**901.70**

- (1) No pilot shall conduct any of the operations described in section 901.69 using a remotely piloted aircraft system that has been modified in any way unless
  - (a) the pilot is able to demonstrate to the Minister that, despite the modification, the system continues to meet the technical requirements set out in Standard 922 that are applicable to the operation; and
  - (b) if applicable, the modification was performed in accordance with the instructions of the manufacturer of the part or equipment used to modify the system.
- (2) No pilot shall conduct an operation described in paragraph 901.69(f) or (g) using a remotely piloted aircraft system that has been modified in any way unless the modification was performed in accordance with the instructions of the person who has made a declaration referred to in 901.194 in respect of that model of system.

*Historical note: SOR/2019-11, s. 23; SOR/2025-70, s. 90*

##### CAR 901.71 — Operations in Controlled Airspace

**Summary:** Operating in controlled airspace needs an ATS-provider authorisation (and, on request, supplied information: date/time/duration; aircraft category, registration, physical characteristics; operating-area boundaries; pilot name/contact/certificate number; lost command-and-control-link procedures and flight profiles; emergency procedures; the process and time required to terminate the operation; other ATS-required info). (2) Authorisation may permit altitudes above the 901.25 limit. (3) The authorisation must be easily accessible to the pilot during the operation. Relevant to FCH for lost-link behaviour, termination means and position/altitude reporting (see 922.04, 922.09).

**Original text:**

**901.71**

- (1) No pilot shall operate a remotely piloted aircraft in controlled airspace under this Division unless an authorization has been issued by the provider of air traffic services in the area of operation and, if requested, the following information has been provided to that provider:
  - (a) the date, time and duration of the operation;
  - (b) the category, registration number and physical characteristics of the aircraft;
  - (c) the vertical and horizontal boundaries of the area of operation;
  - (d) [Repealed, SOR/2025-70, s. 91]
  - (e) [Repealed, SOR/2025-70, s. 91]
  - (f) [Repealed, SOR/2025-70, s. 91]
  - (g) the name, contact information and pilot certificate number of any pilot of the aircraft;
  - (h) the procedures and flight profiles to be followed in the case of a lost command and control link;
  - (i) the procedures to be followed in emergency situations;
  - (j) the process and the time required to terminate the operation; and
  - (k) any other information required by the provider of air traffic services that is necessary for the provision of air traffic management.
- (2) Despite section 901.25, a pilot may operate a remotely piloted aircraft in controlled airspace under this Division at an altitude above those referred to in that section if an authorization to that effect has been issued by the provider of air traffic services in the area of operation.
- (3) No pilot shall operate a remotely piloted aircraft in controlled airspace under this Division unless the authorization referred to in subsection (1) is easily accessible to the pilot during the operation.

*Historical note: SOR/2019-11, s. 23; SOR/2025-70, s. 91*

##### CAR 901.72 — Compliance with Air Traffic Control Instructions

**Summary:** The pilot must comply with all ATC instructions directed at them when operating in controlled airspace.

**Original text:**

**901.72** The pilot of a remotely piloted aircraft operating in controlled airspace under this Division shall comply with all of the air traffic control instructions directed at the pilot.

*Historical note: SOR/2019-11, s. 23*

##### CAR 901.73 — Operations at or in the Vicinity of an Airport or Heliport — Established Procedure

**Summary:** No operation within 3 NM of an airport centre or 1 NM of a heliport centre unless done per the established procedure for that airport/heliport.

**Original text:**

**901.73** No pilot shall operate a remotely piloted aircraft system under this Division if the remotely piloted aircraft is at a distance of less than three nautical miles from the centre of an airport or less than one nautical mile from the centre of a heliport unless the operation is conducted in accordance with the established procedure with respect to the safe use of remotely piloted aircraft systems that is applicable to that airport or heliport.

*Historical note: SOR/2019-11, s. 23; SOR/2025-70, s. 92*

##### CAR 901.74 — Extended VLOS Operations and Sheltered Operations

**Summary:** Extended VLOS and sheltered operations: (1)(a) pilot and control station at the take-off/launch/landing/recovery site during those activities; (b) RPA never more than 2 NM from the pilot, control station and visual observer; (c) at least 30 m (100 ft) horizontally from uninvolved persons. (2) For extended VLOS a visual observer must keep unaided visual contact with the airspace sufficient to detect conflicting traffic/hazards and act to avoid them.

**Original text:**

**901.74**

- (1) No pilot shall operate a remotely piloted aircraft system under this Division to conduct an extended VLOS operation or a sheltered operation unless
  - (a) the pilot and control station are located at the site set aside for take-off, launch, landing or recovery at the time of those activities;
  - (b) the remotely piloted aircraft is at a distance of not more than two nautical miles from the pilot, the control station and the visual observer at any time during the flight; and
  - (c) the operation is conducted at a distance of at least 100 feet (30 m), measured horizontally and at any altitude, from any person not involved in the operation.
- (2) No pilot shall operate a remotely piloted aircraft system under this Division to conduct an extended VLOS operation unless a visual observer maintains unaided visual contact with the airspace in which the remotely piloted aircraft is operating in a manner sufficient to detect conflicting air traffic and other hazards and take action to avoid them.

*Historical note: SOR/2025-70, s. 93*

##### CAR 901.75 — Visual Observers

**Summary:** Visual observer qualifications for extended VLOS: hold a basic (901.55), advanced (901.64) or level 1 complex (901.90) pilot certificate; keep unaided visual contact with the airspace; stay within 2 NM of the RPA.

**Original text:**

**901.75**

No visual observer shall perform visual observer duties with respect to an extended VLOS operation under this Division unless they

- (a) hold
  - (i) a pilot certificate — small remotely piloted aircraft (VLOS) — basic operations issued under section 901.55,
  - (ii) a pilot certificate — remotely piloted aircraft — advanced operations issued under section 901.64, or
  - (iii) a pilot certificate — remotely piloted aircraft — level 1 complex operations issued under section 901.90;
- (b) maintain unaided visual contact with the airspace in which the remotely piloted aircraft is operating in a manner sufficient to detect conflicting air traffic and other hazards and take action to avoid them; and
- (c) remain at a distance of not more than two nautical miles from the remotely piloted aircraft at all times during the flight.

*Historical note: SOR/2025-70, s. 93*

*Original: [**901.76** to **901.86** reserved]*

- **901.76** — [Repealed, SOR/2025-70, s. 94]
- **901.77** — [Repealed, SOR/2025-70, s. 94]
- **901.78** — [Repealed, SOR/2025-70, s. 94]
- **901.79** — [Repealed, SOR/2025-70, s. 94]
- **901.82** — [Repealed, SOR/2025-70, s. 94]
- **901.83** — [Repealed, SOR/2025-70, s. 94]
- **901.84** — [Repealed, SOR/2025-70, s. 94]
- **901.85** — [Repealed, SOR/2025-70, s. 94]
- **901.86** — [Repealed, SOR/2025-70, s. 94]

#### Division VI — Level 1 Complex Operations


##### CAR 901.87 — Application

**Summary:** **Scope of Division VI (Level 1 Complex Operations).** (a) small or medium RPA, BVLOS, uncontrolled airspace, ≥1 km from a populated area; (b) small RPA, BVLOS, uncontrolled airspace, over a sparsely populated area or <1 km from a populated area. ("Populated area" = more than 5 people per km², per CARs definition.)

**Original text:**

**901.87**

This Division applies in respect of the following operations of a remotely piloted aircraft system:

- (a) the operation of a small remotely piloted aircraft or a medium remotely piloted aircraft to conduct a BVLOS operation in uncontrolled airspace and at a distance of not less than 1 km from a populated area; and
- (b) the operation of a small remotely piloted aircraft to conduct a BVLOS operation in uncontrolled airspace over a sparsely populated area or at a distance of less than 1 km from a populated area.

*Historical note: SOR/2019-11, s. 23; SOR/2025-70, s. 94*

##### CAR 901.88 — Requirement for RPAS Operator Certificate

**Summary:** Operations under Division VI must be conducted by (or for) an RPAS operator and comply with the conditions of its RPAS operator certificate.

**Original text:**

**901.88**

No person shall operate a remotely piloted aircraft system under this Division unless the person

- (a) is an RPAS operator or an employee, an agent or mandatary or a representative of an RPAS operator; and
- (b) complies with the conditions in the RPAS operator certificate issued to the RPAS operator.

*Historical note: SOR/2025-70, s. 94*

##### CAR 901.89 — Pilot Requirements

**Summary:** Pilot must be ≥18 and hold a level 1 complex operations pilot certificate (901.90); exception for supervised training under a qualified person ≥18.

**Original text:**

**901.89**

- (1) Subject to subsection (2), no person shall operate a remotely piloted aircraft system under this Division unless the person
  - (a) is at least 18 years of age; and
  - (b) holds a pilot certificate — remotely piloted aircraft — level 1 complex operations issued under section 901.90.
- (2) Subsection (1) does not apply if the operation of the remotely piloted aircraft system is for the purpose of training and is conducted under the direct supervision of a person who is 18 years of age or older and who is permitted to operate a remotely piloted aircraft system under this Division.

*Historical note: SOR/2025-70, s. 94*

##### CAR 901.90 — Issuance of Pilot Certificate — Remotely Piloted Aircraft — Level 1 Complex Operations

**Summary:** Conditions for issuing the level 1 complex pilot certificate: ≥18; passed the Advanced Operations exam (TP 15263); 20 h ground school from a 901.182 training provider (TP 15530 subjects); passed the Level 1 Complex exam (TP 15530) after the ground school; flight review within the previous 12 months per 921.07 by a qualified reviewer (901.175(2)).

**Original text:**

**901.90**

The Minister shall, on receipt of an application, issue a pilot certificate — remotely piloted aircraft — level 1 complex operations if the applicant demonstrates to the Minister that the applicant

- (a) is at least 18 years of age;
- (b) has successfully completed the examination “Remotely Piloted Aircraft Systems — Advanced Operations” in accordance with the document entitled Knowledge Requirements for Pilots of Remotely Piloted Aircraft Systems, 250 g up to and including 150 kg, Basic and Advanced Operations, TP 15263, published by the Minister;
- (c) has completed 20 hours of RPAS ground school instruction delivered by a training provider referred to in section 901.182 and covering the subjects set out in the document entitled Knowledge Requirements for Pilots of Remotely Piloted Aircraft Systems — Level 1 Complex Operations, TP 15530, published by the Minister;
- (d) has, after completion of the instruction referred to in paragraph (c), successfully completed the examination “Remotely Piloted Aircraft Systems — Level 1 Complex Operations” in accordance with the document entitled Knowledge Requirements for Pilots of Remotely Piloted Aircraft Systems — Level 1 Complex Operations, TP 15530, published by the Minister; and
- (e) has, within 12 months before the date of application, successfully completed a flight review in accordance with section 921.07 of Standard 921 — Remotely Piloted Aircraft conducted by a person qualified to act as a flight reviewer under subsection 901.175(2).

*Historical note: SOR/2025-70, s. 94*

##### CAR 901.91 — Recency Requirements

**Summary:** Recency: within the preceding 24 months the pilot must have been issued the certificate, or passed one of the specified exams, flight reviews, or recurrent training (921.04).

**Original text:**

**901.91**

No holder of a pilot certificate — remotely piloted aircraft — level 1 complex operations shall operate a remotely piloted aircraft system under this Division unless the holder has, within the 24 months preceding the flight,

- (a) been issued a pilot certificate — remotely piloted aircraft — level 1 complex operations under section 901.90; or
- (b) successfully completed
  - (i) any of the examinations referred to in paragraph 901.55(b), 901.64(b) or 901.90(d),
  - (ii) any of the flight reviews referred to in paragraph 901.64(c) or 901.90(e), or
  - (iii) any of the recurrent training activities set out in section 921.04 of Standard 921 — Remotely Piloted Aircraft.

*Historical note: SOR/2025-70, s. 94*

##### CAR 901.92 — Access to Certificate and Proof

**Summary:** Certificate and proof of recency must be easily accessible during the operation.

**Original text:**

**901.92**

No pilot shall operate a remotely piloted aircraft system under this Division unless the following are easily accessible during the operation:

- (a) the pilot certificate — remotely piloted aircraft — level 1 complex operations issued under section 901.90; and
- (b) documentation demonstrating that the pilot meets the recency requirements set out in section 901.91.

*Historical note: SOR/2025-70, s. 94*

##### CAR 901.93 — Examination Rules

**Summary:** Exam cheating prohibited – same as 901.67 for Division VI exams.

**Original text:**

**901.93** No person shall commit an act referred to in paragraphs 901.58(a) to (c) in respect of an examination taken under this Division.

*Historical note: SOR/2025-70, s. 94*

##### CAR 901.94 — Retaking of an Examination or Flight Review

**Summary:** 24-hour wait before retaking a failed exam or flight review – same as 901.68 for Division VI.

**Original text:**

**901.94** No person who fails an examination or a flight review taken under this Division shall retake the examination or flight review for a period of 24 hours after the examination or review.

*Historical note: SOR/2025-70, s. 94*

##### CAR 901.95 — Declaration — Permitted Operations

**Summary:** **Key section.** (1) Division VI operations require a declaration under 901.194 for that RPAS model against every applicable Standard 922 technical requirement. (2) Exception: the 922.10 (detect-and-avoid) declaration is not needed if a visual observer maintains unaided visual contact with the airspace (to detect traffic/hazards and act) and the operation follows Standard 923 – Vision-Based Detect and Avoid.

**Original text:**

**901.95**

- (1) No pilot shall operate a remotely piloted aircraft system under this Division unless a declaration to the Minister has been made in accordance with section 901.194 in respect of that model of system and in respect of each of the technical requirements set out in Standard 922 that is applicable to the operation.
- (2) Despite subsection (1), a pilot may operate a remotely piloted aircraft system under this Division without a declaration having been made in respect of the technical requirements set out in section 922.10 of Standard 922 if a visual observer maintains unaided visual contact with the airspace in which the remotely piloted aircraft is operating in a manner sufficient to detect conflicting air traffic and other hazards and take action to avoid them and the operation is conducted in accordance with the Standard 923 — Vision-Based Detect and Avoid.

*Historical note: SOR/2025-70, s. 94*

##### CAR 901.96 — Operation of a Modified Remotely Piloted Aircraft System

**Summary:** Modified RPAS in Division VI: (1) the pilot must be able to demonstrate to the Minister the system still meets the applicable Standard 922 requirements, and modifications must follow the manufacturer's instructions where applicable. (2) For 901.87(b) operations (small RPA, BVLOS over sparsely populated area / <1 km from populated area) the modification must also follow the declarant's instructions.

**Original text:**

**901.96**

- (1) No pilot shall operate a remotely piloted aircraft system under this Division if the system has been modified in any way unless
  - (a) the pilot is able to demonstrate to the Minister that, despite the modification, the system continues to meet the technical requirements set out in Standard 922 that are applicable to the operation; and
  - (b) if applicable, the modification was performed in accordance with the instructions of the manufacturer of the part or equipment used to modify the system.
- (2) No pilot shall conduct an operation described in paragraph 901.87(b) using a remotely piloted aircraft system that has been modified in any way unless the modification was performed in accordance with the instructions of the person who has made a declaration referred to in section 901.194 in respect of that model of system.

*Historical note: SOR/2025-70, s. 94*

---

## Part 2 – Standard 922: RPAS Safety Assurance

Standard 922 describes the technical requirements a declarant (CAR 901.194) must meet for the RPAS model. Division I = General (922.01); Division II = Technical Requirements (922.02–922.12).


### Standard 922.01 Application

**Summary:** Standard 922 applies to persons making a declaration under CAR 901.194. The declarant must keep records of verification results and reports (CAR 901.201). An RPAS without a declaration cannot be used for operations in CAR 901.69 (and Division VI). **Table 1** maps each CAR operation to the Standard 922 sections that must be declared and whether an Acceptance Letter is needed (Yes for 901.69(f), (g) and 901.87(b)). Terms have CARs meanings.

**Original text:**

This standard applies to persons making declarations referred to in section 901.194 of the Canadian Aviation Regulations (CARs).

This standard describes the technical requirements that persons making a declaration are required to meet in accordance with section 901.194 of the CARs. Under section 901.201 of the CARs, the person making the declaration is required to retain a current record of the results of, and the reports related to, the verifications that they have undertaken to ensure that the model of the system meets the applicable technical requirements. An RPAS for which no declaration has been made cannot be used to conduct operations referred to in section 901.69 and 901.97 of the CARs. For an RPAS to be eligible to conduct these operations, declarations must be made, and acceptance letter requirements must be satisfied as listed in Table 1 below.

**TABLE 1 – Declaration and Acceptance Letter Requirements by Operation**

| CAR Reference | RPAS size Classification | Operational Description | Standards Requiring Declaration | Acceptance Letter Requirement |
|---|---|---|---|---|
| 901.69 (a) | Small | VLOS operation in controlled airspace | 922.04 | No |
| 901.69 (b) | Small | VLOS operation at a distance of less than 100ft (30m), but more than 16.ft (5m) from any person not involved in the operation | 922.05 | No |
| 901.69 (c) | Small | VLOS operation at a distance of less than 16.4ft (5m) from any person not involved in the operation | 922.06 | No |
| 901.69 (d) | Small | Sheltered Operation in Controlled Airspace | 922.04 | No |
| 901.69 (e) | Medium | VLOS operation at a distance of more than 500ft (152.4m) from any person not involved in the operation. | 922.08 (1, 2) | No |
| 901.69 (f) | Medium | VLOS operation at a distance of less than 500ft (152.4m) but more than 100ft (30m) from any person not involved in the operation | 922.07 | Yes |
| 901.69(g) | Medium | VLOS operation at a distance of less than 100ft (30m) from any person not involved in the operation. | 922.07 | Yes |
| 901.69 (h) | Medium | VLOS operation in controlled airspace. | 922.04,<br> 922.08 (1, 2) | No |
| 901.87(a) | Small | BVLOS operation in uncontrolled airspace and at a distance of not less than 1km from a populated area | 922.08 (1, 2),<br> 922.09,<br> 922.10*,<br> 922.11, | No |
| 901.87(a) | Medium | BVLOS operation in uncontrolled airspace and at a distance of not less than 1km from a populated area | 922.08 (3, 4, 5, 6),<br> 922.09,<br> 922.10*,<br> 922.11, | No |
| 901.87(b) | Small | BVLOS operation in uncontrolled airspace and over a sparsely populated area, or at a distance of less than 1km from a populated area. | 922.07,<br> 922.09,<br> 922.10*,<br> 922.11,<br> 922.12 | Yes |

* When an operation is performed in atypical airspace as defined in AC903-001, or if an operation is performed in accordance with Standard 923 – Vision Based DAA (as per CAR 901.97(2)), then a declaration against standard 922.10 is not required.


#### Definitions

The words and expressions used in these standards have the same meaning as in the CARs.


### Division II – Technical Requirements


### Standard 922.02 Basic Operations

**Summary:** Reserved (no requirements).

**Original text:**

[Reserved]


### Standard 922.03 Operations over Critical Infrastructure

**Summary:** Reserved (no requirements).

**Original text:**

[Reserved]


### Standard 922.04 Operations in Controlled Airspace

**Summary:** Controlled airspace (901.69(a), (d), (h) via Table 1). The RPAS must indicate to the pilot: (1) lateral position with accuracy of at least ±10 m; (2) altitude with accuracy of at least ±16 m, while in controlled airspace. Purpose: reliable position/altitude reports to ATC.

**Original text:**

Information Note: These technical requirements are applicable to RPAS declarations for operations referred to in section 901.69 (a) and (d) of the CARs.

Information Note: The required accuracy for operations within controlled airspace is identified for purposes of communications with other users of the airspace (e.g., control tower) to provide a minimum confidence related to the altitude and position reports from an RPAS pilot.


#### Required Accuracy

- 1. The remotely piloted aircraft system must indicate the lateral position of the remotely piloted aircraft to the pilot with an accuracy of at least +/- 10 m while operating within the controlled airspace.
- 2. The remotely piloted aircraft system must indicate the altitude of the remotely piloted aircraft to the pilot with an accuracy of at least +/- 16 m while operating within the controlled airspace.


### Standard 922.05 Operations near People

**Summary:** Operations near people, 5–30 m (901.69(b), small RPA). (1) Any single failure that may cause severe injury to a person on the ground within 30 m of the RPA must be shown to be remote. (2) Systems/controls/monitoring/warnings must minimise pilot errors that could create additional hazards. Note: RPAS functions essential to continued safe flight and landing (incl. control station, C2 links) are part of the RPAS for establishing limitations.

**Original text:**

Information Note: These technical requirements are applicable to RPAS declarations for operations referred to in section 901.69 (b) of the CARs.

Information Note: Where any function of an RPAS is essential to, or can affect, continued safe flight and landing of the Remotely Piloted Aircraft (RPA), that function, and the equipment performing the function, including the RPA control station, the command-and-control links and any other system elements that may be required during flight operation, will be considered as part of the RPAS for the purposes of establishing RPA limitations.


#### Protections against Injury to Persons on the Ground

- 1. The occurrence of any single failure of the RPAS which may result in a severe injury to a person on the ground within 30 m of the RPA in operation must be shown to be remote.


#### Warning and Alerts

- 2. Systems, controls, and associated monitoring and warning means must be designed to minimize RPAS pilot errors that could create additional hazards.


### Standard 922.06 Operations over People

**Summary:** Operations over people, <5 m (901.69(c), small RPA). (1) No single failure may cause severe injury to a person within 5 m horizontally. (2) Any combination of failures that may cause such injury must be shown to be remote. (3) Controls/monitoring/warnings must minimise pilot errors creating additional hazards.

**Original text:**

Information Note: These technical requirements are applicable to RPAS declarations for operations referred to in section 901.69 (c) of the CARs.

Information Note: Where any function of an RPAS is essential to, or can affect, continued safe flight and landing of the RPA, that function, and the equipment performing the function, including the RPA control station, the command-and-control links and any other system elements that may be required during flight operation, will be considered as part of the RPAS for the purposes of establishing RPA limitations.


#### Protections against Injury to Persons on the Ground

- 1. No single failure of the RPAS may result in a severe injury to a person on the ground within 5 m horizontal of the RPA in operation.
- 2. The occurrence of any combination of failures of the RPAS which may result in a severe injury to a person on the ground within 5 m horizontal of the RPA in operation must be shown to be remote.


#### Warning and Alerts

- 3. Systems, controls, and associated monitoring and warning means must be designed to minimize RPAS pilot errors that could create additional hazards.


### Standard 922.07 Safety and Reliability

**Summary:** Safety and reliability (medium RPA close to people, 901.69(f)/(g); small BVLOS 901.87(b)). (1) RPAS incl. configurable elements must meet the reliability targets of the 922.07 Table by max RPA kinetic energy; catastrophic failure conditions extremely improbable and not caused by a single failure; probability of a failure condition resulting in severe injury to uninvolved persons shown extremely remote. (2) RPA structures/components must allow safe operation over the whole applicant-defined envelope. (3) Crew alerting for unsafe conditions must enable the crew to minimise the hazard and be designed to minimise pilot errors. (4) Non-safety-critical systems, equipment and payload must not adversely affect safety-critical systems. Table: failure-probability objectives per failure-condition class and RPA kinetic energy (reconstructed below; per-hour/per-flight-hour basis is not stated in the source).

**Original text:**

- 1. The RPAS, including any configurable elements, when considered separately and in relation to other systems, must be designed and installed such that:
  - a. The RPAS when considering operational limitations, meets the reliability targets outlined in Table 1 based on the maximum kinetic energy that can be achieved by the RPA;
  - b. Catastrophic failure conditions are shown to be extremely improbable and do not result from a single failure; and,
  - c. The probability of a failure condition resulting in a severe injury to persons not involved in the operation is shown to be extremely remote.
- 2. RPA structures and components shall be designed such that they allow for safe operation of the RPA throughout the entire operational envelope defined by the applicant.
- 3. Systems, controls, and associated monitoring and warning means used to alert the crew of unsafe system operating conditions must:
  - a. Enable the remote crew to take action to minimize any hazard resulting from the unsafe condition; and,
  - b. Be designed to minimize RPAS pilot errors that could create additional hazards.
- 4. Non-safety critical systems, equipment, and payload shall not adversely affect any safety critical system.

**Table 1 (922.07 – reconstructed from the source table; original header uses row/column spans)**

| Classification | Reliability objective | P(x), RPA KE < 700 J | P(x), RPA KE < 34 kJ | P(x), RPA KE < 1084 kJ |
|---|---|---|---|---|
| Catastrophic | Extremely Improbable | 10^-4 | 10^-5 | 10^-6 |
| Hazardous | Extremely Remote | 10^-3 | 10^-4 | 10^-5 |
| Major | Remote | 10^-2 | 10^-3 | 10^-4 |
| Minor | Probable | 10^-2 | 10^-2 | 10^-3 |
| No safety effect | No requirements | No requirements | No requirements | No requirements |


### Standard 922.08 Containment

**Summary:** Containment (operational volume). Low robustness (items 1–2; used for small RPA BVLOS and medium VLOS ≥152.4 m): no single failure may cause the RPA to leave the operational volume; failures of systems needed for this must be annunciated to the operator. High robustness (items 3–6; medium RPA BVLOS): same single-failure rule; combinations of failures causing excursion shown extremely remote (Hazardous); related failures annunciated; software and airborne electronic hardware whose development errors could cause excursion must be developed to an industry standard/methodology recognised by TCCA (e.g. DO-178C/DO-254 class assurance – the source does not name one).

**Original text:**

#### Low Robustness Containment Requirements

- 1. No single failure of the RPAS shall result in operation outside of the operational volume.
- 2. Any failure of a system whose operation is required to meet (1) shall be annunciated to the operator.


#### High Robustness Containment Requirement

- 3. No single failure of the RPAS shall result in operation outside of the operational volume.
- 4. The probability that the RPA leaves the operational volume due to any combination of failures of the RPAS shall be shown to be extremely remote (Hazardous).
- 5. Any failure of a system whose operation is required to meet (3) and (4) shall be annunciated to the operator.
- 6. Software and Airborne Electronic Hardware whose development errors could lead to operation outside of the operational volume shall be developed to an industry standard or methodology recognized by TCCA.


### Standard 922.09 Command and Control Link Reliability and Lost Link Behaviour

**Summary:** C2 link reliability and lost-link behaviour (all BVLOS ops). (1)(a) any combination of failures that may result in loss of control of the RPA at any point in flight must be shown to be remote or less; (1)(b) if positive control is lost the RPA must behave predictably and consistently, in a way that helps pilots minimise the hazard.

**Original text:**

- 1. The RPAS must be designed such that:
  - a. the probability of occurrence of any combination of failures which may result in a loss of control of the RPA at any point in flight is shown to be remote or less.
  - b. the RPA behaves predictably and consistently if positive control is lost and in a manner that assists pilots in minimizing the probability the RPA will create a hazard.


### Standard 922.10 Detect, Alert, and Avoid Systems

**Summary:** Detect, alert and avoid (BVLOS; not needed in atypical airspace per AC 903-001 or when operating under Standard 923 per CAR 901.95(2)). (1) Annunciated loss of DAA function shown remote. (2) Un-annunciated loss or hazardously misleading guidance shown extremely remote. (3) Means to detect and avoid occupied traffic must meet the system risk ratios in the table (ARC-c ≤0.33 below 400 ft AGL in Class F advisory airspace and in Class G beneath controlled airspace starting ≤1500 ft AGL; ARC-b ≤0.66 below 400 ft AGL in Class G >5 NM from any airport/heliport/aerodrome in CFS/WAS).

**Original text:**

- 1. Annunciated loss of function of the detect and avoid system shall be shown to be remote.
- 2. Un-annunciated loss of function or hazardously misleading guidance from the detect and avoid system shall be shown to be extremely remote.
- 3. The means to detect conflicting occupied air traffic and take action to avoid them must be shown to meet the following system risk ratios.

| Airspace Description | Air Risk Class | Required System Risk Ratio |
|---|---|---|
| Below 400ft AGL within class F Advisory Airspace. | ARC-c | <=0.33 |
| Below 400ft AGL within Class G airspace and beneath controlled airspace that starts at 1500ft AGL or lower. | ARC-c | <=0.33 |
| Below 400ft AGL, within Class G Airspace and greater than 5nm from any airport, heliport or aerodrome published in the CFS/WAS. | ARC-b | <=0.66 |

When an operation is performed in atypical airspace as defined in AC903-001, or if an operation is performed in accordance with Standard 923 – Vision Based DAA (as per CAR 901.97(2)), then a declaration against standard 922.10 is not required.


### Standard 922.11 Control Station Design

**Summary:** Control station design (all BVLOS ops). Crew systems/equipment must let trained crew safely do all intended tasks in all intended environments: (1) controls and information for all tasks; (2) clear, unambiguous, appropriately precise, accessible, usable at the urgency/frequency/duration of tasks, and give awareness of effects of crew actions; (3) predictable, unambiguous behaviour enabling appropriate crew intervention; (4) to the extent practicable, means to manage reasonably expected crew errors (excluding manual-control skill errors, malicious acts, reckless acts, violence/duress).

**Original text:**

This section applies to systems and equipment intended for crew members' use in operating the RPAS. These systems and equipment, individually and in combination with other such systems and equipment, shall be designed so that qualified crew members trained in their use can safely perform all the tasks associated with the systems' and equipment's intended functions in all intended operational environments. Equipment and systems used by crew members to safely operate the RPAS must meet the following requirements:

- 1. Controls must be provided to allow accomplishment of all the tasks required to safely perform the equipment's intended function, and information must be provided to the crew that is necessary to accomplish the defined tasks.
- 2. Controls and information intended for the crew's use must:
  - a. Be provided in a clear and unambiguous manner at a resolution and precision appropriate to the task;
  - b. Be accessible and usable by the crew in a manner consistent with the urgency, frequency, and duration of their tasks; and,
  - c. Enable crew awareness, if awareness is required for safe operation, of the effects on the remotely piloted aircraft or systems resulting from crew actions.
- 3. Operationally relevant behavior of the equipment must be:
  - a. Predictable and unambiguous; and
  - b. Designed to enable the crew to intervene in a manner appropriate to the task.
- 4. To the extent practicable, equipment must incorporate means to enable the crew to manage errors resulting from the kinds of crew interactions with the equipment that can be reasonably expected in service. This paragraph does not apply to any of the following:
  - a. Skill-related errors associated with manual control of the RPA;
  - b. Errors that result from decisions, actions, or omissions committed with malicious intent;
  - c. Errors arising from a crew member's reckless decisions, actions, or omissions reflecting a substantial disregard for safety; and,
  - d. Errors resulting from acts or threats of violence, including actions taken under duress.


### Standard 922.12 Demonstrated Environmental Envelope

**Summary:** Demonstrated environmental envelope (small RPA BVLOS, 901.87(b)). (1) The RPAS must have an environmental envelope in which it safely operates, demonstrated by ground and flight test. (2) Test points must at minimum: (a) cover all configurations and flight phases, incl. acceptable failures/degradation and environmental factors specific to the ConOps; (b) cover operationally safe ranges for meteorological conditions, other external factors, EMI and HIRF, and external factors (g-loading, attitudes, crosswind, night, latitude, urban airflow, proximity to inspection items/infrastructure); (c) account for inadvertent exceedance before detection/correction where the limit cannot be prevented; (d) include safety-related storage and transport limits.

**Original text:**

- 1. The RPAS shall have an environmental envelope under which the RPAS can safely operate and that has been demonstrated by ground and flight testing.
- 2. Demonstration test points shall include, at a minimum, coverage of the following aspects of the environmental envelope:
  - a. account for all configurations and for all phases of flight of the RPAS, including acceptable failures or degradation of components and systems and any environmental factors specific to the concept of operation(s)
  - b. include the operationally safe range for:
    - (i) meteorological conditions
    - (ii) any other external factors specific to the concept of operations that may adversely affect safety of the operation.
    - (iii) EMI and HIRF.
    - (iv) external factors that may adversely affect safety such as g-loading, aircraft attitudes, crosswind, night, operating latitude, urban airflow, proximity to items of inspection or to infrastructure.
  - c. account for inadvertent exceedance of the demonstrated environmental envelope before detection can be realized and corrected and where the limiting condition cannot be prevented.
  - d. any safety related limitations for storage and transportation.


### FCH relevance (candidate applicability – for the requirement reviewer to confirm)

| Standard 922 item | Aspect | Typical FCH touch-point |
|---|---|---|
| 922.04(1)–(2) | Position ±10 m / altitude ±16 m accuracy indicated to pilot | Navigation/state-estimation data to the pilot, if FCH provides it |
| 922.05(1), 922.06(1)–(2) | Single/combined failure → severe injury, near people | Flight-control failure modes, redundancy, FMEA/FTA |
| 922.07(1)–(4) | Reliability targets by kinetic energy; no single catastrophic failure; non-critical isolation | Reliability allocation, partitioning of non-safety-critical functions |
| 922.08 | Containment; annunciation; software/AEH development assurance | Geofence/containment function, fault annunciation, DAL/assurance standard |
| 922.09 | Loss-of-control probability; predictable lost-link behaviour | Lost-link failsafe in flight control |
| 922.11 | Control-station design | Only where FCH includes crew interfaces |
| 922.12 | Demonstrated environmental envelope incl. EMI/HIRF | Environmental/EMC qualification and flight-test evidence |

Which items actually apply depends on the intended operation row in 922.01 Table 1 (RPA size class, VLOS/BVLOS, distance to people, airspace).

---

## Related provisions outside the requested range (summary only – not verbatim)

- **CAR 901.194** – Content of a declaration: declarant identity; RPAS model name; configurable elements; the 901.69/901.87 operations the model is intended for; the Standard 922 requirements declared; statement that the declarant has verified compliance. For 901.69(f), (g) and 901.87(b) operations an Acceptance Letter (901.196) issued in the previous two years is needed. A declaration is invalid in specified cases (e.g. the Minister determines the requirements are not met). Full text: CARs XML/HTML, see `reference_information.md`.
- **CAR 901.201** – Declarant must keep (and provide to the Minister on request) records of mandatory actions, verification results/reports against the declared Standard 922 requirements, and service-difficulty investigations, for the later of two years after manufacture permanently ends and two years after notification under 901.195.
- **Definitions (CAR 101.01 / Subpart 901)** – *remotely piloted aircraft system (RPAS)*: set of configurable elements consisting of an RPA, its control station, command and control links and any other system elements required during flight; *medium RPA*: operating weight >25 kg to ≤150 kg; *VLOS*: unaided visual contact sufficient to maintain control, know location and scan the airspace for traffic/hazards; *extended VLOS operation*: not VLOS but unaided visual contact with the airspace is maintained (e.g. by a visual observer); *sheltered operation*: not VLOS, RPA stays <61 m (200 ft) horizontally from a building/structure and ≤30 m (100 ft) above it; *populated area*: >5 people per km²; *controlled airspace*: fixed-dimension airspace in the Designated Airspace Handbook where ATC service is provided.

---

## Source-text anomalies and review notes

Inherited from the official sources as retrieved; **do not silently "fix"** them in requirements – cite the CAR/Standard and flag the ambiguity.

1. **Stale cross-reference to 901.97.** 922.01 text, Table 1 footnote (*) and the 922.10 closing paragraph cite "CAR 901.97(2)" for the Standard 923 exception. In the current CARs, 901.97–901.109 are reserved; the exception is in **901.95(2)**.
2. **Table 1 vs CAR wording (distance bands).** CAR 901.69(b) says "less than 100 ft (30 m) but *not less than* 16.4 ft (5 m)" and 901.69(e) says "500 ft or more"; Table 1 says "more than 16.ft (5m)" (typo for 16.4 ft) and "more than 500ft". The CAR text governs; boundary values (exactly 5 m, 500 ft) are covered by the CAR wording.
3. **Table 1 cites 901.87(a)/(b) rows.** The declaration obligation for Division VI is in 901.95; 901.87 only defines scope.
4. **922.07 Table (reliability) – source layout is broken.** The HTML header uses row/column spans; the table is captioned just "Table 1", which duplicates the numbering of 922.01 Table 1. Column mapping used here (three KE columns <700 J, <34 kJ, <1084 kJ) is the natural reading. The "Minor" row shows 10^-2 for the first two columns. No time basis (per flight hour etc.) is stated in the source.
5. **922.08 numbering.** Items 1 and 3 are identical text; 1–2 are "low robustness", 3–6 "high robustness". Table 1 uses "922.08 (1, 2)" for small BVLOS and medium VLOS ≥152.4 m, "922.08 (3, 4, 5, 6)" for medium BVLOS.
6. **Reserved/repealed numbering.** The CARs show "901.76 to 901.86 reserved" and also list 901.76–79, 901.82–86 individually as repealed (SOR/2025-70, s. 94).
7. **Small RPA definition.** The CARs definition of "small remotely piloted aircraft" is repealed (SOR/2025-70, s. 1); "medium" = operating weight >25 kg up to 150 kg. Confirm the size class against the current CARs/AC before using "small"/"medium" in requirements.
8. **Standard 922.10 table** only covers ARC-c and ARC-b airspace below 400 ft AGL.
9. **Acceptance Letter.** Required (per Table 1) for 901.69(f), 901.69(g) and 901.87(b); see CAR 901.194(3) and 901.196 (outside the requested range) and AC 901-001 / AC 922-001 in this folder.
10. **Informal note.** Standard 922 has no numbered requirement IDs below the section level; the item numbers (1, 2, a, b, (i)…) used here match the source and give citations such as "922.08(4)".
