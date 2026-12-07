# ADR 003: Use CAN Bus with Optional PWM Output for Motor (ESC) Control in Multirotor Configurations

Date: 2026-12-06

## Status
Proposed. **Amended by ADR 013 and ADR 014** (2026-12-07): the PWM outputs are an alternative interface for analog-input ESCs, not a second throttle path into CAN ESCs; the bus architecture, protocol and command authority are decided there. See "Amendments by ADR 013" below.

## Context

The FCH controls the thrust of multirotor (quadrotor-like) configurations through electronic speed controllers (ESCs), one per motor. The interface between the FCH and the ESCs determines the throttle update rate and resolution, how ESC health is observed, how a motor-control failure is detected, and whether the interface itself is a common point of failure. This ADR selects the interface types: CAN as the main interface, with an optional PWM output per motor. The candidate ESC families are the T-MOTOR V-series and VL-series, whose CAN communication manuals were reviewed for this ADR.

### Key Requirements
- **L0-FCH-CRT-0005**: No single failure results in a catastrophic failure condition
- **L0-FCH-CRT-0011**: No single failure results in the RPA operating outside the operational volume
- **L0-FCH-CRT-0012**: Failures of systems required to prevent leaving the operational volume are annunciated to the operator
- **L0-FCH-CRT-0016**: Probability of loss of RPA control is remote or less

### Design Constraints
- Compute architecture: three compute units (Primary, Secondary, Monitor) per ADR 002; redundancy level VMS Type T2 per ADR 001, whose Table 6 example has "actuation simplex but designed for minimal hardover probability".
- Multirotor layouts such as a quadrotor have no actuator redundancy at the motor level in the basic configuration, so a motor-control failure is a flight-critical failure.
- Both manuals show ESCs that accept a PWM throttle input as well as a CAN throttle: explicit in the V-series manual, and through the PWM/CAN throttle-online flags and the throttle-priority parameter in the VL-series manual.

### ESC CAN interface information (from the T-MOTOR manuals)

**Sources.** Both manuals are in Chinese and were translated by the author of this ADR; terms that are ambiguous are explained in brackets. Both give protocol information only: neither contains electrical or mechanical ratings (voltage, current, mass), and neither names ESC product models in the text.

| Short name | Document | Version / date |
|---|---|---|
| V-series manual | `tmotor-v-series-communication-manual-zh-cn.pdf`, "TM-UAVCAN" ESC communication protocol, 18 pages. https://cn.tmotor.com/uploadfile/downloads/tmotor-v-series-communication-manual-zh-cn.pdf | V2.3 (2025-03-20; first release V2.1, 2024-05-16) |
| VL-series manual | `tmotor-vl-series-communication-manual-zh-cn.pdf`, "ESC product CAN interface manual", 36 pages. https://cn.tmotor.com/uploadfile/downloads/tmotor-vl-series-communication-manual-zh-cn.pdf | V2.2.0 (2025-09-04; first release V1.0.0, 2022-12-08) |

**Protocols offered.**

| | V-series: TM-UAVCAN | VL-series: DroneCAN | VL-series: CUBECAN |
|---|---|---|---|
| Basis | UAVCAN/DroneCAN-compliant, T-MOTOR-defined message types | DroneCAN (UAVCAN v0.9), publish/subscribe messages | T-MOTOR custom protocol on plain CAN extended frames |
| Multi-frame packets | Yes (CRC-16 with a per-type 64-bit signature) | Yes (CRC with signature) | None needed (one CAN frame = one message) |
| Selection | Single protocol | Only one of DroneCAN or CUBECAN can be used | |
| Throttle resolution | 14-bit, -8191 to +8191 (negative values are not supported and flag a throttle fault) | 10-bit, 0 to 1000 (0 to 100 %) | 10-bit, 0 to 1000 (0 to 100 %) |
| Throttle message | RawCommand, type ID 1030, broadcast, up to 20 channels (N ≤ 20) | Message ID 1160 (up to 4 ESCs per frame); message ID 1130 for more than 8 axes | CAN ID `0x10000000` (up to 4 ESCs per frame) |
| Status message | ESCStatus, type ID 1034 | Message IDs 1150 to 1154 (5 messages) | CAN IDs `0x10000001` to `0x10000103` (STAT1 to STAT4 per ESC) |
| Status rate | Settable, 0 to 400 Hz | 10 Hz, off by default | 10 Hz, off by default |
| Status enabling | Report rate set by parameter | Must be enabled by general command (internal message 4670) | Must be enabled by `0x100000C2`; or polled once with `0x10000104` |

**Link layer (common).**
- CAN 2.0B, 29-bit extended identifier data frames only.
- Default bit rate 1 Mbit/s (the manuals write "1MHz"). V-series settable values: 1 Mbit/s, 500, 250, 125, 100, 50 kbit/s. VL-series: changeable with the T-MOTOR "CloudLink" tool; the settable list is not given.
- V-series hardware timing (stated in the manual): SJW 1 tq, BS1 4 tq, BS2 1 tq, sample point 83.3 %, bus clock error 0 %.
- V-series topology: T-type or star. At most 8 CAN nodes per CAN channel is recommended to maintain communication quality.
- Identifier layout (DroneCAN): priority in bits 28 to 24, message type ID in bits 23 to 8, service-not-message flag in bit 7 (0 for the message frames used for ESC control), source node ID in bits 6 to 0. V-series priority levels: 0x00 highest, 0x08, 0x10, 0x18 (low), 0x1F lowest; all V-series frame types use 0x18 (LOW).
- Frame payload: up to 8 bytes, of which 7 bytes are data and the last byte is the DroneCAN tail byte (start of transfer, end of transfer, toggle bit, 5-bit transfer ID 0 to 31).
- Multi-frame CRC: CRC-16-CCITT-FALSE (initial value 0xFFFF, polynomial 0x1021, no reflection, output XOR 0) computed over the type signature followed by the payload. The V-series manual lists the signatures (e.g. RawCommand `0x217F5C87D7EC951D`, ESCStatus `0xA9AF28AEA2FBB254`); the VL-series manual lists `0x5362ab78cd12f03a` for throttle messages 1160 and 1130, `0x2362ab78cd12f03a` for status messages 1150 to 1154, and `0x1362ab78cd12f03a` for the general command messages 999 and 1000.

**PWM throttle input (V-series manual).**
- PWM throttle frequency 50 to 500 Hz. Fixed pulse-width mapping: 1040 to 1940 µs (industrial) or 1050 to 1950 µs (agricultural). Recognisable pulse widths 800 to 2200 µs. The ESC maps the digital throttle (0 to 8191) to the same 1040 to 1940 µs range internally.
- The ESC accepts PWM and CAN throttle together; the priority between them is a parameter, and the ESC reports whether each input is online (VL-series status flags `pwm_thr_online`, `can_thr_online`, `thr_pri`).
- The V-series manual says that when the ESC is set to CAN throttle mode, "the original PWM input port generates a PWM pulse width corresponding to the digital throttle". This may mean that the PWM port becomes an output in CAN mode, which would conflict with an external PWM driver on the same pin; to be confirmed with the supplier.
- The VL-series manual does not give PWM pulse-width or frequency values.

**Node IDs.**
- V-series: node ID is 7 bits; 0 is reserved (unknown node), 126 and 127 are reserved. ESC index (throttle channel) is 0 to 19 (channels 1 to 20) and is set per ESC; IDs must be set in advance to avoid conflicts.
- VL-series: ESC node ID 1 to 63, flight controller node ID 1 to 127, node IDs must be unique on the whole bus (flight controller, ESCs and any other device). Message IDs 999, 1000, 1150 to 1154 and 1160 are reserved for the ESC protocol and must not be used by other devices (the >8-axis throttle message 1130 is described separately in the manual).
- VL-series DroneCAN (message 1160): each of the 4 channels in a frame carries a 3-bit node-ID digit, so ESC node IDs must belong to one of the groups 10 to 17, 20 to 27, 30 to 37, 40 to 47 or 50 to 57 (motor index 1 to 8 in each group).

**Throttle command behavior.**
- V-series RawCommand: 14 bits per channel, packed in channel order. A 4-channel (quad) command is 56 bits = 7 bytes = one single frame; more than 7 bytes needs a multi-frame transfer. CAN throttle period is 2.5 ms (400 Hz). The command is a broadcast frame: every ESC on the bus receives it and picks its own channel. A throttle that is out of range (negative) is treated as a throttle fault; the ESC holds the last normal throttle until the timeout expires and then **sets the throttle to zero automatically** (the timeout value is not given in the manual).
- V-series throttle sources: the ESC accepts a PWM throttle input and a CAN throttle. Which has priority is a setting. If PWM has priority and the PWM throttle becomes abnormal while the CAN throttle is normal, the ESC switches to the CAN throttle automatically; if the CAN throttle is also abnormal, the ESC reports a throttle fault. PWM throttle accepts 50 to 500 Hz; fixed pulse mapping 1040 to 1940 µs (industrial) or 1050 to 1950 µs (agricultural); identifiable range 800 to 2200 µs. In CAN throttle mode, the PWM input port outputs a PWM pulse equal to the digital throttle.
- VL-series: after power-up the ESC runs a zero-throttle self-check, so the flight controller must send zero throttle continuously for **3 s** before commanding thrust. The status word reports whether the PWM and CAN throttles are online and which one has priority (`pwm_thr_online`, `can_thr_online`, `thr_pri`). The behavior on loss of the CAN throttle is not described in the VL-series manual.
- VL-series CUBECAN: one frame commands up to 4 ESCs (4 x 16 bits: 10-bit command + 6-bit node ID); a quadrotor needs one frame per control cycle, a six- or eight-motor layout needs two. Unused slots are set to `0xFFFF`; node IDs within a frame must be unique. The VL-series DroneCAN throttle message 1130 uses the same 16-bit command format (8 per packet, 2 packets for 16 axes, 4 for 32).

**ESC status.**
- V-series ESCStatus (14 bytes, broadcast): status bits (32 bits), bus voltage (V), current (A), temperature (K; changed from degrees Celsius in V2.3), rotational speed (rpm, 18-bit), throttle (0 to 100 %), ESC number. Status bits include: operating mode (shut-down, idle, soft-start, run, soft-brake, error, and two low-speed propeller-folding modes), over-voltage, under-voltage, over-current, throttle lost, throttle abnormal, MOS-FET over-temperature, capacitor over-temperature, rotor stall, op-amp fault, upper-bridge fault, lower-bridge fault, encoder fault, and the encoder angle (0 to 16383 for 0 to 360 degrees).
- VL-series DroneCAN status (messages 1150 to 1154): STAT1 = control mode and throttle-online flags, throttle command, speed (rpm); STAT2 = DC bus voltage (0.1 V), phase current RMS (0.1 A), d-q current; STAT3 = algorithm error word, algorithm warning word, d-q duty; STAT4 = MOS-FET temperature, d-q current, d-q duty; STAT5 = estimated bus current, capacitor temperature, motor temperature (0.1 degrees Celsius).
- VL-series CUBECAN status: STAT1 = control mode and throttle-online flags, throttle command, speed (rpm), MOS-FET temperature (0.1 degrees Celsius); STAT2 = DC bus voltage, phase current RMS, d-q current; STAT3 = algorithm error word, algorithm warning word, d-q duty; STAT4 = estimated bus current, capacitor temperature, motor temperature. An algorithm error or warning word of 0 means no error or warning.
- V-series also has the PUSHSCI / PUSHCAN extension messages (type IDs 1038 and 1039; frame headers `0xEC 0x96` and `0x7B 0x8C`, 8-bit checksum) for a "power unit" with additional control modes (duty, current, speed and position loops, brake, free-wheel, propeller lock) and a richer feedback frame (position, speed, voltage, current, temperature, error bits, fault state). Their use for multirotor motors is not needed for throttle control.

**ESC parameters.**
- V-series ParamCfg (type ID 1033) / ParamGet (1332): ESC ID, over-voltage, over-current and over-temperature thresholds, acceleration limit, deceleration limit, rotation direction, timing (advance) angle 1 to 29 degrees, throttle priority (PWM or CAN), propeller-lock setting, LED setting, bus rate, report rate, and a save option (temporary or permanent). Values of `0xFF`/`0xFFFF` leave a parameter unchanged. ParamGet also returns power-on count, power-on time, production date and fault count.
- VL-series CUBECAN parameter access (`0x10000106`): only six parameters can be read or written (node ID, motor direction, throttle priority, arm-LED power-on state, propeller-lock stop angle, propeller-lock switch). A written value takes effect after the ESC is power-cycled.

**Bus loading.**
- V-series manual: keep the total frame rate on the bus below **2400 frames/s at 1 Mbit/s** during operation, and below 4000 frames/s when not running.
- Author's estimate (not from the manuals): an extended-ID frame with 8 data bytes is 131 bits (up to about 160 with worst-case bit stuffing), so the 2400 frames/s limit corresponds to about 31 % (up to about 38 %) of a 1 Mbit/s bus. For a four-motor V-series layout at the 400 Hz command rate, the command traffic is 400 frames/s and status at up to 400 Hz per ESC is up to 1600 frames/s, a total of up to 2000 frames/s. For the VL-series, status is 10 Hz per message: 4 ESCs x 5 messages x 10 Hz = 200 frames/s for DroneCAN (160 frames/s for CUBECAN, 4 messages) plus the throttle frames; the VL-series manual gives no command rate or bus-load limit.

## Decision

The FCH will command the ESCs of multirotor configurations over a **CAN bus**, using CAN 2.0B with 29-bit extended identifiers at 1 Mbit/s by default, and will read ESC status (voltage, current, temperature, speed and fault flags) over the same bus.

The FCH will also provide an **optional PWM throttle output** for each motor, in addition to CAN. Both the CAN and the PWM outputs are kept in the hardware. The PWM output can be enabled or left unused by configuration and does not carry ESC status.

> **Amended by ADR 013.** The PWM outputs are **4 on the Primary and 4 on the Secondary**, independent of each other, and are an **alternative interface for analog-input ESCs only**: a motor is driven either over CAN or by PWM, never both. The FCH contains **no CAN/PWM or Primary/Secondary switchover logic**; any actuator-switching box with voting logic is outside the scope of the FCH requirement set. The Monitor does not read the PWM outputs. RPM feedback is added for PWM-driven motors.

The following are **not decided here** (see Open items):
- the switchover logic between the CAN and PWM paths (which path commands the motors in each state, and how a failure is detected), to be worked out later;
- the ESC protocol (T-MOTOR TM-UAVCAN for the V-series, or DroneCAN or CUBECAN for the VL-series);
- the bus topology and which compute units drive which outputs.

## Consequences

### Positive
✅ Digital throttle with higher resolution than the 10-bit VL-series commands: the V-series gives a 14-bit command (8191 steps from 0 to full throttle) at a 400 Hz command period.
✅ A quadrotor throttle command fits in one CAN frame (V-series RawCommand and VL-series 1160/CUBECAN carry 4 channels), so the control loop needs one transmit per cycle.
✅ ESC health is observable in flight: bus voltage, current, temperature, speed, and over-current, over-temperature, stall and throttle-lost flags. This supports the health monitoring in HLF-008 and the annunciation required by L0-FCH-CRT-0012.
✅ ESC parameters and node IDs can be set over the bus, which reduces wiring and per-ESC configuration effort.
✅ Both manuals are based on DroneCAN, for which an open-source stack (libcanard) is referenced by the V-series manual (https://github.com/dronecan/libcanard).
✅ The optional PWM output gives each motor a second, independent, point-to-point throttle path in addition to the shared CAN bus, so a CAN bus failure does not by itself remove all motor commands. The ESCs support PWM and CAN throttle inputs together, with a configurable priority and (V-series) an automatic switch when one input is abnormal. *(Superseded by ADR 013: PWM is not used as a second path into CAN ESCs, so this benefit is not claimed.)*

### Negative
⚠️ **The CAN bus is a common point of failure.** One bus shared by all ESCs means a bus short, a bus-off node, a stuck or babbling transmitter, or a failed transceiver can affect all motors at once. For a quadrotor this is a single failure that can lead to loss of control, so it must be evaluated against L0-FCH-CRT-0005, L0-FCH-CRT-0011 and L0-FCH-CRT-0016, and against the isolation recommendations in ARP94910 section 3.1.3.2 (see ADR 001).
⚠️ **PWM adds hardware and open questions.** It needs one output pin and one wire per motor (per driving unit), carries no ESC status, and its resolution depends on the timer resolution of the FCH (the pulse range is 900 µs wide, 1040 to 1940 µs). Having two command paths into each ESC creates a new failure mode: the two paths can disagree, or the wrong one can be in command. Until the switchover logic is defined, the safety benefit of the second path cannot be claimed. The PWM-port behavior in CAN mode (see above) must be confirmed so that the PWM output does not contend with an ESC output. *(ADR 013: with PWM as an alternative interface only, the two-path disagreement and switchover concerns no longer apply; the per-pin hardware, missing ESC status and timer-resolution points remain.)*
⚠️ **Command loss behavior is only partly documented.** The V-series ESC sets the throttle to zero after an unspecified timeout; zero throttle on all motors of a multirotor leaves the aircraft without thrust. The VL-series manual does not describe loss-of-command behavior at all. The behavior of the actual ESC must be established before the failure responses in ADR 002 (emergency landing, flight termination, return home) can rely on it.
⚠️ **Several compute units on one bus.** With the three units of ADR 002, only one unit should command the ESCs at a time; the ESC protocol is a broadcast with no sender authentication or arbitration of commands, so two units transmitting throttle would produce conflicting commands. Unique node IDs are required for every device on the bus (VL-series), including the three compute units.
⚠️ **Bus loading and node count.** Manufacturer guidance is at most 8 nodes per CAN channel and 2400 frames/s at 1 Mbit/s; status rates must be set so that the command traffic keeps its timing.
⚠️ The 3 s zero-throttle self-check (VL-series) and the unspecified power-up self-check (V-series) must be covered in the start-up sequence of the FCH.
⚠️ The two manuals define different throttle formats and message sets (V-series TM-UAVCAN vs VL-series DroneCAN/CUBECAN); software for one ESC family is not reusable for the other without a driver abstraction layer.
⚠️ The manuals contain inconsistencies that must be clarified with the supplier: VL-series node ID range is stated as 1 to 63 in the text and 0 to 63 in the structure comments; V-series PUSHCAN feedback labels the power-on count and runtime fields with swapped units (seconds vs times); V-series ESCStatus temperature is in kelvin but PUSHCAN temperature is in 0.01 degrees Celsius.

### Neutral
- ESC protocol choice is independent of the CAN decision and affects the driver software only.
- ESC electrical and mechanical specifications (voltage, current, mass) are not in the CAN manuals and must be taken from the product datasheets when an ESC is selected.
- The manuals describe the ESC side only. The FCH-side CAN controller, transceiver and connectors are to be defined at L1/L2.

### Open items
1. **ESC protocol and product**: choose between TM-UAVCAN (V-series), DroneCAN and CUBECAN (VL-series); confirm the ESC model, bit rate and rates (command, status).
2. **CAN architecture**: single bus or several buses (for example two buses with half of the motors each, or a primary bus and a backup bus), bus termination and connector arrangement, and which compute unit(s) are attached to which bus.
3. **Command authority**: which compute unit transmits throttle in each state of ADR 002 (normal, Primary failed, Secondary failed, Monitor failed) and how the transmitting unit is enforced (hardware gating of the CAN transceiver, for example).
4. **Switchover logic between CAN and PWM (deferred)**: which path commands the motors in each state, how a failure of either path is detected and annunciated, which unit decides (the Monitor, per ADR 002), the ESC throttle-priority setting and auto-switch behavior, and the maximum switchover time relative to the ESC command-loss timeout. To be worked out in a later ADR.
5. **PWM output details**: which compute unit(s) drive the PWM outputs, pulse range and frequency (V-series: 50 to 500 Hz, 1040 to 1940 µs), timer resolution, whether the PWM output is active in normal operation or only as a backup, and what happens to the PWM port in CAN mode (supplier confirmation).
6. **ESC failsafe behavior**: throttle-loss timeout, reaction (zero throttle, hold, ramp), and behavior on CAN bus-off; request from the supplier, then verify by test.
7. **Motor and ESC redundancy**: the configuration (quadrotor vs hexarotor or octorotor with motor-out tolerance) is not decided here and strongly affects the loss-of-control probability under ADR 001.
8. **Timing**: command period, maximum command latency, and status rate, derived from the control loop requirements.
9. **Motor fault handling**: which ESC status flags (over-current, stall, over-temperature, throttle lost) cause which response.

### Amendments by ADR 013
| ADR 003 open item | Status after ADR 013 |
|---|---|
| 1. ESC protocol and product | **Protocol closed**: DroneCAN with the standard ESC types (`esc.RawCommand` 1030, `esc.Status` 1034), plus MAVLink 2 tunneled over DroneCAN for configuration and maintenance. Product selection remains open (ADR 013 open item 9). |
| 2. CAN architecture | **Closed**: one dedicated ESC CAN bus with all motors (quadrotor); two dedicated buses, 4 motors each on the Primary and the Secondary, for the future octocopter. Topology and termination remain open (ADR 014 open item 2): each unit's CAN#1 has 8 interconnected connectors, 6 for nodes and 2 for listening (ADR 014). |
| 3. Command authority | **Closed for normal operation**: only the Primary transmits throttle on its bus (and the Secondary on its own bus in the octocopter); the Monitor is listen-only, with its TX not wired (ADR 014). Motor command after a Primary failure in the quadrotor remains open (ADR 013 open item 1). |
| 4. Switchover logic between CAN and PWM | **Closed**: no switchover is implemented in the FCH; PWM is an alternative interface only. |
| 5. PWM output details | **Partly closed**: 4 independent outputs on each of the Primary and the Secondary; the Monitor does not read them. Signal parameters remain open (ADR 013 open item 15). |
| 7. Motor and ESC redundancy | **Partly closed**: quadrotor baseline; future octocopter with a single failure leading to a controlled emergency landing on 4 motors (ADR 013 section 4). |
| 9. Motor fault handling | **Extended**: RPM feedback for PWM-driven motors (ADR 013 open items 16 and 17). |

## Alternatives

These were assessed by the author of this ADR for review and were not stated by the decision maker.

### Alternative 1: Analog PWM throttle only (one signal per ESC)
- **Pros**: independent point-to-point signals, so one shorted wire affects one ESC; no bus protocol to implement; supported by both ESC families (50 to 500 Hz, 1040 to 1940 µs in the V-series manual).
- **Cons**: no ESC status or fault data; the pulse-width resolution and update rate are limited; more wires and FCH output pins (one per motor); no digital parameter access.

### Alternative 2: CAN only (no PWM output)
- **Pros**: fewest wires and FCH pins; one command and status path; no ambiguity about which path is in command.
- **Cons**: the CAN bus is a single common path for all motors (see Consequences); no independent fallback path; the ESCs' ability to use a second throttle input would not be used.

### Alternative 3: Other digital ESC interfaces
- Digital protocols that are not covered by the provided T-MOTOR manuals were not evaluated.

## Affected Functions

High-Level Functions:
  - HLF-001: Provide Stability & Control
  - HLF-008: Provide Health Monitoring
  - HLF-009: Provide Emergency & Failsafe Management

Low-Level Functions:
  - LLF-HLF-001-04: Control Throttle and Thrust
  - LLF-HLF-008-01: Monitor Sensor Health
  - LLF-HLF-008-02: Monitor Component Performance
  - LLF-HLF-009-06: Transition to Safe Mode
  - LLF-HLF-009-09: Activate Flight Termination on Critical Failure

## Related Requirements
- L0-FCH-CRT-0005: No single failure results in a catastrophic failure condition
- L0-FCH-CRT-0011: No single failure results in the RPA operating outside the operational volume
- L0-FCH-CRT-0012: Failures of systems required to prevent leaving the operational volume are annunciated to the operator
- L0-FCH-CRT-0016: Probability of loss of RPA control is remote or less

## References
- ADR 014: CAN Network Architecture: Per-Unit Connector Sets, Two CAN Lines per Unit, and CAN#1 Motor-Control Ports with Listen Ports
- ADR 013: Dedicated ESC CAN Bus with DroneCAN Control and MAVLink Tunneled over DroneCAN, and PWM Outputs for Analog-Input ESCs (amends this ADR)
- ADR 001: Use VMS Redundancy Type T2 per ARP94910
- ADR 002: Three-Unit Primary / Secondary / Monitor Compute Architecture
- T-MOTOR V-series communication manual (TM-UAVCAN V2.3), https://cn.tmotor.com/uploadfile/downloads/tmotor-v-series-communication-manual-zh-cn.pdf
- T-MOTOR VL-series communication manual (CAN interface manual V2.2.0), https://cn.tmotor.com/uploadfile/downloads/tmotor-vl-series-communication-manual-zh-cn.pdf
- DroneCAN: https://dronecan.github.io ; libcanard: https://github.com/dronecan/libcanard
- SAE ARP94910 (2012-12), section 3.1.3.2
