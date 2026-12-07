# ADR 014: CAN Network Architecture: Per-Unit Connector Sets, Two CAN Lines per Unit, and CAN#1 Motor-Control Ports with Listen Ports

Date: 2026-12-07

## Status
Proposed

## Context

Several ADRs use CAN, but none defines the CAN network of the FCH as a whole:
- ADR 013 (amending ADR 003) decides a dedicated ESC bus. Only the Primary transmits throttle, and the Monitor is listen-only. A future octocopter has 4 motors on the Primary and 4 on the Secondary. It leaves open how the Monitor is connected and made listen-only (ADR 013 open item 2), the topology and termination (open item 8), and the hardware provision for the octocopter (open item 13).
- ADR 004 (GNSS) and ADR 007 (Remote ID) use DroneCAN on a bus not yet defined.
- ADR 010 gives the Primary and the Secondary an external CAN port for integration of future systems. ADR 012 requires 3 CAN FD controllers per processor because of these uses.

The decision maker has decided:
- the **Primary, the Secondary and the Monitor each have their own set of connectors**. When the Monitor listens to a bus, it is connected to that bus by an **external connection** (harness);
- **each unit has two CAN lines**: **CAN#1 for motor control** and **CAN#2 for low-speed use** (GPS, telemetry, command input; defined in ADR 015);
- **CAN#1 has 8 interconnected lines (connectors)**. **6 can be connected to nodes**, and **2 are for listening**;
- a **listening unit's transmit (TX) line is not wired**, so it can only receive;
- in the quadrotor, **only the Monitor listens** on the Primary's CAN#1;
- the **separate external CAN port of ADR 010 is removed**; external CAN devices use CAN#2 (ADR 015).

This ADR records the overall CAN architecture and the CAN#1 port arrangement. ADR 015 covers CAN#2.

### Key Requirements
- **L0-FCH-CRT-0005**: No single failure results in a catastrophic failure condition
- **L0-FCH-CRT-0010**: Non-safety-critical systems, equipment and payload do not adversely affect safety-critical systems
- **L0-FCH-CRT-0011**: No single failure results in the RPA operating outside the operational volume
- **L0-FCH-CRT-0012**: Failures of systems required to prevent leaving the operational volume are annunciated to the operator
- **L0-FCH-CRT-0016**: Probability of loss of RPA control is remote or less

### Design Constraints
- No Primary–Secondary data path (ADR 010). Buses of the Primary and the Secondary must not be joined.
- ESC bus (ADR 013): classic CAN 2.0B, 29-bit identifiers, 1 Mbit/s; DroneCAN with MAVLink tunneled over DroneCAN; only one throttle transmitter per bus.
- V-series ESC guidance (ADR 003): T-type or star topology allowed; at most 8 nodes per CAN channel; at most 2400 frames/s at 1 Mbit/s.
- Processor (ADR 012): STM32H735ZG, 3 FDCAN controllers. All three units use the same part.
- ARP94910 section 3.1.3.2: redundant elements are isolated from each other.

## Decision

### 1. Per-unit connector sets
1. The **Primary, the Secondary and the Monitor each have their own connector set**. No connector is shared between units.
2. Connections between units are made only by **external harnesses**: the inter-processor links and discretes of ADR 010, and the CAN#1 listen connection below.

### 2. Two CAN lines per unit
| CAN line | Use | ADR | FDCAN controller |
|---|---|---|---|
| **CAN#1** | Motor control (ESC bus) | ADR 013, this ADR | FDCAN1 |
| **CAN#2** | Low-speed: GNSS, Remote ID, telemetry and command-input devices, external CAN devices | ADR 015 | FDCAN2 |
| (none) | Third FDCAN controller of the STM32H735ZG: not assigned | Open item 1 | FDCAN3 |

The **external CAN port of ADR 010 is removed**. External CAN devices connect to CAN#2 (ADR 015).

### 3. CAN#1 port arrangement
1. **Each unit's CAN#1 has 8 connectors, all interconnected** on one bus inside the unit (CAN_H to CAN_H and CAN_L to CAN_L across all 8 connectors). The unit's own CAN#1 transceiver is on the same bus.
2. **6 node ports** connect nodes (ESCs).
3. **2 listen ports** connect listening units or devices.
4. **Listening means TX not wired.** A unit or device that is connected to a listen port has its CAN transmit line not wired. On the Monitor, the CAN#1 transceiver's TX input from the processor is not connected (held recessive), so the Monitor cannot transmit on CAN#1 whatever its software does. The FDCAN controller is also set to bus-monitoring mode.
5. **The Monitor listens through an external harness** from one of its own CAN#1 connectors to a listen port of the commanding unit.

### 4. Use per configuration
| Configuration | Primary CAN#1 | Secondary CAN#1 | Monitor CAN#1 |
|---|---|---|---|
| Quadrotor | 4 ESCs on node ports (2 node ports spare); Monitor on listen port 1; listen port 2 spare | Not used | Harness to the Primary's listen port 1 |
| Hexarotor (if supported) | 6 ESCs on the 6 node ports; Monitor on listen port 1 | Not used | Harness to the Primary's listen port 1 |
| Octocopter (future) | 4 ESCs (motors of bus P) | 4 ESCs (motors of bus S) | See Open item 1 |

The CAN#1 buses of the Primary and the Secondary are **never connected to each other**, directly or through the Monitor.

## Consequences

### Positive
✅ **Monitor listen-only is enforced in hardware.** With TX not wired, no software fault in the Monitor can put a frame, an ACK or an error frame on the motor bus. This closes the Monitor part of ADR 013 open item 2.
✅ **Independent monitoring of motor commands** (ADR 013) is kept. The Monitor receives the exact throttle and ESC status frames over its own harness and connector.
✅ **Per-unit connector sets keep the units' wiring separate.** A connector or harness fault affects one unit, which is consistent with the isolation in ARP94910 section 3.1.3.2 and with ADR 002.
✅ **The CAN#1 port count covers all planned configurations without a hardware change**: quadrotor (4 ESCs), hexarotor (6 ESCs on one bus: 6 ESCs + Primary + Monitor = 8 nodes, within the V-series recommendation) and octocopter (4 ESCs per unit). This closes ADR 013 open item 13 for the ESC ports.
✅ **No external CAN hub or splitter harness**: the ESC harness is a set of point-to-point cables from the unit, and each ESC can be disconnected and tested on its own.
✅ **Spare listen port** for a flight data recorder, test equipment or a bus analyzer, without opening the motor harness.
✅ **Simpler external interface**: removing the separate external CAN port leaves two CAN lines per unit with fixed roles.

### Negative
⚠️ **The Monitor can never command the motors over CAN.** Because its TX is not wired, option (a) of ADR 013 open item 1 (a Monitor that switches to transmit after a Primary failure) is no longer available. For the quadrotor, the remaining options are the Secondary on the ESC bus with gated TX, or flight termination as the only response to a Primary failure.
⚠️ **The 8-connector bus is still one bus.** A short between CAN_H and CAN_L, a short to supply or ground, or a failed transceiver on **any** of the 8 connectors, including the Monitor's listen harness and the Monitor's own transceiver, stops all motor commands on that bus. TX not wired prevents the Monitor from transmitting. It does not prevent a damaged Monitor transceiver or harness from loading the bus. Fault containment of the listen path must be analysed (Open item 4) against L0-FCH-CRT-0005 and L0-FCH-CRT-0016 for the quadrotor.
⚠️ **Star topology at 1 Mbit/s.** With 8 connectors on an internal bus, each ESC cable and the Monitor harness is a stub. Long stubs cause reflections that limit the bit rate, and the Monitor in its own enclosure may need a long harness. The V-series manual allows T or star topology but gives no stub-length limit. Termination placement, stub lengths and signal quality must be defined and tested (Open item 2).
⚠️ **Octocopter: the Monitor has one CAN#1 and two motor buses to listen to.** Connecting both the Primary's and the Secondary's listen ports to the Monitor's CAN#1 would join the two motor buses into one: a Primary–Secondary path, two throttle transmitters on one bus, and a common point of failure for all 8 motors. This must not be done. See Open item 1.
⚠️ **A listen port does not by itself prevent transmission.** It is electrically the same tap as a node port. Any device connected to a listen port must have its TX not wired; a normal CAN device (for example a standard logger) would send ACKs and error frames on the motor bus (Open item 3).
⚠️ **Hardware difference between units.** The Monitor's CAN#1 has TX not wired, unlike the Primary and the Secondary. This is a build difference in otherwise common hardware, and it must be controlled in configuration management.

### Neutral
- The third FDCAN controller of the STM32H735ZG is not assigned. ADR 012 criterion M2 still needs 3 controllers if the octocopter Monitor uses it as a second listen input (Open item 1). Otherwise 2 would be enough (see the ADR 012 amendment note).
- The Secondary's CAN#1 is not used in the quadrotor and hexarotor configurations. It is still fitted, so that the octocopter needs no hardware change.
- Connector type and pinout are not decided here. The DS-009 4-pin CAN pinout used in ADR 010 (+5 V, CAN_H, CAN_L, GND) is a candidate for the node ports.

### Open items
1. **Octocopter Monitor listening**: options are (a) a second listen input on the Monitor using the third FDCAN controller (a separate CAN#1b connector, also with TX not wired), connected to the Secondary's listen port; (b) the Monitor listens only to the Primary's bus and gets the Secondary's motor data over Link B (ADR 010), which loses independent monitoring of bus S; (c) other means. Option (a) keeps 3 FDCAN controllers as a requirement in ADR 012.
2. **Topology and termination**: where the two 120 Ω terminations are (for example one inside the unit and one at the farthest ESC, or split termination), maximum stub length per port and harness length to the Monitor at 1 Mbit/s, internal bus layout between the 8 connectors, and a signal-quality test.
3. **Listen-port definition**: whether listen ports differ physically from node ports (for example no +5 V output, different keying or connector type) so that an ESC or a transmitting device cannot be connected to a listen port by mistake, and the rule for third-party devices on the spare listen port.
4. **Fault containment of the listen path**: protection against a Monitor transceiver or harness fault loading the Primary's bus (for example an isolated transceiver at the Monitor, series protection, or a one-way buffer at the listen port), and the analysis of this failure for the quadrotor.
5. **Connector type and pinout** for node ports and listen ports, whether node ports supply +5 V (ESCs normally have their own supply), and current limiting.
6. **Board and enclosure partitioning** (ADR 010 open item 5): with separate connector sets, whether the units are separate boards or enclosures, which also decides the RS-422 option for Links A and B.

## Alternatives

These were assessed by the author of this ADR for review and were not stated by the decision maker.

### Alternative 1: Linear bus daisy-chained through the ESCs
- **Pros**: classic CAN topology with terminations at both ends and short stubs; best signal quality at 1 Mbit/s.
- **Cons**: needs ESCs with two CAN connectors or Y-cables; one broken link in the chain can cut off the ESCs behind it; harder to disconnect a single ESC.

### Alternative 2: External CAN hub or splitter
- **Pros**: fewer connectors on the unit.
- **Cons**: an extra item and connector stage in the motor path; the hub becomes a part of the flight-critical bus outside the FCH.

### Alternative 3: Listen-only by software or transceiver mode only
- **Pros**: same hardware on all three units; the Monitor could be enabled to transmit later.
- **Cons**: a software or configuration fault could make the Monitor transmit on the motor bus. Not selected: TX not wired is enforced in hardware.

### Alternative 4: One-way buffered listen ports (bus to listener only)
- **Pros**: a fault in the listener's transceiver or harness cannot load the motor bus; strongest fault containment.
- **Cons**: an extra transceiver or buffer per listen port; delay through the buffer; the listener sees a copy, not the bus itself. Not selected by the decision maker, but kept as a possible mitigation under Open item 4.

### Alternative 5: Keep a separate external CAN port (third CAN line)
- **Pros**: external devices (DAA and others) are kept off the GNSS/Remote ID bus.
- **Cons**: three CAN lines and connector sets per unit; uses the third FDCAN controller. Not selected: external CAN devices use CAN#2.

## Affected Functions

High-Level Functions:
  - HLF-001: Provide Stability & Control
  - HLF-008: Provide Health Monitoring
  - HLF-009: Provide Emergency & Failsafe Management

Low-Level Functions:
  - LLF-HLF-001-04: Control Throttle and Thrust
  - LLF-HLF-008-02: Monitor Component Performance
  - LLF-HLF-008-03: Detect Failures
  - LLF-HLF-008-04: Isolate Failures
  - LLF-HLF-009-03: Detect Failover Conditions
  - LLF-HLF-009-04: Execute Failover

## Related Requirements
- L0-FCH-CRT-0005: No single failure results in a catastrophic failure condition
- L0-FCH-CRT-0010: Non-safety-critical systems, equipment and payload do not adversely affect safety-critical systems
- L0-FCH-CRT-0011: No single failure results in the RPA operating outside the operational volume
- L0-FCH-CRT-0012: Failures of systems required to prevent leaving the operational volume are annunciated to the operator
- L0-FCH-CRT-0016: Probability of loss of RPA control is remote or less

## References
- ADR 002: Three-Unit Primary / Secondary / Monitor Compute Architecture
- ADR 003: Use CAN Bus with Optional PWM Output for Motor (ESC) Control in Multirotor Configurations
- ADR 010: Inter-Processor and External Integration Interfaces
- ADR 012: Processor Selection
- ADR 013: Dedicated ESC CAN Bus with DroneCAN Control and MAVLink Tunneled over DroneCAN, and PWM Outputs for Analog-Input ESCs
- ADR 015: CAN#2 Low-Speed Bus for GNSS, Remote ID, Telemetry, Command Input and External Devices
- SAE ARP94910 (2012-12), section 3.1.3.2
