# ADR 013: Dedicated ESC CAN Bus with DroneCAN Control and MAVLink Tunneled over DroneCAN, and PWM Outputs for Analog-Input ESCs

Date: 2026-12-07

## Status
Proposed

## Context

ADR 003 selects CAN as the main motor (ESC) interface, with an optional PWM output per motor. It leaves open the bus architecture (ADR 003 open item 2), the ESC protocol (open item 1) and command authority (open item 3). ADR 004 (GNSS) and ADR 007 (Remote ID) also use DroneCAN, and both leave open whether their nodes share the ESC bus. ADR 010 points out that a shared external bus would connect the Primary and the Secondary (ADR 010 open item 4).

The decision maker has decided:
- a **dedicated CAN bus for ESC communication**, with **all motors on the same bus**;
- **DroneCAN** and **MAVLink** on this bus, with **MAVLink tunneled inside DroneCAN**;
- only the **Primary and the Monitor** connect to the bus;
- for a **future octocopter configuration**, **4 motors are connected to the Primary and 4 to the Secondary**, and a **single failure leads to a controlled emergency landing**;
- **4 PWM outputs on the Primary and 4 on the Secondary**, for **analog-input (PWM) ESCs**. The two sets are **independent**. The FCH has **no switching logic** between them. If switching is needed, a **separate actuator-switching box, with voting logic**, can be added outside the FCH. That box is **outside the scope of the FCH requirement set**;
- the PWM outputs are an **alternative ESC interface only**: a configuration uses either CAN ESCs or analog ESCs on a motor, never both;
- the **Monitor does not read the PWM outputs**;
- **RPM feedback** is added for the motors driven by PWM.

This ADR records that decision, works out how it fits ADRs 002, 003, 010 and 012, and lists what it leaves open.

### Key Requirements
- **L0-FCH-CRT-0005**: No single failure results in a catastrophic failure condition
- **L0-FCH-CRT-0010**: Non-safety-critical systems, equipment and payload do not adversely affect safety-critical systems
- **L0-FCH-CRT-0011**: No single failure results in the RPA operating outside the operational volume
- **L0-FCH-CRT-0012**: Failures of systems required to prevent leaving the operational volume are annunciated to the operator
- **L0-FCH-CRT-0016**: Probability of loss of RPA control is remote or less

### Design Constraints
- Compute architecture (ADR 002): Primary in control; Secondary as an independent comparison unit; Monitor decides health. Failure response: Primary failed → emergency landing or flight termination; Secondary or Monitor failed → return home.
- No Primary–Secondary data path (ADR 010, decision 1.2 and section 3).
- Processor (ADR 012): STM32H735ZG, 3 FDCAN controllers per unit. The FDCAN controllers run classic CAN 2.0B, as DroneCAN and the T-MOTOR ESCs require.
- ESC link layer (ADR 003): CAN 2.0B, 29-bit extended identifiers, 1 Mbit/s default. V-series guidance: at most 8 nodes per channel and at most 2400 frames/s in operation (4000 frames/s when not running).
- Only one unit may transmit throttle. The DroneCAN ESC command is a broadcast with no sender authentication (ADR 003).

### DroneCAN data types used (from the DroneCAN DSDL)

Source: dronecan/DSDL repository, `master` branch, https://github.com/dronecan/DSDL (files listed in References). The fields below are taken from the DSDL files.

| Data type | ID | Kind | Content |
|---|---|---|---|
| `uavcan.equipment.esc.RawCommand` | 1030 | Message | `int14[<=20] cmd`: normalized command −8192 to 8191; 0 = no rotation; negative = reverse, clamped to zero by ESCs that cannot reverse. Array index = ESC index. |
| `uavcan.equipment.esc.RPMCommand` | 1031 | Message | `int18[<=20] rpm`: RPM setpoint (not used here, listed for completeness) |
| `uavcan.equipment.esc.Status` | 1034 | Message | `uint32 error_count`, `float16 voltage` (V), `float16 current` (A), `float16 temperature` (K), `int18 rpm`, `uint7 power_rating_pct`, `uint5 esc_index`; unknown fields set to NaN |
| `uavcan.equipment.esc.StatusExtended` | 1036 | Message | Sent at a lower rate: `input_pct`, `output_pct`, `motor_temperature_degC`, `motor_angle`, `uint19 status_flags` (manufacturer-specific), `esc_index` |
| `uavcan.protocol.NodeStatus` | 341 | Message | `uptime_sec`, `health` (OK, WARNING, ERROR, CRITICAL), `mode` (OPERATIONAL, INITIALIZATION, MAINTENANCE, SOFTWARE_UPDATE, OFFLINE), vendor status code. Broadcast period 2 to 1000 ms; a node is offline after 3000 ms of silence. |
| `uavcan.tunnel.Broadcast` | 2010 | Message | `Protocol protocol`, `uint8 channel_id`, `uint8[<=60] buffer`; delivered to all nodes that handle tunneled protocols |
| `uavcan.tunnel.Targetted` | 3001 | Message | `Protocol protocol`, `uint7 target_node`, `int5 serial_id` (−1 = default device), `uint4 options` (`OPTION_LOCK_PORT = 1`), `uint24 baudrate`, `uint8[<=120] buffer`; sent as a broadcast and processed only by `target_node`. An empty buffer can be used as a keep-alive or for link setup. |
| `uavcan.tunnel.Call` | 63 | Service | Request: `protocol`, `channel_id`, `uint8[<=60] buffer`; response: `uint8[<=60] buffer`; addressed to one node, which must respond |
| `uavcan.tunnel.Protocol` | (nested) | Enumeration | `MAVLINK = 0`, `MAVLINK2 = 1`, `GPS_GENERIC = 2`, `UNDEFINED = 255` |

**Relation to the ADR 003 ESC families.**
- V-series TM-UAVCAN uses type ID 1030 (RawCommand, 14-bit) and 1034 (ESCStatus) with the same type signatures as the standard DroneCAN types (ADR 003). It therefore works with standard DroneCAN ESC control.
- VL-series DroneCAN uses T-MOTOR-specific message IDs (1160/1130 throttle, 1150 to 1154 status, 999/1000 commands). It uses DroneCAN framing, but it needs an ESC-specific driver and does not interoperate with the standard 1030/1034 types.
- Neither T-MOTOR manual mentions `uavcan.tunnel`. The MAVLink tunnel therefore reaches only nodes that implement it (see Consequences).

### Bus load estimate (author's estimate, not from a source)

Assumptions: DroneCAN classic CAN gives 7 payload bytes per frame (the eighth byte is the tail byte). A multi-frame transfer adds a 2-byte transfer CRC. Frames are about 131 bits (up to about 160 bits with worst-case stuffing) at 1 Mbit/s.

| Traffic | Size | Frames per transfer | Rate | Frames/s |
|---|---|---|---|---|
| RawCommand, 4 motors | 4 × 14 bit = 7 B | 1 | 400 Hz | 400 |
| RawCommand, 6 motors | 11 B + 2 B CRC | 2 | 400 Hz | 800 |
| RawCommand, 8 motors | 14 B + 2 B CRC | 3 | 400 Hz | 1200 |
| ESC Status, per ESC | 110 bit = 14 B + 2 B CRC | 3 | 50 Hz (proposed) | 150 per ESC |
| NodeStatus, per node | 7 B | 1 | 1 Hz | 1 per node |
| MAVLink tunnel (Broadcast) | 62 B + 2 B CRC per message (up to 60 B MAVLink) | 10 | rate-limited | ≤ 200 (proposed budget) |

- Quadrotor: 400 + 4 × 150 + 6 + 200 ≈ **1206 frames/s**, which is within the 2400 frames/s limit.
- Octorotor on **one** bus (for comparison only): 1200 + 8 × 150 + 10 + 200 ≈ **2610 frames/s**, which is **over** the limit, and 10 nodes exceed the recommended 8. The octocopter configuration therefore uses two buses (Decision section 4). Each of the two buses carries 4 ESCs, the same load as the quadrotor (about 1206 frames/s), with 6 nodes (4 ESCs, the commanding unit, the Monitor).
- **Correction to ADR 003**: ADR 003 counted ESC status as one frame per message. `esc.Status` is 14 bytes, so each status message is a 3-frame multi-frame transfer. V-series status at 400 Hz from 4 ESCs would be 4800 frames/s, so status rates well below the 400 Hz maximum are required.

## Decision

Sections 1 to 3 define the **baseline (quadrotor) CAN configuration**. Section 4 defines the **future octocopter configuration**. Section 5 defines the **PWM outputs for analog-input ESCs**.

### 1. Dedicated ESC bus
1. The FCH has **one CAN bus dedicated to the ESCs**. **All motor ESCs are on this bus.**
2. Only the **ESCs, the Primary and the Monitor** are nodes on this bus. GNSS (ADR 004), Remote ID (ADR 007), external integration devices (ADR 010) and any other equipment are **not** connected to it.
3. Link layer as in ADR 003: classic CAN 2.0B, 29-bit extended identifiers, 1 Mbit/s. The FDCAN controller runs in classic CAN mode.

### 2. Node roles
1. **Primary**: the only node that transmits throttle commands. It also receives ESC status and NodeStatus, and is the MAVLink tunnel endpoint on the FCH side.
2. **Monitor**: a **listen-only** node. It receives the Primary's throttle commands and the ESCs' status independently. It uses them to check the Primary's motor commands and ESC health (ADR 002 Monitor role). It does not transmit on the bus. *ADR 014: the Monitor is connected by an external harness from its own CAN#1 connector to a listen port of the Primary's CAN#1, and its CAN#1 TX line is not wired, so it is listen-only in hardware.*
3. **Secondary**: not connected to the ESC bus.

### 3. Protocols
1. **DroneCAN** for real-time ESC control and status. Standard DroneCAN types are used: `esc.RawCommand` (1030) for throttle, `esc.Status` (1034) and optionally `esc.StatusExtended` (1036) for status, and `protocol.NodeStatus` (341) for node health.
2. **MAVLink 2 tunneled over DroneCAN** (`uavcan.tunnel`, protocol `MAVLINK2 = 1`) on the same bus. It is used for ESC configuration, maintenance and ground-station passthrough to nodes on the ESC bus. MAVLink is not used for throttle commands.
3. **Priority**: throttle commands use a higher DroneCAN transfer priority than all other traffic on the bus. MAVLink tunnel traffic uses the lowest priority and is rate-limited, so it cannot delay the throttle commands.

### 4. Future octocopter configuration
1. **Two dedicated ESC buses**: **ESC bus P** connects 4 ESCs to the **Primary**, and **ESC bus S** connects the other 4 ESCs to the **Secondary**. Each unit is the only throttle transmitter on its own bus.
2. Sections 1 to 3 apply to each bus. Only that bus's 4 ESCs, its commanding unit and the Monitor are on it; the two buses are not connected to each other, so there is no Primary–Secondary path (ADR 010).
3. **Single-failure response**: a single failure (loss of the Primary, of the Secondary, of either ESC bus, or of the ESCs or motors on one bus) leaves the 4 motors of the other bus under control, and the RPA performs a **controlled emergency landing** on them.

### 5. PWM outputs for analog-input ESCs
1. The **Primary** has **4 PWM outputs**, and the **Secondary** has **4 PWM outputs**. The Monitor has none.
2. The two sets are **independent**: each is generated by its own unit's timers, from its own power domain, on its own connector. The two sets are not joined, ORed or switched inside the FCH, and neither unit can drive or observe the other's outputs. There is no Primary–Secondary path (ADR 010).
3. **No actuator switching or voting in the FCH.** If a configuration needs one ESC to be driven from either unit, this is done by a **separate actuator-switching box with voting logic**, outside the FCH. That box is **outside the scope of the FCH requirement set**: this ADR and the FCH requirements do not define it. The FCH only provides the two independent PWM sets (and any signals that the box's own specification may ask of the FCH at a later interface definition).
4. **Alternative interface only.** The PWM outputs are used for analog-input ESCs that have no CAN interface. A motor is driven either over the CAN ESC bus or by a PWM output, never both. The PWM outputs are therefore not a second throttle path into CAN ESCs.
5. **Use per configuration**:
   - **Quadrotor with analog ESCs**: the Primary's 4 PWM outputs drive the 4 ESCs. The Secondary's 4 outputs are unused unless an external switching box is fitted.
   - **Octocopter with analog ESCs**: the Primary's 4 outputs drive 4 motors and the Secondary's 4 outputs drive the other 4. This mirrors the two-bus CAN octocopter (section 4), with the same single-failure response (controlled emergency landing on the remaining 4 motors).
6. **The Monitor does not read the PWM outputs.** There is no feedback of the PWM signals to the Monitor.
7. **RPM feedback**: each unit that drives PWM outputs has **4 RPM feedback inputs**, one for each motor it drives (4 on the Primary, 4 on the Secondary). Each unit measures the speed of its own motors with timer input capture. The RPM inputs are independent between the units in the same way as the PWM outputs.

**Relation to ADR 003.** ADR 003 keeps an optional PWM output per motor "in addition to CAN", as a possible second path into dual-input CAN ESCs, with the switchover logic deferred (ADR 003 open item 4). This ADR replaces that intent. The PWM outputs are an alternative interface for analog ESCs, and the FCH contains no CAN/PWM switchover, so ADR 003 open item 4 is closed as "not implemented in the FCH". ADR 003 open item 5 (which unit drives the PWM outputs) is closed by section 5.1.

The following are **not decided here** (see Open items): how the motors are commanded after a Primary failure in the quadrotor configuration, how the Primary and Secondary coordinate their motor commands in the octocopter configuration, the motor-to-bus split, the tunnel message (Broadcast or Targetted) and channel use, whether the MAVLink tunnel is allowed in flight, node-ID allocation, the command and status rates, the topology and termination, the ESC product, the PWM signal parameters, and the RPM sensor and signal type.

## Consequences

### Positive
✅ **Fault containment of non-critical equipment**: GNSS, Remote ID and external devices cannot load, babble on or bus-off the ESC bus. This supports L0-FCH-CRT-0010 and closes the shared-bus concerns in ADR 004 open item 2 and ADR 007 open item 3 for the ESC bus.
✅ **No Primary–Secondary path through the ESC bus**, because the Secondary is not on it. This is consistent with ADR 010 and closes ADR 010 open item 4 for this bus.
✅ **One throttle transmitter by construction**: only the Primary transmits, so the ESCs cannot receive conflicting commands from two units (ADR 003 open item 3, for this bus).
✅ **Independent monitoring of motor commands**: the Monitor sees the exact RawCommand frames that the ESCs receive, and the ESC Status replies, without depending on the Primary's report over Link A. It can detect a stuck, missing or out-of-range command, an ESC that is offline (NodeStatus timeout of 3000 ms, or a missing Status), and ESC faults. This supports HLF-008 and the annunciation required by L0-FCH-CRT-0012.
✅ **Standard DroneCAN ESC types** (1030/1034) are supported by the T-MOTOR V-series and by common open-source stacks (libcanard). They are also the ESC messages used in the ArduPilot CAN documentation, so a different ESC supplier can be used without a protocol change.
✅ **One protocol stack** (DroneCAN) serves control, status and the MAVLink tunnel. MAVLink is already the FCH's ground-station protocol (ADR 006, ADR 008), so ESC maintenance can be done from the ground station through the Primary without a separate tool or harness.
✅ **CAN controller budget (quadrotor)**: the Secondary does not need an FDCAN controller for an ESC bus. This relieves the "no spare CAN" concern in ADR 010 for the Secondary. In the octocopter configuration the Secondary uses one FDCAN controller for ESC bus S.
✅ **Octocopter: no motor-bus common point of failure.** Two buses, each driven by a different unit with its own power line (ADR 002), so no single unit, bus or power-line failure removes all thrust. The response (controlled emergency landing) uses the remaining 4 motors, which addresses L0-FCH-CRT-0005 and L0-FCH-CRT-0016 for that configuration.
✅ **Octocopter: the Primary-failure gap is closed**, because the Secondary keeps commanding its 4 motors when the Primary fails.
✅ **Support for analog-input ESCs**: ESCs without CAN can be used, which widens the choice of ESC supplier and suits low-cost or legacy propulsion sets.
✅ **Independent PWM sets keep the units isolated**: no PWM signal crosses between the Primary and Secondary power domains, so a fault in one unit's PWM stage cannot affect the other unit (ADR 010, ARP94910 section 3.1.3.2).
✅ **No switchover logic in the FCH**: there are no in-FCH CAN/PWM or Primary/Secondary selection failure modes (wrong path in command, disagreement between paths) to analyse or certify. This removes the ADR 003 concern about two command paths into one ESC.
✅ **Analog octocopter uses the same split as the CAN octocopter** (4 motors per unit), so the control allocation and failure response are the same for both ESC types.
✅ **Octocopter: bus load and node count stay at quadrotor levels** (4 ESCs per bus, about 1206 frames/s, 6 nodes), so the rates and the driver are the same as in the quadrotor configuration.

### Negative
⚠️ **Quadrotor: no CAN path to the motors after a Primary failure.** The Secondary is not on the bus and the Monitor is listen-only, so when the Primary fails no unit can command the motors over CAN. The ADR 002 response to a Primary failure (emergency landing) needs controlled thrust. It is therefore possible only through a Secondary connection to the ESC bus (the PWM outputs are an alternative interface only, section 5, and the Monitor's TX is not wired, ADR 014). Otherwise the only available response is flight termination. This must be resolved before the L0-FCH-CRT-0005, L0-FCH-CRT-0011 and L0-FCH-CRT-0016 analyses can be closed (Open item 1).
⚠️ **Quadrotor: the single ESC bus remains a common point of failure for all motors** (ADR 003): a short, an open trunk, a babbling ESC or a failed Primary transceiver affects every motor. Dedicating the bus removes the non-ESC sources of these faults, but not the faults themselves.
⚠️ **MAVLink on a flight-critical bus.** The tunnel puts non-real-time, operator-driven traffic on the bus that carries throttle commands. Priority and rate limiting keep throttle first, but a fault in the Primary's tunnel handling (for example a flood of tunnel frames) could still affect motor control. In-flight use must be justified against L0-FCH-CRT-0010, or the tunnel must be limited to ground or maintenance states (Open item 3).
⚠️ **ESC support for the tunnel is not established.** Neither T-MOTOR manual mentions `uavcan.tunnel`, and the V-series and VL-series configure their parameters through T-MOTOR-specific messages (ParamCfg/ParamGet 1033/1332; general commands 999/1000). Unless the selected ESC implements the tunnel, MAVLink-based ESC configuration means the Primary translates MAVLink (for example PARAM_* messages) into the ESC's own messages. That translation would be FCH software, not a tunnel.
⚠️ **Monitor listen-only is hard to verify.** A node in bus-monitoring mode sends no ACK and no error frames. Its reception does not affect the bus, but it also cannot signal its own errors. The Monitor must detect its own loss of reception, for example from expected-frame timeouts, and must tell that apart from a Primary failure (for example by cross-checking with the Primary's report over Link A). Frames are still acknowledged by the ESCs and the Primary, so the Monitor's silence does not affect normal bus operation. *(ADR 014: the Monitor's TX is not wired, so listen-only is enforced in hardware; the self-check of reception remains.)*
⚠️ **Octocopter: two units command the motors at the same time without a direct link.** The Primary and the Secondary each compute commands for their own 4 motors from their own sensors and state estimates. There is no Primary–Secondary link (ADR 010), so differences between the two (sensor errors, timing, control-law state, mode changes) appear as opposing torques between the two motor sets (a force fight). The way the two units stay coordinated must be defined (Open item 11).
⚠️ **Octocopter: the Secondary's role changes.** In ADR 002 the Secondary is an independent comparison unit and is not in control. In the octocopter configuration it actively commands half the motors in normal flight. A Secondary failure then also removes 4 motors and leads to a controlled emergency landing, not the return home that ADR 002 gives for a Secondary failure. ADR 002 must record the failure response per configuration.
⚠️ **Octocopter: 4 motors must be enough to land under control.** Each set of 4 must be able to hold attitude and yaw (balanced CW/CCW, symmetric about the centre of gravity) with enough thrust margin at maximum take-off mass. This constrains the motor-to-bus split and the motor and propeller sizing (Open item 12).
⚠️ **Octocopter: the Monitor needs two listen-only CAN inputs** (one per ESC bus). ADR 014 gives each unit two CAN lines (CAN#1 motor control, CAN#2 low speed), so the Monitor's CAN#1 can listen to only one motor bus; joining both buses at the Monitor is not allowed. A second listen input on the Monitor's third FDCAN controller is one option (ADR 014 open item 1).
⚠️ **Quadrotor with analog ESCs has the same Primary-failure gap.** Only the Primary drives the 4 ESCs, so a Primary failure removes all motor commands within the FCH. An external switching box could move the ESCs to the Secondary's outputs, but it is outside the scope of the FCH requirement set, so the FCH safety analysis cannot take credit for it. If such a box is fitted, the aircraft-level analysis has to cover it.
⚠️ **Limited ESC status with analog ESCs.** A PWM ESC reports no voltage, current, temperature or fault flags. RPM feedback (section 5.7) restores motor speed, so a stopped, stalled or unresponsive motor can be detected by comparing the command with the measured speed (HLF-008, L0-FCH-CRT-0012). ESC over-temperature, over-current and voltage faults remain unobservable.
⚠️ **The Monitor has no independent view of analog motor commands or motor speed.** The Monitor does not read the PWM outputs, and the RPM inputs go to the commanding unit. In analog-ESC configurations, the Monitor depends on what the Primary and the Secondary report over Links A and B. A unit that produces wrong PWM outputs and also reports wrongly to the Monitor is not detected by the Monitor. On the CAN bus, by contrast, the Monitor listens to the commands and status directly. This difference must be covered in the Monitor's fault-coverage claim (ADR 002, ARP94910 section 3.1.1.3.1).
⚠️ **RPM sensing adds inputs and a sensor choice**: 4 timer input-capture channels per unit, wiring to each motor or ESC, and a sensor or signal type (ESC tachometer output, Hall or optical sensor, or phase-voltage sensing) to be chosen.
⚠️ **ESC loss-of-signal behavior** (what an analog ESC does when the pulses stop or are out of range) differs between ESC models. It must be known for each selected ESC before the failure responses can rely on it.
⚠️ **VL-series ESCs need a dedicated driver**: their DroneCAN messages (1160, 1150 to 1154) are not the standard ESC types.

### Neutral
- The ESC bus is CAN#1 of the commanding unit (ADR 014). In the quadrotor configuration it uses FDCAN1 on the Primary and on the Monitor. CAN#2 (FDCAN2) carries GNSS, Remote ID and other low-speed devices (ADR 015); the external CAN port of ADR 010 is removed (ADR 014).
- GNSS and Remote ID are on CAN#2 (ADR 015).
- The PWM outputs use 4 timer channels on each of the Primary and the Secondary; the STM32H735ZG (ADR 012) has enough timers. Pin assignment is part of ADR 012 check C1.
- Mixing CAN and analog ESCs in one aircraft (for example, CAN on one unit and PWM on the other in an octocopter) is not excluded by this ADR, but it is not a planned configuration.
- The FCH as a whole is not changed by the choice of MAVLink: MAVLink 2 is already the ground-station and payload protocol (ADR 006, ADR 008).

### Open items
1. **Quadrotor: motor command after a Primary failure** (most important). Because the PWM outputs are not a backup path into CAN ESCs (section 5.4), the external switching box is outside the scope of the FCH requirement set, and the Monitor's CAN#1 TX is not wired (ADR 014), the options within the FCH are: (a) connecting the Secondary to the ESC bus with gated TX, or (b) accepting flight termination as the only response to a Primary failure. Each option must be checked against ADR 002, ADR 010 and the L0 single-failure requirements.
2. **Enforcing the transmit rules**: how the Monitor is made listen-only. Recommended: transceiver silent mode (for example the S pin of the TJA1051 recommended in ADR 010) held in hardware, plus FDCAN bus-monitoring mode. Also how the Primary's TX is disabled when the Monitor declares the Primary failed (Monitor command lines, ADR 010). *ADR 014: closed for the Monitor (TX not wired, plus FDCAN bus-monitoring mode); the disabling of the Primary's TX remains open.*
3. **MAVLink tunnel usage**: `tunnel.Broadcast` (2010, 60 B) or `tunnel.Targetted` (3001, 120 B, per-node addressing); channel and target-node assignment; MAVLink system and component IDs for nodes on the ESC bus; whether tunnel traffic is allowed in flight or only on ground / in maintenance mode; and the tunnel frame budget (200 frames/s proposed).
4. **ESC tunnel support**: confirm with the ESC supplier whether `uavcan.tunnel` and MAVLink are supported. If they are not, define the Primary's MAVLink-to-ESC parameter translation.
5. **Node-ID allocation**: static node IDs are recommended for all nodes on the ESC bus, with no dynamic node allocation in flight. The node-ID plan must be consistent with the ESC index (RawCommand array index = `esc_index`) and with the VL-series ID groups, if the VL-series is used.
6. **Rates and priorities**: RawCommand rate (400 Hz proposed), `esc.Status` rate (50 Hz proposed), `StatusExtended` rate, NodeStatus period, and the DroneCAN priority assigned to each.
7. **Hexarotor**: a six-motor layout (about 1908 frames/s on one bus at the proposed rates, 8 nodes) is within the limits but with little margin; decide whether it is a supported configuration and, if it is, whether it uses one bus or a 3 + 3 split like the octocopter. *ADR 014: the 6 node ports of CAN#1 allow a hexarotor on one bus (6 ESCs + Primary + Monitor = 8 nodes); whether it is supported remains open.*
8. **Topology and termination**: linear trunk with short stubs (ISO 11898 practice) or the T/star topology that the V-series manual allows; location of the two 120 Ω terminations; harness routing and connector type at the ESCs; protection on the bus +5 V, if any. *Moved to ADR 014 (8 interconnected CAN#1 connectors; ADR 014 open item 2).*
9. **ESC product selection** (ADR 003 open item 1): the choice of standard DroneCAN types favors ESCs that implement 1030/1034, such as the T-MOTOR V-series.
10. **Monitor checks**: which comparisons the Monitor makes on the observed RawCommand and Status (command freshness, range, agreement with its own computed command) and the response to each. In the octocopter configuration, this includes comparing the commands on the two buses.
11. **Octocopter: command coordination between the Primary and the Secondary**. Options: (a) each unit runs the full control law and outputs its half of the mixer, with the Monitor checking that the two agree; (b) the Monitor relays a shared state or reference over Links A and B (adds latency); (c) a defined control allocation that tolerates differences between the halves. Includes how mode changes and arming are synchronized.
12. **Octocopter: motor-to-bus split and frame layout** (flat octo or coaxial X8): which motors are on bus P and which on bus S, so that each set of 4 is controllable in roll, pitch and yaw; the thrust margin on 4 motors at maximum take-off mass; and the controlled-emergency-landing performance with 4 motors (descent rate, control margin, time to land).
13. **Octocopter: hardware provision**: whether the FCH hardware provides the Secondary's ESC CAN port and the Monitor's second listen-only input in all builds (unused in the quadrotor configuration) so that the octocopter needs no hardware change. Recommended. *ADR 014: closed for the ESC ports (every unit has CAN#1 with 6 node ports); the Monitor's second listen input remains open (ADR 014 open item 1).*
14. **Octocopter: failures within one set**: the response to a single motor or ESC failure (7 motors remaining) — continue, return home, or controlled emergency landing — and whether the remaining motors on the affected bus keep running.
15. **PWM signal parameters**: pulse range (for example 1000 to 2000 µs), frame rate (for example 50 to 490 Hz; the V-series accepts 50 to 500 Hz), timer resolution, output level (3.3 V or 5 V), buffering and protection, and the connector. The **output state at power-up, in reset and when the unit is unpowered** must be "no pulses" (or a defined minimum pulse) so that a failed unit cannot command thrust.
16. **RPM feedback details**: sensor or signal type (ESC tachometer or telemetry output, Hall, optical, or phase-voltage sensing), pulses per revolution (motor pole count), speed range and resolution, signal level and protection, connector, and whether RPM feedback is also used with CAN ESCs (which already report speed in `esc.Status`).
17. **Use of RPM feedback**: thresholds and timing for detecting a stopped, stalled or slow motor by comparing command and speed; the response; and whether the measured speeds are sent to the Monitor over Links A and B for its health decision.

## Alternatives

These were assessed by the author of this ADR for review and were not stated by the decision maker.

### Alternative 1: Shared CAN bus for ESCs, GNSS and Remote ID
- **Pros**: one CAN controller per unit for all DroneCAN devices; fewer harnesses.
- **Cons**: non-critical devices (Remote ID) and sensors share the flight-critical bus (L0-FCH-CRT-0010); more nodes and traffic (8-node and 2400 frames/s limits); a fault in any device affects the motors.

### Alternative 2: Primary, Secondary and Monitor all on the ESC bus
- **Pros**: the Secondary or the Monitor could take over motor commands after a Primary failure (with gated TX).
- **Cons**: creates a Primary–Secondary physical path, against ADR 010; needs hardware arbitration of the throttle transmitter; a faulty transceiver in any of the three units can disturb the bus.

### Alternative 3: Two ESC buses for the quadrotor (2 motors on each)
- **Pros**: one bus fault removes only half the motors; halves the load per bus. (Adopted for the octocopter in Decision section 4.)
- **Cons**: contradicts "all motors on the same bus"; uses another FDCAN controller; for a quadrotor, losing 2 motors is still a loss of control, so the second bus adds no safety benefit.

### Alternative 4: Octocopter with all 8 motors on one Primary bus
- **Pros**: one bus and one commanding unit; no coordination between the Primary and the Secondary.
- **Cons**: exceeds the V-series frame-rate limit and node recommendation at the proposed rates (see the bus load estimate); the bus and the Primary remain common points of failure for all motors, so the motor redundancy of the octocopter is not usable after a bus or Primary failure.

### Alternative 5: MAVLink on a separate interface (no tunnel)
- **Pros**: no non-real-time traffic on the ESC bus; simpler bus-load analysis.
- **Cons**: ESC configuration needs a separate tool or harness, or Primary translation to the ESC's own parameter messages; no MAVLink passthrough to devices on the ESC bus.

### Alternative 6: PWM as a second throttle path into CAN ESCs (ADR 003 intent)
- **Pros**: each CAN ESC gets an independent point-to-point backup path, which could cover a CAN bus or Primary failure in the quadrotor.
- **Cons**: needs CAN/PWM switchover logic and ESC throttle-priority settings that are not fully documented (ADR 003); two command paths into one ESC can disagree; the PWM-port behavior of the V-series in CAN mode is unconfirmed. Not selected by the decision maker.

### Alternative 7: Actuator switching and voting inside the FCH
- **Pros**: one item to install; the Monitor's health decision could drive the selection directly.
- **Cons**: puts selection hardware in the path of every motor inside the FCH, joins the Primary and Secondary outputs in one circuit (against the independence of ADR 010), and makes the switch part of every configuration even when it is not needed. Not selected: switching, if needed, is a separate box outside the scope of the FCH requirement set.

### Alternative 8: Monitor reads back the PWM outputs
- **Pros**: the Monitor would check analog motor commands independently, as it does on the CAN bus; improves fault coverage.
- **Cons**: needs 8 more buffered input-capture channels and wiring from both power domains into the Monitor, with isolation (ADR 010). Not selected by the decision maker.

## Affected Functions

High-Level Functions:
  - HLF-001: Provide Stability & Control
  - HLF-007: Provide Health and Status Reporting
  - HLF-008: Provide Health Monitoring
  - HLF-009: Provide Emergency & Failsafe Management

Low-Level Functions:
  - LLF-HLF-001-04: Control Throttle and Thrust
  - LLF-HLF-007-01: Generate Telemetry Packets
  - LLF-HLF-008-02: Monitor Component Performance
  - LLF-HLF-008-03: Detect Failures
  - LLF-HLF-008-04: Isolate Failures
  - LLF-HLF-008-06: Collect Diagnostic Data
  - LLF-HLF-009-03: Detect Failover Conditions
  - LLF-HLF-009-04: Execute Failover
  - LLF-HLF-009-06: Transition to Safe Mode
  - LLF-HLF-009-09: Activate Flight Termination on Critical Failure

## Related Requirements
- L0-FCH-CRT-0005: No single failure results in a catastrophic failure condition
- L0-FCH-CRT-0010: Non-safety-critical systems, equipment and payload do not adversely affect safety-critical systems
- L0-FCH-CRT-0011: No single failure results in the RPA operating outside the operational volume
- L0-FCH-CRT-0012: Failures of systems required to prevent leaving the operational volume are annunciated to the operator
- L0-FCH-CRT-0016: Probability of loss of RPA control is remote or less

## References
- ADR 002: Three-Unit Primary / Secondary / Monitor Compute Architecture
- ADR 003: Use CAN Bus with Optional PWM Output for Motor (ESC) Control in Multirotor Configurations
- ADR 004: GNSS Receiver Data Interfaces
- ADR 006: Telemetry Radio Interface
- ADR 007: Remote ID Broadcast Module Interface
- ADR 010: Inter-Processor and External Integration Interfaces
- ADR 012: Processor Selection
- ADR 014: CAN Network Architecture: Per-Unit Connector Sets, Two CAN Lines per Unit, and CAN#1 Motor-Control Ports with Listen Ports
- ADR 015: CAN#2 Low-Speed Bus for GNSS, Remote ID, Telemetry, Command Input and External Devices
- DroneCAN DSDL (master): https://github.com/dronecan/DSDL ; files `uavcan/equipment/esc/1030.RawCommand.uavcan`, `1031.RPMCommand.uavcan`, `1034.Status.uavcan`, `1036.StatusExtended.uavcan`; `uavcan/protocol/341.NodeStatus.uavcan`; `uavcan/tunnel/2010.Broadcast.uavcan`, `2011.SerialConfig.uavcan`, `3001.Targetted.uavcan`, `63.Call.uavcan`, `Protocol.uavcan`
- ArduPilot developer docs, CAN bus: https://ardupilot.org/dev/docs/can-bus.html (ESC output uses 1030.RawCommand; this page does not describe MAVLink tunneling)
- DroneCAN: https://dronecan.github.io ; libcanard: https://github.com/dronecan/libcanard
