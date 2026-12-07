# ADR 005: GNSS Time Synchronization Using a PPS Input

Date: 2026-12-06

## Status
Proposed

## Context

The navigation solution (HLF-002, LLF-HLF-002-03 "Fuse Navigation Sensor Data") combines GNSS data with the IMU, barometer and magnetometer measured by each compute unit (ADR 002). A GNSS solution arrives over a data interface (CAN or UART, ADR 004) some time after the instant it describes, and that delay varies with receiver processing, bus arbitration and software scheduling. A pulse-per-second (PPS) signal from the receiver gives the FCH a hardware time reference that does not depend on the data link. This ADR decides whether and how the FCH uses PPS.

### Key Requirements
- **L0-FCH-CRT-0001**: RPAS indicates RPA lateral position to the pilot within ±10 m in controlled airspace
- **L0-FCH-CRT-0002**: RPAS indicates RPA altitude to the pilot within ±16 m in controlled airspace

### Design Constraints
- Three compute units (ADR 002), each with its own microcontroller and sensors; the units may use one or several GNSS receivers (ADR 004 open item 1).
- Receivers: Holybro DroneCAN modules (commercial/low cost) and NovAtel OEM7 receivers (high end), per ADR 004.
- The user requires PPS as one of the GNSS interfaces.

### PPS information from the provided documents

**NovAtel OEM7 (OEM7 Installation and Operation User Manual v16, May 2021; same section references as ADR 004):**
- The PPS output is a time synchronization output: a pulse whose leading edge is synchronized to receiver-calculated GNSS time. Default is one pulse per second. Polarity, period and pulse width are configurable with the `PPSCONTROL` command. Default polarity is active low. The period can be changed across a wide range of frequencies (interface connector tables of the OEM7600/OEM7700/OEM7720).
- Electrical (OEM719): 3.3 V CMOS output, VOL ≤ 0.4 V, VOH ≥ 2.4 V, 16 mA drive. Other models use the same 3.3 V CMOS level, with different drive specifications in their appendices (the OEM7600/OEM7700/OEM7720 and OEM729 pin tables should be checked for the model chosen).
- Time accuracy: 20 ns RMS (OEM719 performance table), which does not include biases from RF or antenna delay. The time chapter specifies 20 ns (1 sigma) for the Standard Position Service with internal compensation, depending on the constellation status and the external RF delay.
- Clock state: the receiver reports COARSE time (within about 30 ms of GPS time) after the first subframe, and FINE or FINESTEERING time once at least four satellites are acquired; PPS should only be used for time alignment when the receiver reports fine time.
- The manual's own receiver-to-receiver time transfer uses the combination of a PPS edge and a message: a `TIMESYNC` log is sent over a serial port, and the 1PPS signal is wired to the Event1 (Mark 1) input of the receiving receiver; the receiving receiver checks that a valid `TIMESYNC` log arrived within 200 ms of the last 1PPS event, and then sets its clock to within 50 ns. Without PPS, the same transfer over the serial port alone is only accurate to within 10 ms (with a 100 ms transfer-delay allowance).
- Other timing signals: **PV** (position valid, active high, indicates a valid GNSS position solution), **EVENTx_IN** (input marks triggered on a pulse longer than 150 ns, polarity configurable, 10 kΩ pull-up to 3.3 V on the card) and **EVENTx_OUT/VARF** (a programmable frequency output up to 50 MHz).
- Signal conditioning (Appendix F.1): the card I/O is 3.3 V CMOS. The manual shows a protection circuit for EVENT_IN, PPS and EVENT_OUT signals with buffers (for long cables), series terminations and a TVS, and notes that the additional surge-protection version causes a timing shift of a few microseconds, depending on temperature, so it may be unsuitable where nanosecond-level timing is critical. ESD protection is required on any CMOS signal routed to an enclosure connector.
- Pin sharing: on the OEM719, the CAN1 pins are shared with the VARF and Event2 signals, and COM3 Tx shares pin 9 with Event1 (enabling COM3 disables Event1).

**Holybro DroneCAN receivers:** neither the H-RTK F9P Rover product page nor the M8N PX4 specification table lists a PPS output. The Rover model has only the CAN cable. For these receivers, time alignment depends on the time stamping of the data on the bus; the provided pages give no figures for it.

**Flight-stack practice:** the PX4 documentation index lists a "PPS Time Synchronization" page and a `PpsCapture` message, so PPS capture is an established approach; those pages were not reviewed for this ADR.

## Decision

The FCH will provide a **PPS input** for GNSS receivers:

- The PPS input is a 3.3 V CMOS input with buffering and ESD protection on the FCH side, routed to a hardware timer input-capture function of the microcontroller so that the edge time is measured in hardware.
- The active edge (rising or falling) is configurable, so that receivers with active-low PPS outputs (NovAtel default) and active-high outputs can both be used.
- The PPS edge is paired with the GNSS message that identifies the second it belongs to (for NovAtel, a time log; for others, the time stamp in the fix message). The FCH uses the pair to compute the offset between its local clock and GNSS time, and uses it to time-tag the GNSS data and the sensor data in the navigation filter.
- PPS is **optional per receiver**: receivers without a PPS output (the Holybro DroneCAN modules in the provided documents) continue to work using message time only.

The following are **not decided here** (see Open items): the timer resource, which compute units receive PPS, the time base architecture (disciplined local clock or time-tag only), and the handling of PPS faults.

## Consequences

### Positive
✅ Measures the time of the GNSS epoch independently of CAN or UART message delay; the NovAtel time transfer procedure shows the PPS-plus-message approach achieving < 50 ns for receiver-to-receiver synchronization versus 10 ms for the message alone.
✅ The NovAtel receiver specifies 20 ns RMS PPS accuracy (excluding antenna and RF delay), so the receiver itself is not expected to limit the timing (the timestamp accuracy needed by the navigation filter is not yet defined).
✅ Lets the FCH time-tag IMU, barometer and magnetometer samples of all three compute units to a common GNSS time, which helps compare the units in the Monitor (ADR 002).
✅ A PPS fault (missing or jittery pulse) is observable, giving an extra health indication for the receiver.
✅ The interface is simple (one digital input per receiver) and works with any receiver that provides a PPS output.

### Negative
⚠️ **Extra pin and wire per receiver per consuming unit.** If PPS goes to all three compute units, the signal must be buffered or split so that a fault on one unit's input (for example a short) does not disable the pulse for the others; otherwise the PPS line becomes a common point of failure.
⚠️ **No PPS on the Holybro DroneCAN modules in the provided documents**, so the low-cost option runs without hardware time alignment and with a time accuracy that is not documented.
⚠️ The PPS edge carries no time-of-day: it can only be used together with a message that identifies the second, and the pairing logic (e.g. the 200 ms window used by NovAtel) must be implemented and tested.
⚠️ Protection and buffering add propagation delay: NovAtel states that the surge-protection circuit introduces a temperature-dependent shift of a few microseconds. The delay of the FCH input chain must be known or calibrated if timing is critical.
⚠️ Timer input-capture resources are limited and shared with other functions (such as motor PWM and capture, ADR 003); the number of capture channels must be checked for the selected microcontroller (the STM32H7 candidate has not been reviewed).
⚠️ The PPS should only be trusted when the receiver reports fine time and a valid solution; the PV signal or the solution status must be monitored.
⚠️ The OEM719 EVENT/VARF/CAN1 pin sharing and the OEM7 COM3/Event1 sharing must be taken into account when the receiver pin-out and configuration are chosen.

### Neutral
- PPS accuracy of the receiver (20 ns RMS) is much finer than the other error sources in the position and time chain; the achievable system time accuracy will be set by the FCH input chain and timer resolution.
- The EVENT inputs and the VARF output of the NovAtel receiver can be used for other purposes (for example time-marking an FCH event); they are not part of this decision.

### Open items
1. **Receiver-to-unit mapping**: which compute units receive PPS (one, all three, or only the unit connected to the receiver), and how PPS is distributed without creating a common-cause failure path.
2. **Time base design**: whether the FCH disciplines a local clock to PPS or only records offsets, and how the three compute units share a time base.
3. **Timing requirement**: the required timestamp accuracy for the navigation filter and for the Monitor comparison; this sets the PPS input chain and timer requirements.
4. **PPS fault handling**: detection of missing, extra or jittery pulses, the criteria for declaring PPS invalid, and the fallback to message-only time.
5. **Receiver configuration**: PPS settings (polarity, period, pulse width via `PPSCONTROL` for NovAtel) and verification that fine time is reported before PPS is used.
6. **Message pairing**: which message identifies the PPS second (NovAtel `TIMESYNC` or equivalent; fix time stamp for DroneCAN receivers), and the rules for the pairing window.
7. **Input chain**: buffer, protection circuit, delay calibration, and connector for the PPS line.
8. **Microcontroller resources**: timer input-capture channels and interrupt priority on the processor selected in ADR 012.

## Alternatives

These were assessed by the author of this ADR for review and were not stated by the decision maker.

### Alternative 1: Message time only (no PPS)
- **Pros**: no extra wiring or pins; works with every receiver; simplest hardware.
- **Cons**: the time of the epoch depends on message delay and jitter (the NovAtel manual quotes better than 10 ms for message-only receiver-to-receiver time transfer, which is not the FCH case but shows the order of magnitude); degraded sensor fusion and unit comparison.

### Alternative 2: PPS mandatory for every receiver
- **Pros**: uniform timing across all receivers.
- **Cons**: excludes the Holybro DroneCAN modules in the provided documents, which list no PPS output; conflicts with the goal of supporting low-cost receivers.

### Alternative 3: Use an event input to time-stamp the receiver's position output
- **Pros**: the receiver marks position events itself (MARKPOS/MARK1TIME style logs).
- **Cons**: the provided material describes these inputs on the receiver, not as an output signal to the FCH; adds receiver configuration; not available on the commercial modules.

## Affected Functions

High-Level Functions:
  - HLF-002: Provide Navigation Solution
  - HLF-008: Provide Health Monitoring

Low-Level Functions:
  - LLF-HLF-002-01: Process GPS Position
  - LLF-HLF-002-03: Fuse Navigation Sensor Data

## Related Requirements
- L0-FCH-CRT-0001: RPAS indicates RPA lateral position to the pilot within ±10 m in controlled airspace
- L0-FCH-CRT-0002: RPAS indicates RPA altitude to the pilot within ±16 m in controlled airspace

## References
- ADR 002: Three-Unit Primary / Secondary / Monitor Compute Architecture
- ADR 004: GNSS Receiver Data Interfaces (CAN/DroneCAN primary, UART fallback and high-end receivers)
- NovAtel OEM7 Installation and Operation User Manual v16 (OM-20000168, May 2021), sections 3.10, Appendix A strobe specifications, Appendix F.1; https://docs.novatel.com/OEM7/Content/PDFs/PreviousVersions/OEM7_Installation_Operation_Manual_v16.pdf
- Holybro DroneCAN H-RTK F9P Rover product page; PX4 Guide v1.18 Holybro DroneCAN M8N GPS (URLs in ADR 004)
