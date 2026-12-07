# ADR 009: Remote Control Inputs (LAN primary, SBUS fallback with override priority)

Date: 2026-12-06

## Status
Proposed. Extended by ADR 015 (2026-12-07): CAN-capable command-input devices may also be connected to CAN#2; their place in the arbitration is open. Amended 2026-12-07: SBUS distribution in hardware from one RC input (item 2a); LAN control path per ADR 008 section 7.

## Context

The pilot controls the RPA remotely (HLF-010 "Provide Remote Control"). The decision maker has decided that there are **two remote-control paths**:
1. **Over the LAN** (main mechanism): control inputs come from the ground side of the video transmitter unit, whose airborne side is on the payload LAN (ADR 008).
2. **SBUS** (fallback): a hand-held RC transmitter (for example RadioMaster) with a receiver that outputs SBUS.

**Whenever a valid signal is present on the SBUS (analog RF) channel, the FCH uses it and overrides the LAN input.**

This ADR defines the two interfaces, what "valid signal present" means for each, and the arbitration between them.

### Key Requirements
- **L0-FCH-CRT-0016**: Probability of loss of RPA control is remote or less
- **L0-FCH-CRT-0017**: RPA behaves predictably and consistently when positive control is lost
- **L0-FCH-CRT-0026**: Operationally relevant equipment behavior is predictable and unambiguous
- **L0-FCH-CRT-0027**: Equipment behavior enables crew intervention appropriate to the task
- **L0-FCH-CRT-0010**: Non-safety-critical systems, equipment and payload do not adversely affect safety-critical systems

### Design Constraints
- Three compute units (ADR 002); one Ethernet MAC per MCU, so only one unit is on the LAN (ADR 008).
- The LAN also carries payload video and data (ADR 008).
- The SiK telemetry link (ADR 006) carries MAVLink telemetry and commands at 2 to 250 kbit/s.

### Information

**Sources** (retrieved 2026-12-06):

| Short name | Source |
|---|---|
| bolderflight SBUS | https://github.com/bolderflight/sbus (README, SBUS frame format) |
| UZH SBUS | https://github.com/uzh-rpg/rpg_quadrotor_control/wiki/SBUS-Protocol |
| ELRS SBUS source | https://github.com/ExpressLRS/ExpressLRS/blob/master/src/src/rx-serial/SerialSBUS.cpp (ExpressLRS receiver SBUS output, master branch) |
| ELRS docs | https://www.expresslrs.org/software/serial-protocols/ and https://www.expresslrs.org/hardware/pwm-receivers/ |
| RadioMaster ER8 | https://www.radiomasterrc.com/products/er8-2-4ghz-elrs-pwm-receiver |
| AP RC systems | https://ardupilot.org/copter/docs/common-rc-systems.html |
| AP radio failsafe | https://ardupilot.org/copter/docs/radio-failsafe.html |
| AP MAVLink RC input | https://ardupilot.org/dev/docs/mavlink-rcinput.html |
| AP GCS failsafe | https://ardupilot.org/copter/docs/gcs-failsafe.html |
| PX4 manual control | https://docs.px4.io/main/en/config/manual_control.html and https://docs.px4.io/main/en/config/safety.html (read as summaries; verify before quoting) |
| MAVLink manual control | https://mavlink.io/en/services/manual_control.html; MANUAL_CONTROL and RC_CHANNELS_OVERRIDE in https://mavlink.io/en/messages/common.html (message definitions read as a summary) |

**SBUS format (bolderflight SBUS, UZH SBUS).**
- Serial, **inverted logic**, **100000 bit/s, 8 data bits, even parity, 2 stop bits** (8E2); a non-standard baud rate. "Fast SBUS" uses 200000 bit/s.
- Frame of **25 bytes**: header 0x0F; 16 channels of 11 bits (bytes 1 to 22); flags byte; footer 0x00. One frame takes about 3 ms to transmit.
- Flags byte: bit 0 channel 17, bit 1 channel 18, **bit 2 (0x04) frame lost**, **bit 3 (0x08) failsafe activated**. Channels 17/18 are not available on all receivers.
- Channel values: FrSky receivers output 172 to 1811 for -100 % to +100 % (0 to 2047 with extended limits); UZH gives 192 to 1792. The mapping to microseconds depends on the receiver.
- Frame period: "approximately every 10 ms or 20 ms, depending on the system configuration" (bolderflight); 9 ms for ExpressLRS (ELRS SBUS source).
- The voltage level is not given in the sources.
- An inverter is needed on MCUs without selectable UART inversion; ArduPilot states F4 autopilots need an external inverter because they "do not have selectable inversion on their UART pins" (AP RC systems). It makes no statement about H7.

**RadioMaster / ExpressLRS receivers.**
- RadioMaster ER8: ExpressLRS 3.3.0, 8 PWM outputs, "Serial Output: CRSF / Sbus", SBUS cable included, supply **4.5 to 8.4 V DC**. Other ER-series receivers (ER4 to ER16) are listed; the SBUS pin and default failsafe are not stated (RadioMaster ER8).
- ELRS offers "SBUS" and "Inverted SBUS" serial protocol options (ELRS docs).
- ELRS enters failsafe when link quality drops to 0 or after 1 s without a valid channels packet (ELRS docs, PWM receivers). No output is generated at start-up until a transmitter connects.
- **SBUS output during failsafe (ELRS SBUS source):**
  - with failsafe mode **No Pulses**, the receiver **stops sending SBUS frames**;
  - in the other modes, it **keeps sending frames every 9 ms** with the **failsafe flag 0x08 set**; the set-position failsafe values are not yet applied to SBUS (TODO in the source);
  - the frame-lost flag 0x04 is set when a frame is missed, independently of the failsafe flag.

**Arbitration and loss handling in existing flight stacks.**
- PX4 `COM_RC_IN_MODE` (PX4 manual control, summary): 0 RC only; 1 MAVLink only; 2 RC or MAVLink with fallback (switches when the current source becomes invalid); 3 keep the first valid source; 4 disabled; **5 "RC priority, then MAVLink"**; 6 MAVLink priority, then RC; 7 and 8 the same with the MAVLink instance order reversed. In priority modes a higher-priority source that becomes valid can take over immediately. The manual-control-loss failsafe triggers only when none of the allowed sources is available for longer than `COM_RC_LOSS_T`; the vehicle continues on the last stick input until then, so a short timeout is recommended (PX4 safety, summary).
- ArduPilot: RC failsafe triggers when the RC signal is lost for more than `RC_FS_TIMEOUT` (default 1 s) or the throttle channel falls below `FS_THR_VALUE` (AP radio failsafe). ArduPilot prefers receivers set to "No Signal" (stop output) and calls receivers that hold all channels at their last position "not good" (AP RC systems). If MAVLink RC input stops, "ArduPilot falls back to regular RC input within a few seconds" (AP MAVLink RC input). The GCS failsafe triggers after `FS_GCS_TIMEOUT` (default 5 s) without a heartbeat (AP GCS failsafe).
- MAVLink messages for remote control (MAVLink manual control):
  - `MANUAL_CONTROL` (id 69): x (pitch), y (roll), z (thrust), r (yaw) normalised to -1000..1000, INT16_MAX marks an invalid axis; button bitfields; extension axes.
  - `RC_CHANNELS_OVERRIDE` (id 70): up to 18 channel values in µs; for channels 1 to 8, UINT16_MAX means ignore and 0 releases the channel to the RC radio.
  - No send rate is specified. ArduPilot warns that RC input over MAVLink "typically results in a laggy response" because of link lag and shared bandwidth (AP MAVLink RC input).

## Decision

### Interfaces
1. **LAN control input (primary)**: MAVLink 2 `MANUAL_CONTROL` messages over UDP from the ground side of the video transmitter unit, received on the FCH LAN port (ADR 008), with a MAVLink HEARTBEAT from the control source. Mode and other commands use MAVLink commands on the same path.
2. **SBUS input (fallback)**: one SBUS input on an MCU UART receive pin, 100000 bit/s 8E2, inverted logic (MCU UART inversion if available, otherwise an external inverter). The receiver is supplied at +5 V from the FCH (inside the 4.5 to 8.4 V range of the RadioMaster ER8). The SBUS signal is **distributed to every compute unit** (ADR 002), each receiving it on its own UART input through a buffer so that a fault on one input does not load the others.
2a. **SBUS distribution from one RC input** (amendment, 2026-12-07):
   - **One RC-IN connector**, on the Primary's connector set. The SBUS signal is shared with the Secondary and the Monitor through the **internal connections** of the FCH.
   - **Split in hardware, never in software.** The signal is split on the board in front of the processors. No processor receives SBUS and forwards it to another unit (that would be a Primary–Secondary data path, ADR 010, and a Primary failure would remove the input from all units).
   - **One buffer per branch** (Primary, Secondary, Monitor), so a short or stuck input on one unit does not affect the others.
   - **Isolation**: the branches to the Secondary and the Monitor cross a **digital isolator** at the power-domain boundary, as the other inter-unit signals (ADR 010).
   - **Buffers rated for partial power-down (I_off)**, so an unpowered unit neither loads the line nor is back-powered through it.
   - **Receiver power from the OR supply** (a current-limited +5 V derived from both power lines), not from the Primary's supply, so the loss of one power line does not remove SBUS from the other units.
   - **Inversion**: by each processor's UART RX inversion if available (ADR 012 check C2), otherwise by one inverter at the input before the split.
   - **Input protection**: ESD and over-voltage protection at the RC-IN connector, so a fault at the connector cannot damage the stages after the split.
   - The receiver, its cable and the input stage before the split remain common to all units. This is accepted because SBUS is a fallback input whose loss leads to the lost-link behavior (item 7, L0-FCH-CRT-0017).
   - PPM can be supported later on the same split if each branch goes to a pin that can be set as UART RX or timer input capture (not part of the baseline).

### Validity
3. **SBUS is "present"** only when all of these hold:
   - complete frames are received with correct header and footer, no parity or framing errors, and a frame interval within limits (nominally 9 to 20 ms);
   - the **failsafe flag (0x08) is clear**;
   - frames have been valid for a short confirmation time before SBUS is first selected (debounce), to avoid toggling on a marginal link.

   A receiver sending frames with the failsafe flag set is treated as **not present**, because ELRS receivers keep sending frames in failsafe (except in No Pulses mode). The frame-lost flag (0x04) is used for link-quality monitoring, not as a loss of signal by itself.
4. **LAN control is "present"** when `MANUAL_CONTROL` messages from the configured source (system/component ID) arrive within a timeout and no axis is marked invalid.

### Arbitration
5. **SBUS has priority**: whenever SBUS is present, it is the active control source and LAN control input is ignored. When SBUS stops being present, control returns to LAN if LAN is present.
6. Each change of source is **annunciated to the pilot** over telemetry (ADR 006) and the LAN, with the active source reported continuously.
7. **If neither source is present** for longer than the manual-control-loss timeout, the FCH executes the lost-link behavior (L0-FCH-CRT-0017; to be defined in its own ADR). A short timeout is used because the RPA keeps flying on the last input until it expires.

The following are **not part of the baseline**:
- other RC receiver protocols (CRSF, PPM, IBUS, DSMX);
- remote stick control over the SiK telemetry link (ADR 006), which remains for telemetry and commands;
- `RC_CHANNELS_OVERRIDE` as the LAN control message (MANUAL_CONTROL is used).

> **ADR 015.** CAN-capable command-input devices may be connected to a unit's CAN#2 **in addition to** the LAN and SBUS inputs, which are unchanged. How a CAN source fits the validity and arbitration rules above is ADR 015 open item 4.

## Consequences

### Positive
✅ The hand-held RC link is independent of the LAN, the video transmitter and the SiK radio, so a fault in either digital path leaves a separate means of control (L0-FCH-CRT-0016).
✅ Giving SBUS priority provides a clear and immediate means for the pilot with the hand-held transmitter to take over (L0-FCH-CRT-0027), without action on the LAN side.
✅ The rule is the same as PX4's "RC priority, then MAVLink" mode, so it is a known pattern with existing implementations to compare against.
✅ SBUS is one-way and simple; one receiver can feed all three compute units, so the Secondary and Monitor see the pilot's inputs even though only one unit is on the LAN.
✅ SBUS carries a failsafe flag, so the receiver's own link-loss decision is visible to the FCH even when it keeps sending frames.

### Negative
⚠️ **The LAN becomes part of the C2 path.** The LAN of ADR 008 is a payload network; carrying primary flight control over it makes the LAN, the switch and the video transmitter part of the control path. Payload traffic must not delay or block control messages (L0-FCH-CRT-0010): this needs traffic separation (VLAN or a dedicated port), priority for control traffic, and analysis. These control-path requirements on the LAN are owned by this ADR; ADR 008 covers only the payload interface.
⚠️ **A transmitter left switched on takes control.** Any bound transmitter that is powered and in range overrides the LAN pilot, including unintentionally (for example, a transmitter left on at the ground station with sticks at rest). Procedures, annunciation and possibly a switch-position check before take-over are needed.
⚠️ **Receiver configuration affects safety.** A receiver set to a failsafe mode that sends frames without the failsafe flag (or a receiver type that does not set the flag) would look present while the RF link is lost, and would keep LAN control from taking over. The receiver type and failsafe setting must be specified and checked (ArduPilot rates "hold last position" receivers as "not good").
⚠️ **Switching transients.** Switching source at different stick positions or flight modes can cause a step in commanded attitude or thrust; the transition behavior must be defined (for example, mode on take-over, rate limiting).
⚠️ **Latency on the LAN path.** MAVLink manual control over a radio link can be "laggy" (ArduPilot); the video transmitter's control latency and loss must be measured against handling needs.
⚠️ **Only one unit receives LAN control** (one MAC per MCU, ADR 008). If that unit fails, only SBUS remains.
⚠️ **SBUS electrical details are not specified** in the sources (voltage level, inversion on the chosen MCU), so the input circuit must tolerate the receiver's output level and must be confirmed.

### Neutral
- `MANUAL_CONTROL` axes are normalised (-1000 to 1000); SBUS values are raw (about 172 to 1811); both are mapped to the same internal command range with calibration.
- Channels 17/18 of SBUS are not used, because not all receivers provide them.
- The RadioMaster ER8 is one example; any SBUS receiver that meets the validity rules can be used.

### Open items
1. **Lost-link behavior and timeouts**: the manual-control-loss timeout and the action (hold, return home, land, terminate) for each flight phase (L0-FCH-CRT-0017; candidate ADR).
2. **LAN traffic separation for control**: *partly closed by ADR 008 section 7* (managed switch in a separate box, control and video VLANs, priority for control traffic, Primary only on the LAN). Remaining: latency and loss budget for control messages; QoS of the video/IP radio (ADR 008 open item 11).
3. **Receiver specification**: allowed receiver types and the required failsafe setting (failsafe flag set, or No Pulses); whether SBUS frames with the frame-lost flag set over a run of frames count as loss.
4. **Take-over rules**: debounce time, any stick or switch position check before SBUS takes control, mode on take-over, and the return to LAN control.
5. **Ground-side LAN control source**: how the video transmitter ground unit produces `MANUAL_CONTROL` (joystick or GCS), its system/component IDs, send rate, and authentication of control messages.
6. **Electrical interface**: SBUS voltage level and input protection; whether the chosen STM32 UART supports RX inversion (to be confirmed in the reference manual) or an external inverter is needed; buffering for distribution to three units and receiver power: *closed by item 2a*; remaining: buffer and isolator part selection and the protection circuit values.
7. **Which compute unit acts on control input**: control authority per unit (ADR 002 open item 1), and how the Monitor uses SBUS (for example, for termination commands).
8. **Arming and kill switch**: which source can arm, disarm or terminate, and on which channel.

## Alternatives

These were assessed by the author of this ADR for review and were not stated by the decision maker.

### Alternative 1: LAN priority, SBUS used only when LAN is lost (PX4 mode 2 style fallback)
- **Pros**: no unintended take-over by a transmitter left on; the primary path is always used when healthy.
- **Cons**: the hand-held pilot cannot take over while the LAN path is healthy but misbehaving (for example, wrong inputs or high latency); contradicts the decision that SBUS overrides.

### Alternative 2: Explicit take-over switch on the RC transmitter
- **Pros**: SBUS takes control only when the pilot sets a dedicated switch, removing unintended take-over while keeping SBUS priority available.
- **Cons**: an extra channel and pilot action; if the switch channel is wrong or the transmitter is off, no take-over. Could be combined with the decided scheme (open item 4).

### Alternative 3: CRSF instead of SBUS
- **Pros**: RadioMaster/ELRS receivers support CRSF natively (bidirectional, link statistics, higher rates, standard UART levels without inversion).
- **Cons**: not the decided interface; fewer non-ELRS receivers support it.

## Affected Functions

High-Level Functions:
  - HLF-010: Provide Remote Control
  - HLF-009: Provide Emergency & Failsafe Management
  - HLF-007: Provide Health and Status Reporting (annunciation of the active source)

Low-Level Functions:
  - LLF-HLF-010-01: Receive Commands
  - LLF-HLF-010-02: Parse and Validate Commands
  - LLF-HLF-010-03: Process Manual Control Inputs
  - LLF-HLF-010-05: Execute Mode Change Commands
  - LLF-HLF-010-06: Detect Command Timeout
  - LLF-HLF-010-08: Process Emergency Commands

## Related Requirements
- L0-FCH-CRT-0016: Probability of loss of RPA control is remote or less
- L0-FCH-CRT-0017: RPA behaves predictably and consistently when positive control is lost
- L0-FCH-CRT-0026: Operationally relevant equipment behavior is predictable and unambiguous
- L0-FCH-CRT-0027: Equipment behavior enables crew intervention appropriate to the task
- L0-FCH-CRT-0010: Non-safety-critical systems, equipment and payload do not adversely affect safety-critical systems

## References
- ADR 015: CAN#2 Low-Speed Bus for GNSS, Remote ID, Telemetry, Command Input and External Devices
- ADR 002: Three-Unit Primary / Secondary / Monitor Compute Architecture
- ADR 006: Telemetry Radio Interface
- ADR 008: Payload Communication over an Ethernet LAN
- SBUS format (bolderflight, UZH); ExpressLRS SBUS source and documentation; RadioMaster ER8; ArduPilot RC systems, radio failsafe, MAVLink RC input and GCS failsafe pages; PX4 manual control and safety pages; MAVLink manual control service and message definitions (URLs in the sources table)
