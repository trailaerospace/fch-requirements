# ADR 002: Three-Unit Primary / Secondary / Monitor Compute Architecture

Date: 2026-12-06

## Status
Proposed

## Context

ADR 001 selects ARP94910 VMS Type T2, whose Table 6 example is "duplex or very high integrity simplex digital processors and processor power supplies, simplex actuation, analytical redundancy and control reconfiguration to aid safe recovery or flight termination". ADR 001 leaves open which processor option is used and notes that a simplex processor does not by itself satisfy L0-FCH-CRT-0005 and L0-FCH-CRT-0011 (no single failure may cause a catastrophic condition or the loss of the operational volume). This ADR defines the compute architecture that realizes T2 for the FCH.

### Key Requirements
- **L0-FCH-CRT-0005**: No single failure results in a catastrophic failure condition
- **L0-FCH-CRT-0011**: No single failure results in the RPA operating outside the operational volume
- **L0-FCH-CRT-0012**: Failures of systems required to prevent leaving the operational volume are annunciated to the operator
- **L0-FCH-CRT-0015**: Software and airborne electronic hardware affecting containment are developed to a TCCA-recognised standard
- **L0-FCH-CRT-0016**: Probability of loss of RPA control is remote or less

### Design Constraints
- Redundancy level is VMS Type T2 (ADR 001): loss-of-control rate of 1.0 x 10^-5 per flight hour or less, and the T2 column of ARP94910 Table 3.
- ARP94910 sections 3.1.3.2 and 3.1.3.3: redundant elements are isolated from each other, failures must not propagate between redundant elements or from other systems, and a dual arrangement without an independent tie-breaker can only credit in-line fault coverage (section 3.1.1.3.1, coverage above 90 % must be substantiated).
- Each compute unit has the same sensor set (below), so the three units provide three independent measurements of attitude rate/acceleration, barometric altitude and magnetic heading.

## Decision

The FCH will consist of **three compute units**, named **Primary**, **Secondary** and **Monitor**.

### Hardware per compute unit
Each unit contains:
- one microcontroller
- one IMU
- one barometric altimeter
- one magnetometer

### Roles
- **Primary**: the unit in control of the aircraft in normal operation.
- **Secondary**: a second, independent unit with its own sensors. Its data is compared with the Primary's.
- **Monitor**: compares the Primary and the Secondary, uses its own sensors as an independent third reference, and decides the health status of each unit (Primary, Secondary, and itself).

### Failure response
| Failed unit | Response | Notes |
|---|---|---|
| Primary | Emergency landing or flight termination | Selection between the two is not yet defined (see Open items) |
| Secondary | Return home | |
| Monitor | Return home | |

### Power
- Primary and Secondary are each supplied from their own, separate power line.
- Monitor is supplied from the logical OR of both power lines, so a loss of either line does not remove power from the Monitor.

### Structure

```mermaid
flowchart LR
  subgraph PA[Power line A]
  end
  subgraph PB[Power line B]
  end
  PA --> P[Primary: MCU, IMU, baro, mag]
  PB --> S[Secondary: MCU, IMU, baro, mag]
  PA --> OR((OR))
  PB --> OR
  OR --> M[Monitor: MCU, IMU, baro, mag]
  P -- data --> M
  S -- data --> M
  M -- health status --> P
  M -- health status --> S
```

(The data and health-status paths in the diagram are illustrative. The interfaces between the units are defined in ADR 010: separate Monitor–Primary and Monitor–Secondary links, and no direct Primary–Secondary link.)

## Consequences

### Positive
✅ Maps to ARP94910 Table 6 T2: Primary and Secondary form the duplex processor/power pair, and the Monitor provides the independent tie-breaker that a pure dual arrangement lacks (ARP94910 section 3.1.1.3.1), so a disagreement between Primary and Secondary can be resolved with a third measurement.
✅ A single failure of the Secondary or the Monitor leaves the Primary in control and results in a return home, not a loss of the aircraft.
✅ A single power-line failure removes at most one of Primary or Secondary; the Monitor remains powered and can report it.
✅ The three identical sensor sets give 2-of-3 comparison for attitude, altitude and heading, which supports the analytical redundancy called for in Table 6.
✅ Primary and Secondary are electrically independent (separate power, own sensors), consistent with the isolation recommendations in ARP94910 section 3.1.3.2.

### Negative
⚠️ **Primary failure leads to termination, not continued control.** For a T2 VMS, ARP94910 Table 3 requires failure conditions of probability ≥ 10^-5 per flight hour to leave the VMS in Operational State III (minimum safe operation, including an emergency landing) or better, and State IV (safe flight termination) only for failure conditions less probable than that. A single compute-unit failure is likely to be more probable than 10^-5 per flight hour, so an emergency landing (State III) after a Primary failure requires some unit to retain control authority. If the response is flight termination (State IV), the Primary failure probability must be shown to be below 10^-5 per flight hour. This needs to be settled together with the allocation of actuator authority.
⚠️ **The Monitor is a single point of detection.** The Monitor decides health status; if it fails, the Primary/Secondary pair has no tie-breaker and only in-line fault coverage can be credited (ARP94910 section 3.1.1.3.1, c ≥ 0.9 must be substantiated). A Primary failure that occurs while the Monitor is failed (or that the Monitor fails to detect) is not covered by the described response.
⚠️ **The power OR element is a common point.** A failed-short OR element could couple a fault between the two power lines and defeat their independence; a failed-open element removes the Monitor's redundant supply. ARP94910 requires that failure propagation between redundant elements is prevented (sections 3.1.3.2, 3.1.3.3 b to d).
⚠️ **Three identical units** have a common design: a generic hardware or software design error, or a common-mode environmental effect, can affect all three. ARP94910 section 3.1.3.3 g addresses the all-channel generic software error case with automatic in-flight restart.
⚠️ A failure of the Primary's own power line removes the Primary (and, through the response above, leads to termination), so the Primary's power line is as critical as the Primary itself.
⚠️ Termination after a single Primary failure may itself be a hazardous or catastrophic outcome, depending on the operating area, so it must be evaluated against L0-FCH-CRT-0005 and L0-FCH-CRT-0006 (if applicable) in the safety assessment.

### Neutral
- The three units have identical sensors but the roles are different; software on each unit will differ (control law on the Primary, comparison and health logic on the Monitor), which increases the number of software items subject to the development standard in L0-FCH-CRT-0015.
- The Monitor's role (compare, decide health) is a monitoring function, not a control channel, so the architecture is not a triplex control system (ARP94910 T3).
- Existing low-level functions assume primary-to-backup failover (LLF-HLF-009-01 "Manage Redundant Sensors", LLF-HLF-009-04 "Execute Failover"); this ADR does not use failover from the Primary, so those functions will need revision when L1 requirements are written.

### Open items
The following are not defined by this decision and must be resolved in later ADRs or L1 requirements:
1. **Actuator and output authority**: which unit drives actuators in normal operation, after a Primary failure, and for flight termination; how outputs are arbitrated.
2. **Emergency landing vs flight termination**: the criteria for choosing one, and which unit executes it.
3. **Who commands the response**: whether the Monitor, the Primary, or independent hardware triggers termination or return home, and what happens if the Monitor fails at the same time.
4. **Health decision logic**: comparison thresholds, voting rules, latching of failed units, and the re-admittance of a failed unit (ARP94910 section 3.1.3.3 f).
5. **Monitoring the Monitor**: how a Monitor failure is detected, and whether the Primary and Secondary cross-check it (ADR 010 adds a Monitor alive signal to each unit).
6. **Position source and other sensors**: the compute units contain IMU, barometer and magnetometer only. The source of position and velocity (GNSS), which return-home and L0-FCH-CRT-0001 depend on, and its redundancy, are not defined here (GNSS interfaces: ADR 004 and ADR 005).
7. **Inter-unit interfaces**: data buses, time synchronization, and isolation of the links between units (data links, discretes and isolation: ADR 010; time synchronization remains open).
8. **Power architecture details**: OR element type (diode or ideal-diode controller), source of the two power lines (battery arrangement), and power-line failure detection.
9. **Failure rates and coverage**: component failure rates and the Monitor's detection coverage for the T2 loss-of-control target.
10. **Dissimilarity**: whether the three units need any dissimilar hardware or software (all three use the same processor per ADR 010 and ADR 012; the question remains open there).

## Alternatives

These were assessed by the author of this ADR for review and were not stated by the decision maker.

### Alternative 1: Duplex Primary/Secondary with failover (no Monitor)
- **Pros**: two units only; consistent with the existing failover LLFs; the Secondary can take over control.
- **Cons**: with no tie-breaker, the unit that failed cannot be reliably identified when the two disagree; only in-line fault coverage can be credited (ARP94910 3.1.1.3.1).

### Alternative 2: Very high integrity simplex processor with independent termination
- **Pros**: fewest units and lowest mass and cost.
- **Cons**: a single processor failure causes a loss of function, so it is unlikely to meet L0-FCH-CRT-0005 and L0-FCH-CRT-0011 unless independent containment is credited (AC 922-001 section 4.6(3)); the integrity argument is hard to make for a microcontroller.

### Alternative 3: Triplex control with voting (ARP94910 T3)
- **Pros**: failover without loss of control after a single unit failure; highest capability.
- **Cons**: above the T2 level chosen in ADR 001; more complex voting and redundancy management, higher cost and mass.

## Affected Functions

High-Level Functions:
  - HLF-001: Provide Stability & Control
  - HLF-002: Provide Navigation Solution
  - HLF-003: Provide Power Distribution
  - HLF-008: Provide Health Monitoring
  - HLF-009: Provide Emergency & Failsafe Management

Low-Level Functions:
  - LLF-HLF-008-03: Detect Failures
  - LLF-HLF-008-04: Isolate Failures
  - LLF-HLF-009-01: Manage Redundant Sensors
  - LLF-HLF-009-03: Detect Failover Conditions
  - LLF-HLF-009-04: Execute Failover
  - LLF-HLF-009-06: Transition to Safe Mode
  - LLF-HLF-009-09: Activate Flight Termination on Critical Failure

## Related Requirements
- L0-FCH-CRT-0005: No single failure results in a catastrophic failure condition
- L0-FCH-CRT-0011: No single failure results in the RPA operating outside the operational volume
- L0-FCH-CRT-0012: Failures of systems required to prevent leaving the operational volume are annunciated to the operator
- L0-FCH-CRT-0015: Software and airborne electronic hardware affecting containment are developed to a TCCA-recognised standard
- L0-FCH-CRT-0016: Probability of loss of RPA control is remote or less
- L0-FCH-CRT-0001: RPAS indicates RPA lateral position to the pilot within +/-10 m in controlled airspace

## References
- ADR 001: Use VMS Redundancy Type T2 per ARP94910
- SAE ARP94910 (2012-12), Tables 3 and 6, sections 3.1.1.3.1, 3.1.3.2, 3.1.3.3
- AC 922-001 Issue 02 section 4.6(3)
- `docs/functions/high_level_functions.yaml`, `docs/functions/low_level_functions.yaml`
