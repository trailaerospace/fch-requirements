# ADR 001: Use VMS Redundancy Type T2 per ARP94910

Date: 2026-12-06

## Status
Proposed

## Context

The FCH is the Vehicle Management System (VMS) flight control element of the RPAS. Its redundancy level drives the hardware architecture (number of processors, power sources, sensors and actuator paths), so it must be chosen before architecture and L1 requirements are written.

SAE ARP94910 (*Aerospace – Vehicle Management Systems – Flight Control Design, Installation and Test of, Military Unmanned Aircraft, Specification Guide For*, 2012-12) defines five VMS Types, T0 (lowest capability) to T4 (highest), and a redundancy example for each. ARP94910 is an industry specification guide for military unmanned aircraft; it is used here as a design reference, not as a regulatory requirement. Source file: `docs/reference_information/ARP94910 - Aerospace - Vehicle Management Systems - Flight Control Design.pdf`.

### Key Requirements
- **L0-FCH-CRT-0005**: No single failure results in a catastrophic failure condition (CAR Standard 922.07(1)(b))
- **L0-FCH-CRT-0011**: No single failure results in the RPA operating outside the operational volume (CAR Standard 922.08(1), (3))
- **L0-FCH-CRT-0016**: Probability of loss of RPA control is remote or less (CAR Standard 922.09(1)(a))
- **L0-FCH-CRT-0003**: RPAS meets the kinetic-energy-based failure probability targets (CAR Standard 922.07(1)(a))

### Design Constraints
- ARP94910 does not recommend specific architectures; Table 6 gives examples "for illustrative purposes only" (ARP94910 section 3.1.3.1.1, Note 1).
- ARP94910 recommends using the minimum redundancy that satisfies its flight safety and mission reliability recommendations (section 3.1.3).
- The Table 2 loss-of-control rates are per flight hour, "after accounting for mission length".

### ARP94910 reference information

**VMS Type (section 2.3.1.1, page 12):** the performance capability of a UA VMS, related to its behavior following VMS failures of differing probability, identified as T0 through T4. The minimum acceptable behavior of each Type is specified in section 3.1.1.4.1 in terms of the Operational State (section 2.3.3) following failure.

**Operational States (section 2.3.3, page 20):**

| State | Name | Definition |
|---|---|---|
| I | Normal Operation | Normal VMS operation giving sufficient performance, safety and reliability to meet the mission tasks and system requirements within the required flight envelope and safe operation in the intended airspace. |
| II | Restricted Operation | Less than normal VMS performance, safety or reliability with no loss of flight critical functions. Degradation and flight envelope restrictions do not prevent completing a modified mission or making a degraded landing at the destination of original intent. |
| III | Minimum Safe Operation | Degraded VMS performance, safety or reliability that permits safe termination of the current mission task, maneuver capability limited to cruise, navigation, transition to appropriate Operating Areas and an emergency landing. |
| IV | Controllable to a Safe Termination or Predetermined Heading | Neither continued safe flight nor safe landing is possible, but sufficient control remains to safely terminate flight or, as a minimum, acquire and hold a pre-defined heading that minimizes hazards to others on the ground or in the airspace. |
| V | Loss of Control | Immediate loss of control that allows no control of the vehicle impact site or of heading prior to impact. |

Note in ARP94910: these definitions differ from manned-aircraft usage, particularly State IV, which for a UA only requires some influence on the impact location, not a safe emergency landing.

**Table 1 – Unmanned Aircraft Categories (page 13), supporting Table 5:**

| UA Category | Maximum gross takeoff weight (lb) | Normal operating altitude (ft) | Speed (KIAS) |
|---|---|---|---|
| Group 1 | 0 – 20 | < 1 200 AGL | 100 knots |
| Group 2 | 21 – 55 | < 3 500 AGL | < 250 knots |
| Group 3 | 55 – 1320 | < 18 000 MSL | < 250 knots |
| Group 4 | > 1320 | < 18 000 MSL | Any airspeed |
| Group 5 | > 1320 | > 18 000 MSL | Any airspeed |

(1 lb = 0.453 kg. Representative UAS examples in the source are omitted here.)

**Table 2 – VMS Quantitative Flight Safety Requirements (section 3.1.1.3, page 24):**

| VMS Type | Maximum aircraft loss of control rate from VMS failures per flight hour, after accounting for mission length, QS(VMS) |
|---|---|
| T0 | 1.0 x 10^-3 |
| T1 | 1.0 x 10^-4 |
| **T2** | **1.0 x 10^-5** |
| T3 | 1.0 x 10^-6 |
| T4 | 1.0 x 10^-8 |

- If the procuring activity does not specify the VMS PLOC (probability of loss of control), the Table 2 values apply and are recommended as minimum requirements.
- If the VMS PLOC is allocated from a vehicle requirement, and there is no analysis to support the allocation, 0.25 to 0.375 of the contractual vehicle Probability of Loss of Aircraft (PLOA) is recommended.
- Table 2 values for T3 and T4 are consistent with manned-aircraft PLOC requirements (AS94900); they are decremented for UA whose mission or Operating Area allows T0 through T2.
- Loss of Control means not only loss of the vehicle but also a total loss of the ability to influence the impact location.

**Table 3 – VMS Types (section 3.1.1.4.1, page 26):** minimum resulting Operational State for all failure conditions of probability greater than or equal to the value shown (for one flight hour).

| Failure condition probability ≥ | T0 | T1 | **T2** | T3 | T4 |
|---|---|---|---|---|---|
| 1.0 x 10^-3 | V | I | **I** | I | I |
| 1.0 x 10^-4 | N/A | II | **II** | I | I |
| 1.0 x 10^-5 | N/A | IV | **III** | II | II |
| 1.0 x 10^-6 | N/A | V | **IV** | III | II |
| 1.0 x 10^-7 | N/A | N/A | **V** | IV | III |
| 1.0 x 10^-8 | N/A | N/A | **N/A** | V | IV |

For a T2 VMS: failure conditions with probability of 1.0 x 10^-3 or more must leave the VMS in State I; 10^-4 or more, State II or better; 10^-5 or more, State III or better; 10^-6 or more, State IV or better; and loss of control (State V) is accepted only for failure conditions less probable than 10^-6 per flight hour.

**Table 4 – UA Operating Area (page 27), supporting Table 5:**

| Operating Area | Definition of UA area of operation |
|---|---|
| A1 | Restricted Areas and Warning Areas under controlled and supervised conditions, or combat zones. |
| A2 | Sparsely populated areas that are within Class G airspace, and/or in Restricted areas or Warning Areas, and/or in a maritime environment, and/or in combat zones. |
| A3 | Densely populated areas, or areas of high aviation traffic density, or areas within Class B, C, D or E airspace. |
| A4 | All classes of airspace including those outside of Restricted/Warning Areas and combat zones. |

**Table 5 – Suggested VMS Type based upon UA Category and Operating Area (section 3.1.1.4.2, page 27):**

| Operating Area | Group 1 | Group 2 | Group 3 | Group 4 | Group 5 |
|---|---|---|---|---|---|
| A1 | T0 | T1 | **T2** | T3 | T4 |
| A2 | T0 | T1 | **T2** | T3 | T4 |
| A3 | T1 | T3 | T4 | T4 | T4 |
| A4 | T3 | T3 | T4 | T4 | T4 |

- The baseline Type may be adjusted upward for: shipboard operations, aerial refueling capability, weapons carriage, payload security classification, active structural load control, and "swarming" operations (page 28).
- A UA required to take off or land in a more stringent (higher number) Operating Area must have a VMS Type appropriate for that area or accept flight restrictions (launch and recovery headings, speeds and fly-away altitudes) until a less stringent Operating Area is reached.

**Table 6 – Redundancy Examples (section 3.1.3.1.1, page 30):**

| VMS Type | Possible configuration solution |
|---|---|
| T0 | Single thread system with no analytical redundancy or control reconfiguration features. |
| T1 | Type 0 system but special efforts made to keep processors and power sources alive for some, limited, analytical redundancy. If data link available control station provides vector. |
| **T2** | **Duplex or very high integrity simplex digital processors and processor power supplies. Actuation simplex but designed for minimal hardover probability. Analytical redundancy and control reconfiguration to aid safe recovery or flight termination.** |
| T3 | Triplex or higher control & guidance processing and power sources. Analytical redundancy, control reconfiguration or sensor/actuator physical redundancy used to mitigate failure effects. |
| T4 | Triplex or higher control and guidance processing, sensors and actuator control paths. Redundant actuation and/or split control surfaces with separate actuation. Analytical redundancy and control reconfiguration may be used to further mitigate failure effects. |

Other ARP94910 provisions that apply to a redundant VMS (sections 3.1.1.3.1, 3.1.3.2 and 3.1.3.3, pages 25, 30-31):
- For a dual VMS with no independent tie-breaker source, only in-line fault coverage can be credited: Rs = R² + 2R(1−R)c, where R is the reliability of a single element (e^(−λt), λ the critical failure rate per flight hour), Rs the subsystem reliability and c the coverage factor (0 to 1). Coverage factors of 90 % (c ≥ 0.9) or above must be substantiated.
- Redundant elements are isolated so that failure of one portion cannot affect another.
- Redundancy management covers failure detection, isolation and accommodation, prevention of failure propagation (among redundant elements and from other systems), physical and electrical isolation, voting and comparison to the maximum extent possible, re-admittance of failed elements only when operation within tolerance is evident (operator action preferred), automatic in-flight restart for an all-channel generic software error, protection against shutdown of the last remaining channel, and fail-safe defaults for discrete and proportional inputs.

## Decision

We will design the FCH as an **ARP94910 VMS Type T2** system.

The T2 configuration, per ARP94910 Table 6, is:
- Duplex (or very high integrity simplex) digital processors and processor power supplies
- Simplex actuation, designed for minimal hardover probability
- Analytical redundancy and control reconfiguration to aid safe recovery or flight termination

The design targets that follow from ARP94910 for a T2 VMS are:
- Maximum aircraft loss of control rate from VMS failures: 1.0 x 10^-5 per flight hour (Table 2)
- Failure-condition behavior per the T2 column of Table 3 (worst resulting Operational State: I at 10^-3, II at 10^-4, III at 10^-5, IV at 10^-6 and V at 10^-7 per flight hour)

Which of the two processor options ("duplex" or "very high integrity simplex") is used is **not decided here**; see Consequences.

## Consequences

### Positive
✅ Redundancy level is fixed early, so L1 requirements and the architecture can allocate processing, power and monitoring functions to it.
✅ T2 meets the Table 5 baseline for Group 3 aircraft in Operating Areas A1 and A2, and exceeds the baseline for Group 1 and Group 2 aircraft in A1 and A2 (T0 and T1).
✅ T2 avoids the cost and mass of triplex processing (T3, T4) and redundant actuation (T4).
✅ ARP94910 gives measurable targets (Table 2 loss-of-control rate, Table 3 Operational States) that can be used as acceptance criteria.

### Negative
⚠️ Table 5 gives T2 as the baseline only for Group 3 in A1 and A2. For Operating Areas A3 and A4, the baseline for Group 3 is T4 and for Groups 1 and 2 is T1, T3 or higher (A3: Group 1 T1, Group 2 T3; A4: Groups 1 and 2 T3). Operations that fall in A3 or A4 (for example controlled airspace, Class B–E, or densely populated areas) are therefore below the ARP94910 baseline with T2 and would need either a justified deviation or flight restrictions (page 27). How the declared CAR operations (901.87(a), 901.69(g), 901.69(h)) map to the ARP94910 Operating Areas and Groups still has to be confirmed.
⚠️ Table 6 allows a "very high integrity simplex" processor for T2. A simplex processor does not by itself satisfy L0-FCH-CRT-0005 and L0-FCH-CRT-0011 (no single failure may result in a catastrophic condition or in leaving the operational volume), unless independent means such as a separate containment function are credited (see AC 922-001 section 4.6(3)). Duplex processing is therefore expected to be needed; this should be confirmed in a follow-up decision.
⚠️ Duplex processing without an independent tie-breaker source depends on fault coverage (ARP94910 section 3.1.1.3.1); coverage above 90 % must be substantiated, which adds monitor design and analysis work.
⚠️ Simplex actuation must be designed for minimal hardover probability, and analytical redundancy / control reconfiguration software must be developed to a suitable assurance level.
⚠️ ARP94910 is written for military unmanned aircraft and its T2 value is a "suggested" Type, not a Transport Canada requirement. Transport Canada compliance still has to be shown against CAR Standard 922 (see Related Requirements).

### Neutral
- The Table 2 value of 1.0 x 10^-5 per flight hour is the same order as the 922.07 Catastrophic objective for the < 34 kJ kinetic energy column and less stringent than the 10^-6 objective for the < 1084 kJ column. The time basis of the 922.07 values is not stated in the Standard, so this comparison is indicative only and must be re-assessed in the system safety assessment.
- Table 2 loss-of-control rates are per flight hour and are defined after accounting for mission length; the mission length is not yet defined for the platform.
- The Type can be raised later (T3 or T4) if the operational factors in ARP94910 (page 28) or the certification analysis require it; the architecture should keep that path open where practical.

## Affected Functions

High-Level Functions:
  - HLF-001: Provide Stability & Control
  - HLF-008: Provide Health Monitoring
  - HLF-009: Provide Emergency & Failsafe Management

## Related Requirements
- L0-FCH-CRT-0003: RPAS meets the kinetic-energy-based failure probability targets
- L0-FCH-CRT-0005: No single failure results in a catastrophic failure condition
- L0-FCH-CRT-0011: No single failure results in the RPA operating outside the operational volume
- L0-FCH-CRT-0016: Probability of loss of RPA control is remote or less
- L0-FCH-CRT-0017: RPA behaves predictably and consistently when positive control is lost

## References
- SAE ARP94910 (2012-12), sections 2.3.1.1, 2.3.3, 3.1.1.3, 3.1.1.3.1, 3.1.1.4.1, 3.1.1.4.2, 3.1.3, 3.1.3.1.1, 3.1.3.2, 3.1.3.3; Tables 1–6
- `docs/reference_information/car_901_and_standard_922.md`
- AC 922-001 Issue 02 sections 4.5 and 4.6
