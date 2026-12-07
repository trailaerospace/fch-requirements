# FCH L0 Certification Requirements — Applicability Matrix

L0 certification requirements (`L0-FCH-CRT-NNNN`, in `L0-FCH-SYSTEM.yaml`; each carries `op-*` tags matching this matrix) derived from CAR Standard 922 for the operations the FCH-equipped RPAS is to be declared for:

| Operation | Size | Description | Standard 922 sections declared |
|---|---|---|---|
| CAR 901.87(a) | Small | BVLOS, uncontrolled airspace, ≥1 km from a populated area | 922.08(1, 2), 922.09, 922.10*, 922.11 |
| CAR 901.87(a) | Medium | BVLOS, uncontrolled airspace, ≥1 km from a populated area | 922.08(3, 4, 5, 6), 922.09, 922.10*, 922.11 |
| CAR 901.69(g) | Medium | VLOS, <30 m (100 ft) from persons not involved (Acceptance Letter required) | 922.07 |
| CAR 901.69(h) | Medium | VLOS in controlled airspace | 922.04, 922.08(1, 2) |

\* 922.10 declaration not required in atypical airspace (AC 903-001) or when operating under Standard 923 with a visual observer (CAR 901.95(2)).

Sources: `docs/reference_information/car_901_and_standard_922.md` (Table 1 of 922.01) and `TC AC_922-001_ISSUE_02.pdf`.

## Requirement → operation matrix

| Requirement | Standard 922 ref. | 901.87(a) Small | 901.87(a) Medium | 901.69(g) | 901.69(h) |
|---|---|:-:|:-:|:-:|:-:|
| L0-FCH-CRT-0001 Lateral position ±10 m | 922.04(1) | | | | ● |
| L0-FCH-CRT-0002 Altitude ±16 m | 922.04(2) | | | | ● |
| L0-FCH-CRT-0003 Failure-probability targets by KE | 922.07(1)(a), Table 1 | | | ● | |
| L0-FCH-CRT-0004 Catastrophic extremely improbable | 922.07(1)(b) | | | ● | |
| L0-FCH-CRT-0005 No single failure → catastrophic | 922.07(1)(b) | | | ● | |
| L0-FCH-CRT-0006 Severe injury extremely remote | 922.07(1)(c) | | | ● | |
| L0-FCH-CRT-0007 Structures/components over envelope | 922.07(2) | | | ● | |
| L0-FCH-CRT-0008 Alerts enable hazard minimization | 922.07(3)(a) | | | ● | |
| L0-FCH-CRT-0009 Alerts minimize pilot errors | 922.07(3)(b) | | | ● | |
| L0-FCH-CRT-0010 Non-critical isolation | 922.07(4) | | | ● | |
| L0-FCH-CRT-0011 No single failure → outside volume | 922.08(1), (3) | ● | ● | | ● |
| L0-FCH-CRT-0012 Annunciate containment-system failures | 922.08(2), (5) | ● | ● | | ● |
| L0-FCH-CRT-0013 Combined failures extremely remote | 922.08(4) | | ● | | |
| L0-FCH-CRT-0014 Annunciate failures (high robustness) | 922.08(5) | | ● | | |
| L0-FCH-CRT-0015 SW/AEH development standard | 922.08(6) | | ● | | |
| L0-FCH-CRT-0016 Loss of control remote or less | 922.09(1)(a) | ● | ● | | |
| L0-FCH-CRT-0017 Predictable lost-link behavior | 922.09(1)(b) | ● | ● | | |
| L0-FCH-CRT-0018 Annunciated DAA loss remote | 922.10(1) | ●* | ●* | | |
| L0-FCH-CRT-0019 Un-annunciated DAA loss extremely remote | 922.10(2) | ●* | ●* | | |
| L0-FCH-CRT-0020 DAA system risk ratio | 922.10(3) | ●* | ●* | | |
| L0-FCH-CRT-0021 Crew tasks safely performed | 922.11 (intro) | ● | ● | | |
| L0-FCH-CRT-0022 Controls and information for all tasks | 922.11(1) | ● | ● | | |
| L0-FCH-CRT-0023 Clear, unambiguous, appropriate precision | 922.11(2)(a) | ● | ● | | |
| L0-FCH-CRT-0024 Accessible/usable per task urgency | 922.11(2)(b) | ● | ● | | |
| L0-FCH-CRT-0025 Awareness of effects of crew actions | 922.11(2)(c) | ● | ● | | |
| L0-FCH-CRT-0026 Predictable, unambiguous behavior | 922.11(3)(a) | ● | ● | | |
| L0-FCH-CRT-0027 Enables crew intervention | 922.11(3)(b) | ● | ● | | |
| L0-FCH-CRT-0028 Crew error management | 922.11(4) | ● | ● | | |

● applies · ●* applies unless the 922.10 exemption above is used.

## Review notes (source inconsistencies and cross-document points)

1. **901.69(h) section list.** Standard 922.01 Table 1 assigns 922.04 **and** 922.08(1, 2); the summary table in AC 922-001 section 3.0(6) lists only 922.04. The AC text in section 4.6(1) confirms that low robustness containment applies to VLOS operations in controlled airspace with a 25–150 kg RPA, so both are included here.
2. **901.69(g) declaration type.** AC 922-001 section 3.0(6) lists a Pre-Validated Declaration (not a plain Declaration) for 901.69(g); Table 1 of 922.01 requires an Acceptance Letter. Administrative requirements (CAR 901.194, 901.196, 901.201, 901.70, 901.96) are out of scope of this technical L0 set.
3. **Containment is not required alongside 922.07** (AC 922-001 section 4.5(1) and 4.6(1)), yet fly-away hazards must still be assessed within the 922.07 safety assessment of the 901.69(g) operation.
4. **Numerical interpretation of the probability words** ("remote", "extremely remote", "extremely improbable") comes from AC 922-001 Table B-1/B-2 and the 922.07 Table 1, not from the text of 922.08–922.10. The time basis of P(x) is not stated.
5. **Subject of the requirements.** Standard 922 places the requirements on the RPAS (RPA + control station + C2 link + other configurable elements). The statements keep the RPAS as the subject; allocation to the FCH is to be made in L1.
6. **Not in scope of this set (not applicable to the four operations):** 922.05, 922.06, 922.12 and the reserved 922.02/922.03.
