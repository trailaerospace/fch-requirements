# ADR 004: GNSS Receiver Data Interfaces (CAN/DroneCAN primary, UART fallback and high-end receivers)

Date: 2026-12-06

## Status
Proposed. Bus assignment amended by ADR 015 (2026-12-07): DroneCAN GNSS receivers are on CAN#2 of the unit they serve.

## Context

The FCH needs a GNSS position and velocity source (HLF-002, LLF-HLF-002-01 "Process GPS Position"). The compute units of ADR 002 contain an IMU, a barometer and a magnetometer but no GNSS receiver, and ADR 002 leaves the position source open. The FCH must work with low-cost commercial receivers and with high-end receivers, so the physical and logical interface to the receiver must be chosen. Time alignment of the GNSS data is handled separately in ADR 005.

### Key Requirements
- **L0-FCH-CRT-0001**: RPAS indicates RPA lateral position to the pilot within ±10 m in controlled airspace
- **L0-FCH-CRT-0002**: RPAS indicates RPA altitude to the pilot within ±16 m in controlled airspace

### Design Constraints
- Three compute units (ADR 002), each of which may need position data; the position-source arrangement is an open item there.
- The ESC interface is a CAN bus using DroneCAN-based protocols (ADR 003); a CAN GNSS receiver would share the CAN physical layer and node-ID space with it unless a separate bus is used.
- Interface list requested by the user: CAN, PPS, and UART as a fallback.

### Receiver information

**Sources** (retrieved 2026-12-06):

| Short name | Source |
|---|---|
| Holybro RTK page | https://holybro.com/collections/h-rtk-gps/products/dronecan-h-rtk-f9p-rover (DroneCAN H-RTK F9P Rover, product page) |
| PX4 M8N page | https://docs.px4.io/v1.18/en/dronecan/holybro_m8n_gps (Holybro DroneCAN M8N GPS, PX4 Guide v1.18). Parts of this page refer to an "ARK GPS board" (copied text); the specification table is for the Holybro module. |
| NovAtel ROS driver page | https://docs.ros.org/en/jazzy/p/novatel_oem7_driver/doc/getting_started/hardware_setup.html. The docs.ros.org site returned an anti-bot challenge page, so the same document was read from the driver's source repository (`novatel/novatel_oem7_driver`, branch `jazzy`, `src/novatel_oem7_driver/doc/getting_started/hardware_setup.rst`). |
| OEM7 manual | https://docs.novatel.com/OEM7/Content/PDFs/PreviousVersions/OEM7_Installation_Operation_Manual_v16.pdf (OEM7 Installation and Operation User Manual v16, OM-20000168, May 2021, firmware 7.08.01). This is a previous version of the manual; check the current version before the design is frozen. |

**Candidate receivers.**

| | Holybro DroneCAN H-RTK F9P Rover | Holybro DroneCAN M8N | NovAtel OEM7 family |
|---|---|---|---|
| Class | Commercial, high-precision (RTK) | Commercial, low cost | High-end (OEM719, OEM729, OEM7600, OEM7700, OEM7720) |
| GNSS receiver | u-blox ZED-F9P | u-blox NEO-M8N | NovAtel OEM7 (multi-frequency, multi-constellation) |
| Host interface | DroneCAN, 1 Mbit/s | DroneCAN, 1 Mbit/s | LVCMOS UART (COMx), USB, Ethernet (except OEM719), CAN (J1939 / NMEA2000), plus PPS and event signals |
| Constellations / bands | BeiDou, Galileo, GLONASS, GPS/QZSS; B1I, B2I, E1B/C, E5b, L1C/A, L1OF, L2C, L2OF | 2 concurrent (GPS + GLONASS default); GPS L1C/A, GLONASS L10F, BeiDou B1I, Galileo E1B/C; SBAS WAAS, EGNOS, MSAS, QZSS | GPS L1 C/A, L1C, L2C, L2P, L5; GLONASS; BeiDou; Galileo; NavIC; QZSS; SBAS (OEM719 list; OEM7720 has dual antenna inputs) |
| Accuracy (as published) | 3D fix 1.5 m; RTK 0.01 m | 2.5 m; speed 0.05 m/s | OEM719: single point L1 1.5 m RMS, L1/L2 1.2 m RMS, SBAS 60 cm, DGPS 40 cm, RTK 1 cm + 1 ppm RMS, velocity < 0.03 m/s RMS, time 20 ns RMS (excluding RF/antenna delay). The manual states all position and velocity RMS values are horizontal. |
| Update rate | Raw 20 Hz max; RTK 8 Hz max (DroneCAN, "up to 8 Hz") | 5 Hz default, 10 Hz max | Measurements and position up to 100 Hz |
| Time to first fix | Cold ≤ 29 s, hot ≤ 1 s | Cold about 26 s | OEM719: hot < 20 s, cold < 39 s |
| Other sensors | Magnetometer BMM150 or IST8310; LED | Magnetometer BMM150; LED | (receiver card only; SPAN GNSS+INS capable) |
| Module processor | STM32G473, 170 MHz, 512 KB flash, 96 KB RAM; firmware upgradeable with the DroneCAN GUI Tool | STM32G4, 170 MHz, 512 KB flash | (not applicable) |
| Supply | 4.75 to 5.25 V, about 250 mA | 4.7 to 5.2 V, < 200 mA at 5 V | OEM719: 3.3 V ±5 % (receiver card; antenna LNA power is internal) |
| Temperature | -20 to 85 °C | -40 to 80 °C | see per-model specification in the manual |
| Size / mass | Ø80 x 20 mm, 123 g | Ø54 x 14.5 mm, 36 g | board-level products |
| PPS output | Not listed on the product page | Not listed on the specification | Yes (see ADR 005) |
| UART | Not exposed on the Rover model (the Helical model exposes UART2 for moving baseline/heading) | Not listed | Yes |
| Price at retrieval | about USD 205 | - | - |

**DroneCAN receivers (Holybro).**
- DroneCAN is stated to be more robust against electromagnetic interference than UART, to not occupy a flight-controller serial port, and to allow several CAN devices on the same bus through a hub or splitter (both Holybro pages).
- Connection: Pixhawk-standard 4-pin JST GH cable (M8N, connector GHR-04V-S).
- PX4 configuration (M8N page): enable the DroneCAN driver (`UAVCAN_ENABLE` = 2 for dynamic node allocation, or 3 if DroneCAN ESCs are also used), enable the GPS, compass and barometer subscriptions, set `CANNODE_TERM` = 1 if the module is the last node on the bus, and set sensor offsets (`SENS_GPS0_OFFX/Y/Z`) when the module is not at the centre of gravity. GPS data arrives at 5 Hz. In PX4 the module will not boot without an SD card in the flight controller (PX4-specific behavior).
- The pages do not list the DroneCAN message types; the standard DroneCAN GNSS messages are defined in the DroneCAN specification (https://dronecan.github.io) and must be verified against the receiver firmware. The ESC manuals in ADR 003 reference the open-source libcanard stack.

**NovAtel OEM7 receivers.**
- Serial: COM1 to COM3 on the OEM719 and OEM729, COM1 to COM5 on the OEM7600, OEM7700 and OEM7720. COM ports are LVCMOS (3.3 V level) and need an interface circuit to talk to RS-232 devices; the exception is COM1 on the OEM729, which uses RS-232 levels and can be switched to RS-422. Defaults 9600 bit/s, 8N1, no handshaking; supported rates 2400 to 460800 bit/s. The manual recommends at least 115200 bit/s for GNSS-only and 230400 bit/s for GNSS+INS logging.
- USB 2.0 full-speed with three virtual serial ports. The manual states USB communications are not suitable for use in vehicles.
- Ethernet 10/100 on all models except the OEM719 (TCP, UDP, NTRIP client and server). The manual states the Ethernet ports are SELV circuits suitable for connection within a building only.
- CAN: **J1939 and NMEA2000, not DroneCAN.** Two CAN ports on the OEM7 cards (one on the OEM7500), up to 1 Mbit/s (250, 500 or 1000 kbit/s); external CAN transceivers and bus termination are required; CAN is disabled by default and must be configured (`J1939CONFIG`, `CANCONFIG`, `CCOMCONFIG`); the receiver must claim a J1939 address before any message is sent or received (outgoing messages are discarded until then). J1939 is used for corrections and NovAtel messages (both directions); NMEA2000 is transmit-only and supports PGNs 126992 (system time), 129025 (position rapid update), 129026 (COG and SOG rapid update), 129027 (position delta, high precision), 129029 (GNSS position) and 129551 (GNSS differential signal). On the OEM719 the CAN1 pins are shared with the VARF and Event2 signals.
- Commands and logs (`LOG`, `SERIALCONFIG`, `SAVECONFIG`, ...) are defined in the OEM7 Commands and Logs Reference Manual, which was not among the provided documents.
- The NovAtel ROS driver supports RS-232 (a level shifter may be needed), USB virtual serial ports, Ethernet and Wi-Fi. It does **not** support CAN: the integrator must provide a bridge to a serial or IP interface.
- Timing signals: PPS output, Event inputs, position-valid output (see ADR 005).

## Decision

The FCH will provide the following GNSS receiver interfaces:

1. **CAN (DroneCAN) as the primary interface for commercial and low-cost receivers.** Holybro DroneCAN modules (H-RTK F9P Rover, M8N) are the reference receivers for this interface. The FCH acts as a DroneCAN node, receives GNSS (and, where provided, compass) data over the bus, and tolerates multiple CAN devices on the bus.
2. **UART (3.3 V LVCMOS) as the fallback interface and as the interface for high-end receivers.** The NovAtel OEM7 family is the reference receiver for this interface, using the OEM7 serial logs at 115200 bit/s or higher (up to 460800 bit/s). An external RS-232/RS-422 transceiver is placed on the UART where the receiver needs it.
3. **A PPS input**, decided in ADR 005.

The following are **not part of the baseline**:
- NovAtel receivers over CAN (J1939 / NMEA2000), because they use a different protocol from DroneCAN;
- USB and Ethernet interfaces to the receiver (see Alternatives).

The following are **not decided here** (see Open items): which compute units connect to which interface, the GNSS data protocol used on the UART (the NovAtel log set, and the protocol for any other receiver on UART), the bus assignment of the GNSS CAN node, receiver redundancy, and update rates.

## Consequences

### Positive
✅ Supports both targets: low-cost commercial modules through DroneCAN, and high-end NovAtel receivers (RTK, multi-frequency, up to 100 Hz) through UART.
✅ A DroneCAN receiver is a bus broadcast, so every compute unit on the bus can receive the same GNSS data without extra wiring or serial ports.
✅ DroneCAN modules integrate the compass with the GNSS receiver on a 4-wire connection and can have their firmware upgraded in the field.
✅ The same DroneCAN software stack (libcanard, referenced in the ESC manuals) can serve both the ESCs (ADR 003) and the GNSS receiver.
✅ UART is a simple point-to-point interface with a clear fallback role: it can work with receivers that have no DroneCAN support and is independent of the CAN bus.
✅ All three receivers publish single-point horizontal accuracy (1.2 to 2.5 m) well inside the ±10 m figure of L0-FCH-CRT-0001.

### Negative
⚠️ **The CAN bus becomes a shared resource.** GNSS data on the same bus as the ESCs (ADR 003) adds traffic and a common failure path; the V-series ESC manual limits total traffic to 2400 frames/s at 1 Mbit/s and recommends at most 8 nodes per bus. A separate bus for GNSS and compass is an option. *(ADR 013: the ESC bus is dedicated to the ESCs, so GNSS is not on it; this concern now applies only to the GNSS/Remote ID bus.)* *(ADR 015: on CAN#2, GNSS shares the bus with Remote ID, CAN telemetry and command-input devices and external devices; see ADR 015 open item 5.)*
⚠️ **High-end and commercial receivers use different protocols and interfaces**, so the FCH needs two receiver drivers (DroneCAN and NovAtel serial logs) with a common internal GNSS data format.
⚠️ **A UART receiver is point-to-point.** With three compute units, one receiver can serve only one unit unless the serial data is split or each unit has its own receiver, which affects cost, mass and the independence of the units (ADR 002).
⚠️ **NovAtel CAN does not fit the DroneCAN bus.** If the NovAtel receiver is ever put on CAN, it speaks J1939/NMEA2000 (transmit-only NMEA2000 position messages), needs its own address claim, and should not be mixed with DroneCAN traffic without analysis.
⚠️ The OEM7 COM ports are 3.3 V LVCMOS with no ESD protection on the card (OEM719 specification), so the FCH connector side needs protection and level conversion; the NovAtel manual gives example protection circuits.
⚠️ **Published accuracy is not installed accuracy.** The receiver figures are horizontal, under typical conditions, with different statistical bases (RMS, unspecified). Vertical accuracy is not given in the provided documents, so margin against L0-FCH-CRT-0002 (±16 m altitude) cannot be shown from them (the barometer on each compute unit may contribute).
⚠️ **Update rates differ**: 5 to 8 Hz for the Holybro modules over DroneCAN versus up to 100 Hz for NovAtel; the navigation filter (LLF-HLF-002-03) must handle both.
⚠️ The NovAtel manual used is v16 (2021); newer firmware or manual versions may differ.

### Neutral
- The Holybro modules are from one supplier and are based on u-blox receivers; they are examples of the DroneCAN class, not a supplier decision.
- Moving-baseline heading (the Helical model's UART2) is not considered here.
- The compass in the GNSS module is separate from the magnetometers inside the compute units (ADR 002); how they are used is open.

### Open items
1. **Receiver-to-unit mapping**: which compute unit(s) connect to which GNSS interface, whether there is one receiver or more than one (redundancy), and how the Monitor obtains GNSS data (ADR 002 open item 6).
2. **CAN bus assignment**: whether the GNSS node shares the ESC CAN bus (ADR 003) or has its own bus; termination and connector arrangement. *ADR 013: closed for the ESC bus. GNSS is not on the dedicated ESC bus and needs its own CAN bus; termination, connectors and the units on that bus remain open.* *ADR 015: DroneCAN GNSS receivers are on CAN#2 (low speed) of the unit they serve; each unit has its own CAN#2. Bit rate ("low speed" vs the Holybro 1 Mbit/s default) is ADR 015 open item 1.*
3. **UART protocol**: the NovAtel log set and binary/ASCII format to be parsed, rates, and the protocol for any non-NovAtel receiver on UART (the provided documents do not describe u-blox protocols). The OEM7 Commands and Logs Reference Manual is needed.
4. **Receiver selection per class**: confirm the NovAtel model (OEM719, OEM729, OEM7600, OEM7700 or OEM7720), connector and mass/size, and the supply (3.3 V card vs enclosure).
5. **Message set and rate on DroneCAN**: the DroneCAN GNSS messages and rates used, and how position accuracy (covariance, fix type) is conveyed to the navigation filter.
6. **UART electrical interface**: level conversion, protection and connector (3.3 V LVCMOS, RS-232 or RS-422).
7. **Vertical accuracy and statistics**: how receiver specifications are turned into a position accuracy requirement with a confidence level (L0-FCH-CRT-0001/0002 open items).
8. **Loss-of-GNSS behavior**: fallback to inertial/barometric navigation and the handling of an invalid or spoofed solution (HLF-002, HLF-009).
9. **Microcontroller peripherals**: CAN FD and UART availability is budgeted in ADR 010 and the processor is selected in ADR 012; pin assignment remains open there.

## Alternatives

These were assessed by the author of this ADR for review and were not stated by the decision maker.

### Alternative 1: UART only
- **Pros**: one interface for all receivers; independent of the CAN bus; simplest hardware.
- **Cons**: the Holybro modules in the provided documents are DroneCAN-only (the Rover has no UART); uses one serial port per receiver per unit; no multi-drop sharing between the three units.

### Alternative 2: DroneCAN only
- **Pros**: one interface; easy to share between units; no serial ports used.
- **Cons**: the NovAtel receivers do not speak DroneCAN, so the high-end option would be lost; no fallback independent of the CAN bus.

### Alternative 3: NovAtel over CAN (J1939 / NMEA2000)
- **Pros**: the same physical CAN layer as the commercial receivers; no extra serial port.
- **Cons**: different protocol from DroneCAN; NMEA2000 is transmit-only and limited to the listed PGNs; a different configuration process (address claim); the NovAtel ROS driver does not support CAN, and the details of the PGN content are in the NMEA2000 specification, which is purchased separately.

### Alternative 4: USB or Ethernet to the NovAtel receiver
- **Pros**: higher data rates than UART; Ethernet adds NTRIP and remote configuration.
- **Cons**: the manual states USB is not suitable for use in vehicles and Ethernet ports are for connection within a building only; adds interface hardware to the FCH.

## Affected Functions

High-Level Functions:
  - HLF-002: Provide Navigation Solution
  - HLF-009: Provide Emergency & Failsafe Management

Low-Level Functions:
  - LLF-HLF-002-01: Process GPS Position
  - LLF-HLF-002-03: Fuse Navigation Sensor Data
  - LLF-HLF-002-06: Estimate Velocity

## Related Requirements
- L0-FCH-CRT-0001: RPAS indicates RPA lateral position to the pilot within ±10 m in controlled airspace
- L0-FCH-CRT-0002: RPAS indicates RPA altitude to the pilot within ±16 m in controlled airspace

## References
- ADR 014: CAN Network Architecture: Per-Unit Connector Sets, Two CAN Lines per Unit, and CAN#1 Motor-Control Ports with Listen Ports
- ADR 015: CAN#2 Low-Speed Bus for GNSS, Remote ID, Telemetry, Command Input and External Devices
- ADR 013: Dedicated ESC CAN Bus with DroneCAN Control and MAVLink Tunneled over DroneCAN, and PWM Outputs for Analog-Input ESCs
- ADR 002: Three-Unit Primary / Secondary / Monitor Compute Architecture
- ADR 003: Use CAN Bus with Optional PWM Output for Motor (ESC) Control in Multirotor Configurations
- ADR 005: GNSS Time Synchronization Using a PPS Input
- Holybro DroneCAN H-RTK F9P Rover product page; PX4 Guide v1.18, Holybro DroneCAN M8N GPS; NovAtel OEM7 Installation and Operation User Manual v16; novatel_oem7_driver hardware setup (URLs in the sources table)
- DroneCAN: https://dronecan.github.io
