# ADR 006: Telemetry Radio Interface (SiK radios on a Pixhawk-standard UART with RTS/CTS)

Date: 2026-12-06

## Status
Proposed. Extended by ADR 015 (2026-12-07): CAN-capable telemetry devices may also be connected to CAN#2; the UART below remains the baseline.

## Context

The FCH sends telemetry to the ground (HLF-007, LLF-HLF-007-02 "Transmit Telemetry Data") and receives commands from it (HLF-010, LLF-HLF-010-01 "Receive Commands") over the C2 link. The telemetry unit chosen for the RPA is a SiK-firmware drone telemetry radio. This ADR selects the physical and logical interface between the FCH and that radio. The choice of radio band, power and C2 link performance is not made here.

### Key Requirements
- **L0-FCH-CRT-0016**: Probability of loss of RPA control is remote or less (the C2 link is listed among the failure sources)
- **L0-FCH-CRT-0017**: RPA behaves predictably and consistently when positive control is lost

### Design Constraints
- Three compute units (ADR 002); which unit(s) talk to the ground is not yet defined.
- The telemetry unit is a SiK-based radio (user decision). SiK radios offer only a serial interface to the flight controller, plus a USB port used for configuration from a PC.
- The CAN bus is used for the ESCs (ADR 003) and possibly GNSS (ADR 004); SiK radios have no CAN interface.

### Radio information

**Sources** (retrieved 2026-12-06):

| Short name | Source |
|---|---|
| AP SiK page | https://ardupilot.org/copter/docs/common-sik-telemetry-radio.html (ArduPilot, SiK Telemetry Radio) |
| AP SiK advanced | https://ardupilot.org/copter/docs/common-3dr-radio-advanced-configuration-and-technical-information.html (ArduPilot, SiK Radio advanced configuration) |
| SiK source | https://github.com/ArduPilot/SiK (README, `Firmware/radio/parameters.c`, `Firmware/radio/serial.c`) |
| PX4 Holybro page | https://docs.px4.io/main/en/telemetry/holybro_sik_radio.html (PX4 Guide, Holybro SiK Telemetry Radio) |
| Holybro SiK V3 | https://holybro.com/products/sik-telemetry-radio-v3 and https://docs.holybro.com/radio/sik-telemetry-radio-v3 |
| RFD900x | https://rfdesign.com.au/modems/ and the RFD900x datasheet, https://files.rfdesign.com.au/Files/documents/RFD900x%20DataSheet%20V1.2.pdf |
| Pixhawk DS-009 | Pixhawk Connector Standard DS-009, https://raw.githubusercontent.com/pixhawk/Pixhawk-Standards/master/DS-009%20Pixhawk%20Connector%20Standard.pdf |
| MAVLink RADIO_STATUS | https://mavlink.io/en/messages/common.html#RADIO_STATUS. The field list was taken from a summary of this page, not its verbatim text; verify before it is quoted in requirements. |

**Candidate radios.**

| | Holybro SiK Telemetry Radio V3 (100 mW) | RFDesign RFD900x (1 W, SiK-compatible) |
|---|---|---|
| Host interface | UART, 3.3 V TTL; Micro-USB (FT230X USB-UART bridge) for PC configuration | UART, 3.3 V TTL ("Must be 3.3V logic and 5V supply"); FTDI-style header |
| Host connector | 6-pin JST-GH, Pixhawk standard (JST-GH to JST-GH and JST-GH to DF13/DF12 cables supplied) | Pin header; UART pins TX (out), RX (in), CTS (in), RTS (out), all 3.3 V max |
| Hardware flow control pins | Not stated in text (pinout published as an image only) | CTS and RTS on the header |
| Supply | 5 V; 100 mA transmit at 20 dBm, 25 mA receive | +5 V nominal (5.5 V max, 6 V absolute max); 1 A peak at 30 dBm, 60 mA receive (datasheet). The modems page gives about 1.2 A peak. |
| Serial baud rates | 1200 to 115200 bit/s, default 57600 | 1200 to 1,200,000 bit/s (incl. 230400, 460800), default 57600 |
| Air data rate | 2 to 250 kbit/s, default 64 | 12 to 224 kbit/s, default 64 |
| Frequency | 902–928 MHz or 414–460 MHz (separate variants) | 902–928 MHz (regional sub-bands); 868 MHz variant is a separate product |
| Transmit power | 20 dBm (100 mW), adjustable | 30 dBm (1 W) |
| Sensitivity | -121 dBm at 2 kbit/s, -105 dBm at 64 kbit/s (PX4 page gives -117 dBm) | Better than -102 dBm at 12 kbit/s |
| Range (as published) | 300 to 500 m with 2 dBi antennas; several km with a patch antenna on the ground | Greater than 5 km with normal antennas (PX4); up to 40 km depending on settings and antennas (vendor) |
| Topology | Point-to-point | Point-to-point SiK; multipoint and mesh firmware available |
| Other | FEC; no extra I/O | 6 GPIO (PPM/SBUS capable), hardware AES encryption, 2 antenna ports with diversity |
| Temperature | -40 to 85 °C | -40 to 85 °C |
| Size / mass | 28 x 53 x 10.7 mm, 23.5 g with antenna | 30 x 57 x 12.8 mm, 14 g |
| Price at retrieval | USD 58.99 per unit | - |

**Pixhawk connector standard (DS-009), Telemetry Port.** The standard says this pinout should be used for any serial port. Pins at the flight-controller side:

| Pin | Signal | Level |
|---|---|---|
| 1 | VCC | +5 V |
| 2 | TX (out) | +3.3 V |
| 3 | RX (in) | +3.3 V |
| 4 | CTS (in) | +3.3 V |
| 5 | RTS (out) | +3.3 V |
| 6 | GND | GND |

Cables are 1:1; TX/RX and CTS/RTS are crossed on the peripheral side. Ports without hardware flow control leave CTS and RTS floating. The connector series is JST GH, intended for in-vehicle, cross-PCB use. The Holybro radio connects to this port (PX4 Holybro page); ArduPilot and PX4 recommend TELEM1, with TELEM2 (and Serial 4/5 on ArduPilot) also usable.

**SiK link behavior.**
- Serial speed (`SERIAL_SPEED`): default 57 (57600 bit/s, "match APM default"). The SiK firmware accepts 1200, 2400, 4800, 9600, 19200, 38400, 57600, 115200 and 230400 bit/s; any other value falls back to 57600 (SiK source, `serial.c`).
- Air speed (`AIR_SPEED`): default 64 kbit/s; both radios must match. Lower rates give more range and less throughput (AP SiK advanced).
- **MAVLink framing** (`MAVLINK=1`): the radio aligns radio packets to MAVLink packet boundaries and packs several MAVLink packets into one radio packet (up to 252 bytes); MAVLink 1 and 2 are supported. With framing on, once the radio sees a HEARTBEAT it injects RADIO status packets into the stream (AP SiK advanced).
- **Software flow control**: the RADIO_STATUS message (MAVLink id 109) carries local and remote RSSI, local and remote noise, free transmit-buffer percentage (`txbuf`), receive errors and corrected packets. ArduPilot adapts its telemetry rate to the buffer level, so oversubscribing `SERIAL_SPEED` is allowed (AP SiK advanced). PX4 limits the stream rate with `MAV_0_RATE`.
- **Hardware flow control** (`RTSCTS`): default 0 (off). When enabled, the radio stops sending to the host while the host's RTS is asserted, and asserts CTS when fewer than 17 bytes of its receive buffer are free (released above 34 bytes) (SiK source, `parameters.c`, `serial.c`). None of the sources says when hardware flow control is recommended.
- **ECC**: Golay 12/24 error correction halves the bandwidth and "is no longer recommended"; with ECC off a 16-bit CRC is used and one-direction throughput is about 90 % of `AIR_SPEED` (AP SiK advanced).
- **Configuration**: AT commands (`+++` to enter command mode, `ATSn=X`, `AT&W`, `ATZ`; `RT` prefix for the remote radio) or Mission Planner / QGroundControl. Band, hopping channels, `NETID`, `TXPOWER`, `DUTY_CYCLE` and `LBT_RSSI` are set to meet regional rules; compliance is the user's responsibility (AP SiK advanced).
- **Firmware upgrade**: over the serial/USB port with Mission Planner, QGroundControl or the SiK uploader. Bootloader mode is forced by holding CTS to ground at power-on (AP SiK advanced; SiK README for RFD900x "BOOT/CTS").

## Decision

The FCH will provide the following telemetry radio interface:

1. **A 3.3 V LVCMOS UART with the Pixhawk DS-009 Telemetry Port pinout on a 6-pin JST-GH connector** (pin 1 +5 V, 2 TX out, 3 RX in, 4 CTS in, 5 RTS out, 6 GND). The Holybro SiK V3 and the RFD900x are the reference radios.
2. **RTS and CTS are wired** to UART hardware flow-control pins on the MCU, so hardware flow control can be enabled without a hardware change. The baseline link uses MAVLink framing (`MAVLINK=1`) and rate adaptation from RADIO_STATUS (software flow control), with the radio's `RTSCTS` left at its default (off) until the open item on flow control is closed.
3. **Serial rates**: the UART supports 57600 bit/s (SiK default) up to at least 230400 bit/s (SiK maximum); 460800 bit/s is supported where the MCU allows, for RFD900x-class radios.
4. **Protocol**: MAVLink 2 over the UART, with the radio's ECC off.
5. **Radio power from the FCH connector at +5 V**, rated for the 1 W radio class (1 A peak per the RFD900x datasheet, 1.2 A per the vendor web page) unless the radio is powered separately.

The following are **not part of the baseline**:
- USB to the radio (used only for configuration from a PC);
- RFD900x GPIO, PPM/SBUS pass-through and multipoint/mesh firmware.

> **ADR 015.** CAN-capable telemetry devices (radios or bridges) may be connected to a unit's CAN#2 **in addition to** this UART. The UART interface is unchanged. Telemetry over CAN#2 is rate-limited because of bus load (ADR 015 open item 3).

The following are **not decided here** (see Open items): which compute unit(s) connect to the radio, the radio model and power class, the frequency band and regional settings, link redundancy, and the lost-link behavior.

## Consequences

### Positive
✅ Off-the-shelf SiK radios (Holybro, RFD900x and other Pixhawk-standard radios) plug in with a standard cable; no custom harness or adapter is needed.
✅ The UART is independent of the CAN bus (ADR 003, ADR 004), so a CAN fault does not take down the C2 link and telemetry adds no CAN traffic.
✅ Wiring RTS/CTS keeps hardware flow control available at the cost of two MCU pins; the CTS line also gives access to the radio's bootloader for recovery.
✅ MAVLink framing and RADIO_STATUS give the FCH link-quality data (RSSI, noise, errors, buffer level) for telemetry rate adaptation (LLF-HLF-007-04) and for lost-link detection (LLF-HLF-010-06).
✅ Supporting rates up to 230400/460800 bit/s leaves room for faster radios without a hardware change.

### Negative
⚠️ **The UART is point-to-point.** One radio can serve one compute unit. Telemetry from, and commands to, the other units (ADR 002) need either a path between units or more than one radio, which affects the independence of the units and the loss-of-control analysis (L0-FCH-CRT-0016).
⚠️ **The 3.3 V I/O has no stated 5 V tolerance** on either radio, and the Holybro docs give no ESD figures. The FCH connector needs ESD protection and must not drive 5 V levels.
⚠️ **The 1 W radio class draws about 1 A peak at 5 V.** Supplying it from the FCH sizes the 5 V rail and its protection; a supply fault on the radio must not affect the compute units (ADR 002 power independence).
⚠️ **Software flow control depends on the FCH software** reading RADIO_STATUS and reducing its stream rate. Without it, the radio's buffer overflows when the serial rate exceeds the air rate and data is lost.
⚠️ **The Holybro pinout is published only as an image**, so whether its RTS/CTS pins are connected has not been confirmed from text.
⚠️ **Published range figures vary widely** (300 m to 40 km) and depend on antennas, air rate and power; they do not show that the link meets the operational range.
⚠️ A SiK radio link carries no encryption (Holybro); the RFD900x offers AES. Whether the C2 link must be protected is not decided.

### Neutral
- SiK firmware is open source (ArduPilot/SiK); radio settings are made with AT commands or a ground-station tool, not by the FCH.
- The Holybro product page describes the USB bridge as "FT230X/FT23"; the PX4 page names the FT230X.
- The ArduPilot page says the alternate Pixhawk cable is DF13; the PX4 Holybro page says DF12. This does not affect the FCH, which uses JST-GH.

### Open items
1. **Radio-to-unit mapping**: which compute unit(s) connect to the radio, how commands reach the unit in control, and how the Monitor receives commands such as termination (ADR 002 open items 3 and 7).
2. **Radio selection**: power class (100 mW or 1 W), band (902–928 MHz or 433 MHz), and settings that meet Canadian (ISED) rules; the ArduPilot regional regulations page was not read.
3. **Hardware flow control**: whether `RTSCTS` is enabled, given that the sources do not say when it is needed; confirm that the Holybro radio connects RTS/CTS.
4. **Link redundancy**: whether a second C2 link is needed for L0-FCH-CRT-0016, and its interface.
5. **Lost-link detection and behavior**: the timeout, use of RADIO_STATUS/HEARTBEAT, and the behavior when the link is lost (L0-FCH-CRT-0017; candidate ADR).
6. **Electrical interface**: ESD protection, 5 V supply current limit and switching, and the connector rating for vibration.
7. **MCU UART resources**: the number of UARTs with RTS/CTS on the processor selected in ADR 012 (UART budget in ADR 010), shared with the GNSS UART of ADR 004.
8. **Link security**: whether encryption or authentication of commands is required.

## Alternatives

These were assessed by the author of this ADR for review and were not stated by the decision maker.

### Alternative 1: UART with TX/RX only (no RTS/CTS)
- **Pros**: two fewer MCU pins and connector contacts; DS-009 allows leaving CTS/RTS floating; works with the SiK default (`RTSCTS=0`).
- **Cons**: hardware flow control cannot be added later without a hardware change; no access to the radio's CTS bootloader pin.

### Alternative 2: USB to the radio
- **Pros**: the radios have a USB port; higher speed.
- **Cons**: the FCH would need a USB host; the USB port is intended for PC configuration; the Micro-USB connector is not latching.

### Alternative 3: CAN-connected telemetry
- **Pros**: same bus as the ESCs and GNSS; multi-drop to all three units.
- **Cons**: SiK radios have no CAN interface; would need a bridge; adds C2 traffic and a common failure path on the shared bus.

## Affected Functions

High-Level Functions:
  - HLF-007: Provide Health and Status Reporting
  - HLF-010: Provide Remote Control
  - HLF-009: Provide Emergency & Failsafe Management

Low-Level Functions:
  - LLF-HLF-007-01: Generate Telemetry Packets
  - LLF-HLF-007-02: Transmit Telemetry Data
  - LLF-HLF-007-04: Adapt Telemetry Rate
  - LLF-HLF-010-01: Receive Commands
  - LLF-HLF-010-06: Detect Command Timeout

## Related Requirements
- L0-FCH-CRT-0016: Probability of loss of RPA control is remote or less
- L0-FCH-CRT-0017: RPA behaves predictably and consistently when positive control is lost

## References
- ADR 015: CAN#2 Low-Speed Bus for GNSS, Remote ID, Telemetry, Command Input and External Devices
- ADR 002: Three-Unit Primary / Secondary / Monitor Compute Architecture
- ADR 003: Use CAN Bus with Optional PWM Output for Motor (ESC) Control in Multirotor Configurations
- ADR 004: GNSS Receiver Data Interfaces
- Pixhawk Connector Standard DS-009; ArduPilot SiK Telemetry Radio and advanced configuration pages; ArduPilot/SiK source; PX4 Guide, Holybro SiK Telemetry Radio; Holybro SiK Telemetry Radio V3 product and docs pages; RFDesign modems page and RFD900x datasheet; MAVLink common message set (URLs in the sources table)
