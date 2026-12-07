# ADR 010: Inter-Processor Links (Monitor-to-Primary and Monitor-to-Secondary only) and External Integration Ports

Date: 2026-12-06

## Status
Proposed. **Amended by ADR 014 and ADR 015** (2026-12-07): the external CAN port of the Primary and the Secondary is removed (external CAN devices use CAN#2); each unit, including the Monitor, has its own connector set with two CAN lines (CAN#1 motor control, CAN#2 low speed). The Link A/B interface type is an open decision in ADR 016 (UART or SPI).

## Context

ADR 002 defines three compute units: Primary, Secondary and Monitor. The Monitor compares the Primary and the Secondary and decides the health of each unit. ADR 002 leaves the inter-unit interfaces open (open item 7). This ADR defines them, and the ports that the units expose for future external systems.

Decisions given by the decision maker:
- **All three units use the same STM32 processor.**
- **The Monitor communicates with the Primary and with the Secondary separately. The Primary and the Secondary do not communicate with each other.**
- The links between units carry **digital data and discrete signals** and must be reliable.
- **The Primary and the Secondary each expose one UART, one CAN and two discrete signals** for future external system integration, for example a detect-and-avoid (DAA) system or another configurable hardware item.

### Key Requirements
- **L0-FCH-CRT-0004**: Catastrophic failure conditions are extremely improbable
- **L0-FCH-CRT-0005**: No single failure results in a catastrophic failure condition
- **L0-FCH-CRT-0010**: Non-safety-critical systems, equipment and payload do not adversely affect safety-critical systems
- **L0-FCH-CRT-0018** to **L0-FCH-CRT-0020**: detect and avoid (DAA) loss and performance requirements, for a future DAA system on the external ports

### Design Constraints
- Primary and Secondary have separate power lines; the Monitor is supplied from the logical OR of both (ADR 002). ADR 002 cites ARP94910 section 3.1.3.2 on isolation between redundant elements.
- External interfaces already assigned: CAN/DroneCAN to the ESCs (ADR 003); GNSS on CAN with a UART fallback and a PPS input (ADR 004, ADR 005); telemetry radio UART with RTS/CTS (ADR 006); Remote ID on CAN (ADR 007); payload Ethernet on one unit (ADR 008); SBUS input to every unit and LAN control (ADR 009).

### Information

**Sources** (retrieved 2026-12-06):

| Short name | Source |
|---|---|
| STM32 lists | `docs/reference_information/STM32H5_ProductsList.xlsx` and `STM32H7_ProductsList.xlsx` (ST product selector exports) |
| Pixhawk DS-009 | Pixhawk Connector Standard DS-009, https://raw.githubusercontent.com/pixhawk/Pixhawk-Standards/master/DS-009%20Pixhawk%20Connector%20Standard.pdf |

**Candidate processors (STM32 lists).** The parts that have Ethernet (needed for ADR 008) and three CAN FD controllers are:

| Family | Parts | Core / MHz | CAN FD | USART + UART (as listed) | SPI | Ethernet | Max temp. |
|---|---|---|---|---|---|---|---|
| STM32H7 | H723, H725, H730, H733, H735 | Cortex-M7, 550 | 3 | 5 + 6 (some 100-pin packages 4 + 5) | 4 to 6 | 1 x 100 Mbit/s (IEEE 1588) | 85 or 125 °C by part |
| STM32H5 | H5E4, H5E5, H5F4, H5F5 | Cortex-M33, 250 | 3 | 6 + 7 or 7 + 6 | 5 or 6 | 1 x 100 Mbit/s (IEEE 1588) | 85 to 125 °C by part |

The UART column is as given in the ST export; whether it includes low-power UARTs, and which ports have RTS/CTS pins in a given package, is to be confirmed in the datasheet.

**Connector pinouts (Pixhawk DS-009).**
- Serial ("Telemetry Port", for "any serial port"): 1 VCC +5 V, 2 TX (out) +3.3 V, 3 RX (in) +3.3 V, 4 CTS (in) +3.3 V, 5 RTS (out) +3.3 V, 6 GND; JST GH. Also used by ADR 006.
- CAN: 1 VCC +5 V, 2 CAN_H, 3 CAN_L, 4 GND; JST GH. Recommended transceivers: TJA1051TK3/118 or LTC2875; twisted wires.

**Interface options for the inter-unit data links** (assessment by the author of this ADR):

| Option | Topology | For | Against |
|---|---|---|---|
| UART, point-to-point | One link per pair | Full duplex and symmetric (either end can send); a failed unit affects only its own link; easy to isolate with a digital isolator or RS-422 transceivers; DMA; many ports available | No built-in CRC or arbitration (handled by the protocol) |
| SPI | Point-to-point | High speed | Master/slave: the slave cannot start a transfer; clock routing; no built-in framing |
| CAN FD | Shared bus | Built-in CRC and error confinement; multi-drop | A shared bus connects the Primary and the Secondary (against the decision); one stuck or babbling node can block all units; uses a CAN controller needed for external ports |
| I2C | Shared bus | Few wires | Slow; bus lock-up; shared |
| Ethernet | Switched | High speed | Only one MAC per MCU, used for the payload (ADR 008) |

## Decision

### 1. Inter-processor data links
1. **Two independent point-to-point UART links**: **Link A Monitor–Primary** and **Link B Monitor–Secondary**. Each is full duplex, uses DMA, and runs at a fixed rate in the Mbit/s range (rate set by the data budget, Open item 1). *ADR 016: the interface type (UART or SPI) is reopened as an open decision (D1); UART stands until D1 is closed.*
2. **No data link between the Primary and the Secondary.** All cross-comparison data goes through the Monitor.
3. **Link integrity by protocol**: every message carries a message ID, a sequence number, a timestamp and a CRC computed with the MCU's hardware CRC unit. A link is "healthy" only while valid, fresh messages arrive within a timeout; a missing, repeated, out-of-order or corrupt message is detected and counted. The loss of a link is treated as a failure indication for the far unit, not as a loss of the near unit.
4. **Electrical isolation**: each link crosses a **digital isolator** at the boundary between the Monitor and the Primary or Secondary power domain, so that a power or ground fault in one unit does not propagate to the Monitor or, through it, to the other unit. If the units are on separate boards, RS-422 differential transceivers are used on the link.

### 2. Inter-processor discrete signals
Between the Monitor and each of the Primary and Secondary (separate lines for each unit):

| Signal | Direction | Purpose |
|---|---|---|
| Alive (heartbeat) | Primary → Monitor; Secondary → Monitor | Toggling signal driven by the unit's main software loop, so that a stopped processor or a pin stuck high or low is detected by the Monitor |
| Monitor alive | Monitor → Primary; Monitor → Secondary | Same, so that the Primary and Secondary can detect a Monitor failure (ADR 002 open item 5) |
| Monitor command (pair) | Monitor → Primary; Monitor → Secondary | Two lines of opposite sense carrying the Monitor's response command (for example, unit disabled, return home, termination), so that a single open or short cannot create a false command. The command set is decided with ADR 002 open items 1 to 3. |

All discrete lines are isolated like the data links, have pull resistors that give the **safe state when the driving unit is unpowered or in reset**, and are read by the receiving unit with timer input capture (alive) or GPIO with debounce (commands).

### 3. External integration ports (Primary and Secondary)
Each of the **Primary and the Secondary** exposes, for future external systems such as DAA or other configurable hardware items:

| Port | Interface | Connector / pinout |
|---|---|---|
| 1 x UART | 3.3 V LVCMOS with RTS/CTS, rates up to at least 921600 bit/s where the MCU allows | JST-GH 6-pin, DS-009 serial pinout (+5 V, TX, RX, CTS, RTS, GND) |
| 1 x CAN | CAN FD controller with external transceiver, compatible with classic CAN and DroneCAN; switchable 120 Ω termination | JST-GH 4-pin, DS-009 CAN pinout (+5 V, CAN_H, CAN_L, GND) | *Removed by ADR 014: external CAN devices connect to CAN#2 (ADR 015).*
| 2 x discrete | Each configurable as input or output; buffered and protected (ESD, over-voltage, series resistance); default state at power-up is input with a defined pull | Connector to be defined |

- The Monitor exposes no external integration ports. *(ADR 014/015: the Monitor has its own connector set with CAN#1, used listen-only on the Primary's motor bus, and CAN#2 for its own low-speed devices. Whether external integration devices may use the Monitor's CAN#2 is ADR 015 open item 2.)*
- The +5 V on each port is current-limited and switchable, so an external device fault cannot pull down the unit's supply.
- **The Primary's and Secondary's external ports are separate.** An external system that needs both units connects to both through two independent ports; the two CAN ports must not be joined into one bus, and an external device must not pass data between them, because that would create a Primary–Secondary path.

### 4. Common processor and peripheral budget
All three units use the same STM32 part, chosen from the candidates above. Expected use per unit:

| Peripheral | Primary / Secondary | Monitor |
|---|---|---|
| CAN FD (3) | CAN#1 motor control (ADR 013, ADR 014: Primary always; Secondary only in the octocopter configuration); CAN#2 low speed (ADR 015: GNSS, Remote ID, CAN telemetry and command input, external devices); third controller not assigned | CAN#1 listen-only, TX not wired (ADR 014); CAN#2 low speed (ADR 015); third controller: possible second listen input for the octocopter (ADR 014 open item 1) |
| UART | Link to Monitor (1); SBUS in (ADR 009); GNSS fallback (ADR 004); telemetry radio on the unit that hosts it (ADR 006); external UART port (1); debug console | Links A and B (2); SBUS in (ADR 009); debug console |
| Ethernet (1) | Payload LAN on the Primary only (ADR 008 section 7); Secondary not connected to the LAN | - |
| GPIO / timers | Alive out, Monitor alive in, command pair in; 2 external discretes; PPS in (ADR 005); PWM out (ADR 003) | 2 alive in, 2 alive out, 2 command pairs out; PPS in |

## Consequences

### Positive
✅ **Fault containment**: a failed Primary or Secondary can disturb only its own link to the Monitor; there is no shared inter-processor bus that a single faulty node could block.
✅ **The Primary and the Secondary are kept independent** as ADR 002 intends: no data path, separate power, and isolated links.
✅ Dynamic alive signals in both directions let each unit detect a stopped or stuck partner independently of the data link, and give the Primary and Secondary a way to detect a Monitor failure.
✅ The command pair makes a false Monitor command from a single wiring or driver fault unlikely.
✅ UARTs are plentiful on all candidate parts, and the same design serves all three units.
✅ The external ports use the same Pixhawk DS-009 connectors as the telemetry radio, so off-the-shelf DAA and DroneCAN devices can be connected without new cables.
✅ Each external system can be connected to both the Primary and the Secondary through separate ports, giving redundancy without a shared path.

### Negative
⚠️ **The Monitor is the only path between the Primary and the Secondary.** All comparison data depends on both Monitor links; a Monitor failure removes cross-comparison (already noted in ADR 002 as "a single point of detection").
⚠️ **Shared external buses can still connect the Primary and the Secondary.** If both units are on the same ESC CAN bus (ADR 003), GNSS/Remote ID bus (ADR 004, ADR 007) or LAN (ADR 008), a physical path exists. The rule "no Primary–Secondary communication" must then be enforced by configuration and software (no messages addressed between them), or the buses must be separated; this needs a decision. *(ADR 013: the ESC bus is closed out; the Secondary is not on the quadrotor ESC bus, and in the octocopter each unit has its own ESC bus. ADR 014/015: each unit has its own CAN#2, never joined with another unit's, so CAN no longer connects them. The LAN remains open.)*
⚠️ **CAN controllers are fully used** on the Primary and Secondary if the GNSS/Remote ID bus is separate from the ESC bus: ESC, GNSS/Remote ID and the external CAN port take all three. No spare CAN is left. *(ADR 013: in the quadrotor configuration the Secondary does not use a controller for the ESC bus; in the octocopter it does. On the Monitor, the octocopter's two listen-only ESC inputs plus a GNSS bus use all three.)*
⚠️ **Identical processors share common-mode failures** (silicon errata, compiler and libraries, the same software errors in shared code). ADR 002 lists dissimilarity as open item 10; this decision makes it more important for L0-FCH-CRT-0004/0005.
⚠️ Isolators add parts, power and propagation delay to every link and discrete.
⚠️ **External ports are an entry point for faults.** Equipment on them is not yet defined; L0-FCH-CRT-0010 applies to anything not safety-critical, and a DAA system that is safety-critical will need its own analysis.
⚠️ The UART link has no hardware arbitration or retransmission; reliability depends on the protocol and its verification.

### Neutral
- The UART counts are taken from the ST product list; RTS/CTS and pin availability depend on the package and must be confirmed in the datasheet.
- The external discretes have no assigned function yet; their electrical levels (3.3 V, 5 V or open-drain) are to be fixed when the first user is known.

### Open items
1. **Data budget and rate** for links A and B: which data the Monitor needs from each unit (sensor data, navigation solution, commands, health), at what rate, and the resulting baud rate and latency.
2. **Message protocol**: message set, CRC polynomial and length, timeout values, and handling of link errors (counting, latching, re-admittance per ARP94910 section 3.1.3.3 f, ADR 002 open item 4).
3. **Monitor command set**: meaning of the command pair for each unit, and whether the Monitor also needs a reset or power-disable line to the Primary and Secondary (ADR 002 open items 1 to 3).
4. **Shared external buses**: whether the Primary and Secondary share the ESC CAN, GNSS/Remote ID CAN and LAN, and how the "no Primary–Secondary communication" rule is enforced. *ADR 013: closed for the ESC bus (not shared between the Primary and the Secondary); closed for CAN#2 by ADR 014/015 (separate per unit); open for the LAN.*
5. **Board partitioning**: one board or separate boards, which decides between isolators only and isolators plus RS-422 transceivers.
6. **Processor selection**: addressed in ADR 012 (STM32H735ZG, conditional on flight software size, with the STM32H5F5ZJ as fallback); pin assignment, RTS/CTS availability and dissimilarity remain open there.
7. **External discretes**: voltage level, input/output protection, connector, and default states.
8. **External device integration**: first users of the ports (DAA, others), their protocols, and the safety classification of each. *ADR 015: external CAN devices use CAN#2.*

## Alternatives

These were assessed by the author of this ADR for review and were not stated by the decision maker.

### Alternative 1: Shared inter-processor CAN FD bus
- **Pros**: built-in CRC and error confinement; one bus for all three units; multi-drop.
- **Cons**: connects the Primary and the Secondary (against the decision); one stuck or babbling node can block all inter-unit traffic; uses the CAN controller needed for the external CAN port.

### Alternative 2: SPI links with the Monitor as master
- **Pros**: higher speed than UART; the Monitor controls timing.
- **Cons**: the Primary and Secondary cannot start a transfer (urgent fault reports wait for the next poll); clock and chip-select routing across isolators; a stuck clock line stops the link.

### Alternative 3: Two links per pair (UART plus CAN FD)
- **Pros**: dissimilar redundancy between the Monitor and each unit.
- **Cons**: needs two CAN controllers on the Monitor and one more on each unit, which the budget does not allow with the external CAN ports.

### Alternative 4: Full triangle (add a Primary–Secondary link)
- **Pros**: the Primary and Secondary could compare data directly and keep comparing if the Monitor fails.
- **Cons**: against the decision; creates a direct fault path between the two units ADR 002 keeps independent.

## Affected Functions

High-Level Functions:
  - HLF-008: Provide Health Monitoring
  - HLF-009: Provide Emergency & Failsafe Management
  - HLF-012: Provide Collision Avoidance (future external DAA)

Low-Level Functions:
  - LLF-HLF-008-01: Monitor Sensor Health
  - LLF-HLF-008-03: Detect Failures
  - LLF-HLF-008-04: Isolate Failures
  - LLF-HLF-009-05: Track Redundancy Status
  - LLF-HLF-009-09: Activate Flight Termination on Critical Failure
  - LLF-HLF-012-01: Detect and Track Obstacles

## Related Requirements
- L0-FCH-CRT-0004: Catastrophic failure conditions are extremely improbable
- L0-FCH-CRT-0005: No single failure results in a catastrophic failure condition
- L0-FCH-CRT-0010: Non-safety-critical systems, equipment and payload do not adversely affect safety-critical systems
- L0-FCH-CRT-0018: Annunciated loss of the detect and avoid function is remote
- L0-FCH-CRT-0019: Un-annunciated loss of DAA function or hazardously misleading guidance is extremely remote
- L0-FCH-CRT-0020: DAA means meet the required system risk ratio for the airspace of operation

## References
- ADR 016: Inter-Processor Data Link Interface on the Card: UART or SPI (Open Decision)
- ADR 014: CAN Network Architecture: Per-Unit Connector Sets, Two CAN Lines per Unit, and CAN#1 Motor-Control Ports with Listen Ports
- ADR 015: CAN#2 Low-Speed Bus for GNSS, Remote ID, Telemetry, Command Input and External Devices
- ADR 013: Dedicated ESC CAN Bus with DroneCAN Control and MAVLink Tunneled over DroneCAN, and PWM Outputs for Analog-Input ESCs
- ADR 002: Three-Unit Primary / Secondary / Monitor Compute Architecture
- ADR 003, ADR 004, ADR 005, ADR 006, ADR 007, ADR 008, ADR 009 (external interfaces in the peripheral budget)
- STM32H5 and STM32H7 product lists (docs/reference_information); Pixhawk Connector Standard DS-009 (URL in the sources table)
