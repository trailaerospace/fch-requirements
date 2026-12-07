# ADR 015: CAN#2 Low-Speed Bus for GNSS, Remote ID, Telemetry, Command Input and External Devices

Date: 2026-12-07

## Status
Proposed

## Context

ADR 014 gives each compute unit (Primary, Secondary, Monitor) two CAN lines on its own connector set. CAN#1 is for motor control. **CAN#2 is for low-speed use.** Before this ADR, the non-motor CAN uses were spread over several ADRs, with the bus left open in each:
- ADR 004: DroneCAN GNSS receivers (Holybro H-RTK F9P Rover, M8N) as the primary GNSS interface; bus assignment open (ADR 004 open item 2).
- ADR 007: DroneCAN Remote ID module as the primary interface; bus assignment open (ADR 007 open item 3).
- ADR 006: telemetry radio over UART (MAVLink 2); SiK radios have no CAN interface.
- ADR 009: command input over the LAN (MAVLink `MANUAL_CONTROL`) with SBUS as fallback.
- ADR 010: an external CAN port on the Primary and the Secondary for future systems (DAA and others), now removed by ADR 014.

The decision maker has decided that **CAN#2 is used for low-speed traffic: GPS, telemetry and command input**. CAN-capable telemetry and command-input devices are **in addition to** the existing UART telemetry (ADR 006) and SBUS/LAN command input (ADR 009), which stay. External CAN devices use CAN#2 instead of a separate port.

### Key Requirements
- **L0-FCH-CRT-0005**: No single failure results in a catastrophic failure condition
- **L0-FCH-CRT-0010**: Non-safety-critical systems, equipment and payload do not adversely affect safety-critical systems
- **L0-FCH-CRT-0011**: No single failure results in the RPA operating outside the operational volume
- **L0-FCH-CRT-0016**: Probability of loss of RPA control is remote or less

### Design Constraints
- No Primary–Secondary data path (ADR 010); the CAN#2 buses of the Primary and the Secondary must not be joined.
- The Holybro DroneCAN GNSS modules run DroneCAN at 1 Mbit/s (ADR 004).
- The Remote ID module exchanges DroneCAN OpenDroneID messages; traffic is about one LOCATION message per second and other messages every 1 to 3 s (ADR 007).
- MAVLink can be carried over DroneCAN with `uavcan.tunnel.Broadcast` (2010, up to 60 bytes per message) or `uavcan.tunnel.Targetted` (3001, up to 120 bytes), protocol `MAVLINK2 = 1` (ADR 013, from the DroneCAN DSDL).

### Telemetry over CAN: load estimate (author's estimate, not from a source)
A tunnel message carries about 6 bytes of MAVLink per CAN frame (Broadcast: 62 bytes + 2-byte CRC in 10 frames; Targetted: 126 bytes + 2-byte CRC in 19 frames). A classic CAN frame is about 131 bits (up to about 160 with stuffing).

| Telemetry data rate (UART equivalent) | Bytes/s | CAN frames/s | Load at 1 Mbit/s | Load at 500 kbit/s |
|---|---|---|---|---|
| 57600 bit/s (SiK default) | 5760 | ≈ 960 | ≈ 13 to 15 % | ≈ 25 to 31 % |
| 230400 bit/s (SiK maximum) | 23040 | ≈ 3840 | ≈ 50 to 61 % | over 100 % |

Telemetry at full radio rate is therefore not "low speed" on CAN. The telemetry rate over CAN#2 must be limited, or CAN#2 must run at 1 Mbit/s with a load budget.

## Decision

1. **Each unit (Primary, Secondary, Monitor) has its own CAN#2** on its own connector set (ADR 014). The CAN#2 buses of the three units are **separate**: they are never joined to each other, directly or through a device.
2. **CAN#2 carries low-speed traffic**:
   - **GNSS receivers** with DroneCAN (ADR 004), including their integrated compass where provided;
   - the **Remote ID module** with DroneCAN (ADR 007);
   - **CAN-capable telemetry devices** (radios or bridges), **in addition to** the telemetry UART of ADR 006;
   - **CAN-capable command-input devices** (for example a CAN RC receiver), **in addition to** the LAN and SBUS inputs of ADR 009;
   - **external CAN devices** for system integration (DAA and others), replacing the external CAN port of ADR 010.
3. **Protocol**: DroneCAN, as in ADR 004 and ADR 007.
4. **CAN#2 is not used for motor control.** Motor commands are only on CAN#1 (ADR 013, ADR 014) or the PWM outputs (ADR 013).

The following are **not decided here** (see Open items): the bit rate, the devices on each unit's CAN#2, the protocol for telemetry and command input over CAN, how CAN command input fits the ADR 009 arbitration, the number of CAN#2 connectors, and termination.

## Consequences

### Positive
✅ **Motor bus kept free of sensors and non-critical devices.** GNSS, Remote ID, telemetry, command-input and external devices are all on CAN#2, so a fault in any of them cannot disturb CAN#1. This supports L0-FCH-CRT-0010 for the motor bus and closes the ESC-bus part of ADR 004 open item 2 and ADR 007 open item 3.
✅ **Unit independence.** Each unit has its own CAN#2, so each unit can have its own GNSS receiver (ADR 002 gives each unit its own sensors), and a CAN#2 fault affects only one unit.
✅ **One DroneCAN stack** serves CAN#1 and CAN#2 (libcanard; ADR 004, ADR 013).
✅ **CAN options for telemetry and command input** without losing the UART and SBUS interfaces, so a CAN-capable radio or receiver can be used where one is available.
✅ **External integration without a third CAN line**: external devices use CAN#2, which frees an FDCAN controller (ADR 014).

### Negative
⚠️ **CAN#2 now mixes safety-relevant and non-safety-critical devices.** GNSS (needed for position and containment) and CAN command input share the bus with the Remote ID module and external devices (DAA, others). A failed Remote ID module or external device that loads, babbles on or bus-offs CAN#2 can take down GNSS and CAN command input on that unit. This must be shown not to affect safety-critical functions (L0-FCH-CRT-0010), or such devices must be limited to particular units or connectors (Open item 5). The effect is limited to one unit because the CAN#2 buses are separate.
⚠️ **Telemetry at high rates is not low-speed traffic.** At 230400 bit/s, MAVLink over the DroneCAN tunnel needs about 3840 frames/s, which is about half of a 1 Mbit/s bus and more than a 500 kbit/s bus can carry (see the estimate above). Telemetry over CAN#2 must be rate-limited (Open item 3).
⚠️ **Command input over CAN adds a third command source.** ADR 009 defines arbitration between SBUS (priority) and LAN only. A CAN command-input source must be added to the validity and arbitration rules (Open item 4).
⚠️ **One device, several units.** A CAN#2 device is on one unit's bus only. A GNSS receiver, radio or Remote ID module that must serve more than one unit needs one connection per unit (a device with several CAN ports) or one device per unit. This is the same point-to-point limitation as the UART in ADR 006.
⚠️ **The Monitor now has external CAN connectors.** ADR 010 states that the Monitor exposes no external integration ports. With CAN#2 on its connector set, the Monitor can have its own devices (for example its own GNSS). Whether external integration devices may be connected to the Monitor's CAN#2 must be decided (Open item 2).
⚠️ **"Low speed" and the GNSS receivers.** The Holybro DroneCAN modules run at 1 Mbit/s. If CAN#2 runs at a lower bit rate, every device on it must support that rate (Open item 1).

### Neutral
- Remote ID traffic is low (ADR 007). GNSS traffic depends on the message set and rate (ADR 004 open item 5), at 5 to 10 Hz for the Holybro modules.
- NovAtel receivers use J1939/NMEA2000 on CAN, not DroneCAN (ADR 004). They stay on UART and are not connected to CAN#2.

### Open items
1. **Bit rate** of CAN#2 ("low speed"): 1 Mbit/s (Holybro default) or lower (500 or 250 kbit/s); every CAN#2 device must support the chosen rate.
2. **Device allocation per unit**: which unit(s) have a GNSS receiver on CAN#2 (ADR 004 open item 1), which unit has the Remote ID module (ADR 007), which unit(s) have CAN telemetry or command-input devices, and whether external devices may be connected to the Monitor's CAN#2 (recommended: no, to keep the Monitor independent).
3. **Telemetry over CAN#2**: device type (CAN-capable radio or CAN-to-serial bridge), protocol (recommended: MAVLink 2 tunneled over DroneCAN, as on CAN#1 in ADR 013), tunnel message (Broadcast or Targetted), and the rate limit or bus-load budget.
4. **Command input over CAN#2**: device and protocol, and how a CAN source fits the ADR 009 validity rules and arbitration (SBUS priority, LAN, CAN), including annunciation and lost-link timeouts (L0-FCH-CRT-0017).
5. **Fault containment on CAN#2**: safety classification of each device; whether non-safety-critical devices (Remote ID, payload-related devices) and external devices (DAA) may share a bus with GNSS and command input, or need separate connectors, bus guardians or power switching; bus-off and babbling-node handling.
6. **Connectors and topology**: number of CAN#2 connectors per unit (one bus with several connectors as on CAN#1, or a single port with an external splitter), +5 V supply and current limit per port (ADR 010 used a current-limited, switchable +5 V), and termination.
7. **Node-ID plan** for each CAN#2 bus, and whether dynamic node allocation is allowed on CAN#2 (it is not recommended on CAN#1, ADR 013).

## Alternatives

These were assessed by the author of this ADR for review and were not stated by the decision maker.

### Alternative 1: GNSS and Remote ID on the motor bus (CAN#1)
- **Pros**: one CAN line per unit.
- **Cons**: rejected by ADR 013 (dedicated ESC bus); sensors and non-critical devices would share the flight-critical motor bus.

### Alternative 2: Telemetry and command input on CAN#2 only (replace UART and SBUS)
- **Pros**: fewer interface types and connectors.
- **Cons**: SiK radios and common RC receivers have no CAN interface; a CAN#2 fault would remove telemetry and command input together with GNSS. Not selected: CAN is in addition to UART/SBUS.

### Alternative 3: Separate CAN lines for non-critical and external devices
- **Pros**: Remote ID and external devices cannot disturb GNSS and command input.
- **Cons**: a third CAN line per unit (the removed external CAN port of ADR 010); more connectors. Not selected (ADR 014), but it remains a possible mitigation for Open item 5.

## Affected Functions

High-Level Functions:
  - HLF-002: Provide Navigation Solution
  - HLF-007: Provide Health and Status Reporting
  - HLF-010: Provide Remote Control
  - HLF-011: Provide Aircraft Information Broadcasting
  - HLF-012: Provide Collision Avoidance

Low-Level Functions:
  - LLF-HLF-007-02: Transmit Telemetry Data
  - LLF-HLF-008-03: Detect Failures

## Related Requirements
- L0-FCH-CRT-0005: No single failure results in a catastrophic failure condition
- L0-FCH-CRT-0010: Non-safety-critical systems, equipment and payload do not adversely affect safety-critical systems
- L0-FCH-CRT-0011: No single failure results in the RPA operating outside the operational volume
- L0-FCH-CRT-0016: Probability of loss of RPA control is remote or less
- L0-FCH-CRT-0017: RPA behaves predictably and consistently when positive control is lost

## References
- ADR 004: GNSS Receiver Data Interfaces
- ADR 006: Telemetry Radio Interface
- ADR 007: Remote ID Broadcast Module Interface
- ADR 009: Remote Control Inputs
- ADR 010: Inter-Processor and External Integration Interfaces
- ADR 013: Dedicated ESC CAN Bus with DroneCAN Control and MAVLink Tunneled over DroneCAN, and PWM Outputs for Analog-Input ESCs
- ADR 014: CAN Network Architecture: Per-Unit Connector Sets, Two CAN Lines per Unit, and CAN#1 Motor-Control Ports with Listen Ports
- DroneCAN DSDL (master), `uavcan/tunnel`: https://github.com/dronecan/DSDL
