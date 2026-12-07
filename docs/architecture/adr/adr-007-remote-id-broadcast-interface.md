# ADR 007: Remote ID Broadcast Module Interface (DroneCAN primary, MAVLink UART alternative)

Date: 2026-12-06

## Status
Proposed. Bus assignment amended by ADR 015 (2026-12-07): the Remote ID module is on CAN#2.

## Context

The RPA must broadcast its identification and position (HLF-011 "Provide Aircraft Information Broadcasting") so that it can be operated where Remote ID is required. The decision maker has asked for Remote ID broadcasting as part of preparing for operations in controlled airspace. This ADR selects how the FCH connects to a Remote ID (RID) broadcast module. It does not select the module supplier or the broadcast technology inside the module.

### Regulatory status (Canada)

**Sources** (retrieved 2026-12-06):

| Short name | Source |
|---|---|
| TC NPA summary | https://tc.canada.ca/en/aviation/drone-safety/summary-notice-proposed-amendment-npa-2026-005-information-sessions (Transport Canada, Summary of NPA 2026-005 Information Sessions, modified 2026-08-14). The NPA text itself (https://wwwapps.tc.gc.ca/saf-sec-sur/2/npa-apm/npaapmr.aspx?id=3073&GoCTemplateCulture=en-CA) was not read. |
| CAR 901.46 | https://laws-lois.justice.gc.ca/eng/regulations/SOR-96-433/section-901.46.html (current to 2026-11-12) |
| CAR 901.71 | https://laws-lois.justice.gc.ca/eng/regulations/SOR-96-433/section-901.71.html (current to 2026-11-12) |
| drone1.ca | https://drone1.ca/rules-licensing/drone-remote-id-canada/ (secondary source, dated 2026-11-07; used only where marked) |

- **Remote ID is not required in Canada today.** It is proposed in NPA 2026-005. Requirements "would come into force later, with full implementation for drone pilots anticipated in 2030", after publication in the Canada Gazette, Part II (TC NPA summary, Q21). drone1.ca gives the NPA publication date as 2026-06-08, comments until 2026-09-09, and draft rules in Canada Gazette Part I in 2027 (not confirmed on the TC page).
- **Scope of the proposal**: drones from 250 g up to and including 150 kg, by weight (TC NPA summary). Exemptions: declared community-based-organization fixed sites, and an SFOC-RPAS that allows operation without Remote ID. **The proposal is not tied to controlled airspace.**
- **Content**: "the position of the drone, the position of the ground control station (or where the drone took off), and a unique identifier" (Q10). If the control station has no GNSS, the take-off location is sent instead (Q5). Whether pilot location is included is under review (Q10). Altitude, velocity, emergency status and timestamps are not mentioned on the TC page.
- **Transmission**: "an unencrypted broadcast signal directly from the drone, either through Wi-Fi or Bluetooth" (Q10). Network Remote ID is also mentioned (Q11). Bluetooth version, Wi-Fi mode and rate are not given.
- **Means of compliance**: TC "will look to use internationally-recognized, industry consensus standards" (Q4); no standard is named on the TC page. drone1.ca states the proposal references ASTM F3411 (version not given).
- **Retrofit**: drones without built-in Remote ID would comply "by retrofitting a device onto the drone" using broadcast modules (Q3). The Remote ID would be added to the drone's registration in the Drone Management Portal (Q1).
- **ADS-B**: "TC would prohibit manufacturers from using ADS-B to comply with Remote ID requirements" (Q6); drones over 150 kg may be required to use ADS-B or other tracking as an SFOC-RPAS condition.
- **Purpose**: Remote ID is not intended for air traffic management, deconfliction or detect-and-avoid (Q9).
- **Controlled airspace today**: CAR 901.71(1) requires an authorization from the air traffic services provider; the provider may request information including aircraft category, registration and characteristics, lost-link procedures, emergency procedures and "any other information ... necessary for the provision of air traffic management". It names no equipment. CAR 901.46 requires a **transponder and automatic pressure-altitude reporting** in transponder airspace (s. 601.03), unless the ATC unit authorizes the operation without them. Neither section mentions Remote ID.

### Key Requirements
- No L0 requirement currently covers Remote ID; NPA 2026-005 is not yet in force (see Open items).
- **L0-FCH-CRT-0010**: Non-safety-critical systems, equipment and payload do not adversely affect safety-critical systems (applies to the RID module sharing a bus with flight-critical equipment)

### Design Constraints
- Three compute units (ADR 002). The navigation solution (HLF-002) is in the compute units; GNSS reaches them per ADR 004.
- CAN with DroneCAN is used for the ESCs (ADR 003) and is the primary GNSS interface (ADR 004).
- UARTs are used for the telemetry radio (ADR 006) and as the GNSS fallback (ADR 004).
- Operator information (operator ID, operator/control-station location) originates at the ground control station and reaches the RPA over the C2 link (ADR 006, MAVLink).

### Module and protocol information

**Sources** (retrieved 2026-12-06):

| Short name | Source |
|---|---|
| MAVLink ODID | https://mavlink.io/en/services/opendroneid.html (MAVLink Open Drone ID service) |
| ArduRemoteID | https://github.com/ArduPilot/ArduRemoteID (README) |
| AP RemoteID | https://ardupilot.org/copter/docs/common-remoteid.html (ArduPilot, Remote ID) |
| PX4 RemoteID | https://docs.px4.io/v1.18/en/peripherals/remote_id.html (PX4 Guide v1.18, Remote ID). Only the first part of the page was read verbatim; the remainder is from a summary and should be verified. |
| Holybro RID | https://holybro.com/products/remote-id (product page) and https://docs.holybro.com/radio/remote-id/setup-and-configuration |

**OpenDroneID protocol (MAVLink ODID).**
- Standards supported by the message set: ASTM F3411 (Remote ID and Tracking) and ASD-STAN prEN 4709-002 (Direct Remote Identification).
- Broadcast methods: Bluetooth 4 legacy advertising, Bluetooth 5 long range with extended advertising, Wi-Fi NAN, Wi-Fi beacon.
- Messages: OPEN_DRONE_ID_BASIC_ID, _LOCATION, _AUTHENTICATION, _SELF_ID, _SYSTEM, _OPERATOR_ID, _MESSAGE_PACK, _ARM_STATUS, _SYSTEM_UPDATE.
- Rates: LOCATION at least once per second; other messages every 3 s (some regions require BASIC_ID and SYSTEM every 1 s).
- Roles: the autopilot streams BASIC_ID and LOCATION. The ground control station enters SELF_ID, SYSTEM (operator location) and OPERATOR_ID and sends them to the RID transmitter, "possibly via the autopilot component".
- Arming: the autopilot must listen to ARM_STATUS and not allow the aircraft to be airborne before the RID transmitter is ready. A missing HEARTBEAT from the transmitter is a malfunction.
- Transport: MAVLink over serial, or the DroneCAN messages, which "are an exact mirror of the MAVLink messages" (ArduRemoteID).

**Reference module: Holybro Remote ID (SKU 18089).**

| | Holybro Remote ID module |
|---|---|
| Interfaces | 1 x JST-GH 4-pin CAN (DroneCAN); 1 x JST-GH 6-pin TELEM (UART, MAVLink) |
| Supply | 5 V from the TELEM or CAN port (current not stated) |
| Radio | Espressif ESP32-C3; Bluetooth and Wi-Fi 2.4 GHz, +20 dBm (100 mW); detection range > 5 km depending on receiver |
| Firmware | ArduRemoteID (open source, GPL-2.0); OTA update through a web interface with signed firmware |
| Approvals | FCC (FCC ID 2AP22-REMOTEID) and CE; ASTM F3411 not named on the product page |
| Own GNSS | Not stated; uses position from the flight controller |
| Temperature | -40 to +85 °C |
| Size / mass | 38 x 26.5 x 11.5 mm with case; 27.5 g with case and antenna, 4 g PCB only |
| Price at retrieval | USD 29.59 with case, USD 19.99 without |
| Notes | "primarily targeting drone manufacturers and system integrators"; "does not include serial number" |

- Holybro recommends DroneCAN for configuration because "the MAVLink interface only supports editing integer parameters".
- ArduPilot settings: DroneCAN uses `DID_CANDRIVER` = 1 and `DID_MAVPORT` = -1; serial uses `DID_MAVPORT` = port number, `DID_CANDRIVER` = 0, 57600 bit/s, MAVLink 2 (Holybro RID). PX4 uses TELEM2 at 57600 bit/s for serial modules and `COM_ARM_ODID` for the arming check and failsafe (PX4 RemoteID).
- Tamper resistance in ArduRemoteID: `LOCK_LEVEL` = 1 blocks parameter changes over DroneCAN or MAVLink (changes then need signed SecureCommand); `LOCK_LEVEL` = 2 also burns ESP32 eFuses and blocks USB flashing permanently. ArduPilot also needs a special autopilot firmware build that enables Remote ID and blocks non-compliant firmware loads (AP RemoteID).
- Other OpenDroneID modules listed by ArduPilot include CubePilot Cube ID / Cube ID_CAN, Dronetag, BlueMark DroneBeacon and mRo RemoteID (AP RemoteID).

## Decision

The FCH will connect to an **external Remote ID broadcast module** that implements the OpenDroneID message set:

1. **DroneCAN as the primary interface.** The RID module is a node on the FCH CAN bus and exchanges the DroneCAN OpenDroneID messages (the mirror of the MAVLink set). The Holybro Remote ID module (JST-GH 4-pin CAN, 5 V) is the reference module.
2. **MAVLink over UART as the alternative interface** for modules without DroneCAN: the Pixhawk DS-009 6-pin JST-GH serial pinout of ADR 006, 3.3 V logic, 57600 bit/s, MAVLink 2. It is used only if a module without DroneCAN is selected.
3. **The FCH is the source of BASIC_ID and LOCATION data**: position, altitude, velocity and time come from the FCH navigation solution (HLF-002, ADR 004, ADR 005); LOCATION at least once per second.
4. **Operator data is relayed by the FCH**: OPERATOR_ID, SELF_ID and SYSTEM (operator or take-off location) received from the ground control station over the C2 link (ADR 006) are forwarded to the RID module. Where no operator location is available, the take-off (home) location is sent, consistent with NPA 2026-005 Q5.
5. **The RID module's ARM_STATUS is an arming condition**: the FCH does not allow take-off while the module is absent, not ready, or not sending HEARTBEAT, and reports a loss of the module in flight to the operator.

The following are **not part of the baseline**:
- ADS-B Out as a means of Remote ID (TC proposes to prohibit it; NPA 2026-005 Q6);
- Network Remote ID;
- Remote ID transmission built into the FCH (see Alternative 3).

The following are **not decided here** (see Open items): the CAN bus the module is on, which compute unit sends the data, the module supplier, the in-flight behavior on loss of Remote ID, and the means of compliance once the Canadian rules are final.

## Consequences

### Positive
✅ Uses the CAN/DroneCAN stack already required for the ESCs (ADR 003) and GNSS (ADR 004); no UART is used, which leaves UARTs for the telemetry radio (ADR 006) and the GNSS fallback.
✅ On CAN, the module's HEARTBEAT and ARM_STATUS are visible to every compute unit on the bus, so the Monitor (ADR 002) can check Remote ID readiness without extra wiring.
✅ OpenDroneID is open and supported by ArduPilot, PX4 and several module vendors; the same messages run over DroneCAN and MAVLink, so the UART alternative needs no change in data content.
✅ An external, certified module keeps the radio approvals (FCC/CE, and the future Canadian means of compliance) outside the FCH, and matches TC's proposed retrofit path (NPA 2026-005 Q3).
✅ The module draws its position from the FCH, so the broadcast position is the same as the navigation solution shown to the pilot (L0-FCH-CRT-0001/0002), and no second GNSS is needed.
✅ Remote ID traffic is low (about 1 message per second for LOCATION, others every 1 to 3 s), so the added CAN load is small.

### Negative
⚠️ **Remote ID does not by itself enable controlled-airspace operation.** Under the current CARs, controlled airspace needs an ATC authorization (901.71), and transponder airspace needs a transponder with altitude reporting unless ATC waives it (901.46). These are separate from this ADR.
⚠️ **The Canadian rule is not final.** The standard, message content, transmission technology and compliance process may change before the regulation is published (full implementation expected in 2030). The module choice may need to change; the interface should not.
⚠️ **A non-safety-critical node on the flight-critical CAN bus.** A failed RID module could load or disturb the bus shared with the ESCs (ADR 003) and GNSS (ADR 004). This must be shown not to affect safety-critical functions (L0-FCH-CRT-0010), or the module must be put on a separate bus. *(ADR 013: the RID module is not on the dedicated ESC bus; the remaining concern is its effect on GNSS if it shares the GNSS bus.)* *(ADR 015: the concern now applies to CAN#2, where the module shares the bus with GNSS and CAN command input on that unit.)*
⚠️ **Operator data depends on the C2 link and the ground station.** The FCH must forward OPERATOR_ID, SELF_ID and SYSTEM from MAVLink to DroneCAN; without them, only the take-off location can be sent.
⚠️ **Arming depends on the module.** A RID fault blocks take-off; the in-flight response to a RID failure must be defined so that it does not create a larger hazard.
⚠️ **Tamper resistance spans the module and the FCH.** ArduRemoteID offers `LOCK_LEVEL` and signed firmware, but the FCH software must also prevent disabling Remote ID; ArduPilot needs a special firmware build for this.
⚠️ The Holybro module has no serial number for registration ("does not include serial number") and is aimed at integrators; a module with a serial number may be needed for registration in the Drone Management Portal.
⚠️ The Holybro product page does not state the supply current or name ASTM F3411; these are to be confirmed with the supplier.

### Neutral
- The UART alternative uses the same connector pinout as the telemetry radio (ADR 006), so either port type can be built from the same design.
- ADS-B remains relevant only for drones over 150 kg under an SFOC-RPAS, which is outside the current scope.
- PX4 v1.14 did not process ARM_STATUS, SELF_ID or OPERATOR_ID; the FCH software must implement the full message set rather than rely on that behavior.

### Open items
1. **Regulatory tracking**: follow NPA 2026-005 through Canada Gazette Parts I and II; read the NPA text; add an L0 requirement for Remote ID once the means of compliance is known (ASTM F3411 version, Bluetooth/Wi-Fi mode, rates, declaration process, serial number).
2. **Controlled-airspace equipment**: a separate decision is needed on the transponder and altitude reporting for transponder airspace (CAR 901.46) and on the information given to ATC for authorization (CAR 901.71).
3. **CAN bus assignment**: whether the RID module shares the ESC/GNSS bus or has its own bus, and the bus-load and fault-containment analysis for L0-FCH-CRT-0010. *ADR 013: the ESC bus is excluded; whether the RID module shares the GNSS bus or has its own remains open.* *ADR 015: the Remote ID module is on CAN#2 (low speed) of one unit, which it shares with GNSS and other low-speed devices; which unit, and the fault-containment analysis, are ADR 015 open items 2 and 5.*
4. **Source unit**: which compute unit sends BASIC_ID and LOCATION and forwards operator data, and how the other units take over if it fails (ADR 002).
5. **In-flight loss of Remote ID**: alert only, or a defined failsafe (HLF-009).
6. **Module selection**: supplier, serial number, ASTM F3411 compliance, supply current, antenna placement relative to the telemetry and GNSS antennas.
7. **Tamper resistance**: how the FCH prevents Remote ID being disabled or altered, and the module lock level.
8. **Ground station support**: entry of operator ID and operator location in the chosen ground control station, and their transport over the C2 link (ADR 006).

## Alternatives

These were assessed by the author of this ADR for review and were not stated by the decision maker.

### Alternative 1: MAVLink over UART as the primary interface
- **Pros**: direct path for operator data from the C2 link; supported by every module listed; independent of the CAN bus.
- **Cons**: uses a UART already in demand (ADR 004, ADR 006); point-to-point, so only one compute unit sees the module; Holybro reports that the MAVLink interface can only edit integer parameters.

### Alternative 2: Stand-alone broadcast module (no FCH interface)
- **Pros**: no FCH hardware or software; own GNSS and battery; supported as a retrofit by TC (NPA 2026-005 Q3).
- **Cons**: position is independent of the FCH navigation solution; no arming interlock or failure reporting through the FCH; extra mass and battery.

### Alternative 3: Remote ID transmitter integrated on the FCH board
- **Pros**: no external module or cable; can use the FCH's own monitoring.
- **Cons**: puts a Bluetooth/Wi-Fi radio and its approvals inside the flight hardware; the Canadian requirements are not final, so the design could need rework; the radio becomes part of the airborne electronic hardware scope.

### Alternative 4: ADS-B Out
- **Pros**: seen by manned aircraft and ATC.
- **Cons**: TC proposes to prohibit ADS-B as a means of Remote ID for drones up to 150 kg (NPA 2026-005 Q6).

## Affected Functions

High-Level Functions:
  - HLF-011: Provide Aircraft Information Broadcasting
  - HLF-009: Provide Emergency & Failsafe Management
  - HLF-002: Provide Navigation Solution (data source)

Low-Level Functions:
  - LLF-HLF-011-01: Broadcast Aircraft Identity
  - LLF-HLF-011-02: Broadcast Position
  - LLF-HLF-011-03: Broadcast Altitude
  - LLF-HLF-011-04: Broadcast Velocity
  - LLF-HLF-011-05: Broadcast Status

## Related Requirements
- L0-FCH-CRT-0010: Non-safety-critical systems, equipment and payload do not adversely affect safety-critical systems
- L0-FCH-CRT-0001: RPAS indicates RPA lateral position to the pilot within ±10 m in controlled airspace (same position source)
- L0-FCH-CRT-0002: RPAS indicates RPA altitude to the pilot within ±16 m in controlled airspace (same altitude source)

## References
- ADR 015: CAN#2 Low-Speed Bus for GNSS, Remote ID, Telemetry, Command Input and External Devices
- ADR 013: Dedicated ESC CAN Bus with DroneCAN Control and MAVLink Tunneled over DroneCAN, and PWM Outputs for Analog-Input ESCs
- ADR 002: Three-Unit Primary / Secondary / Monitor Compute Architecture
- ADR 003: Use CAN Bus with Optional PWM Output for Motor (ESC) Control in Multirotor Configurations
- ADR 004: GNSS Receiver Data Interfaces
- ADR 005: GNSS Time Synchronization Using a PPS Input
- ADR 006: Telemetry Radio Interface
- Transport Canada NPA 2026-005 information-session summary; CARs 901.46 and 901.71; MAVLink Open Drone ID service; ArduRemoteID; ArduPilot and PX4 Remote ID pages; Holybro Remote ID module (URLs in the sources tables)
