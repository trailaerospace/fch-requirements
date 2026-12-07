# ADR 008: Payload Communication over an Ethernet LAN (video bypasses the FCH)

Date: 2026-12-06

## Status
Proposed. Amended 2026-12-07: LAN architecture (section 7): Primary only on the LAN, managed switch in a separate box, ground commands and payload control over the video/IP radio. Open items 1, 2 and 9 closed.

## Context

The FCH manages external payloads (HLF-006 "Provide Payload Management"): it commands them, collects their data and monitors their health. The decision maker has decided that **all payload communication is conducted over a LAN**:
- the payload sends **video over the LAN** to the **video transmitter**, which carries it to the ground as a **GStreamer** stream;
- the payload's **digital data** is collected over the same LAN.

This ADR records that decision and defines how the FCH connects to the payload LAN. It does not select the payload, the video transmitter or the video downlink.

### Key Requirements
- **L0-FCH-CRT-0010**: Non-safety-critical systems, equipment and payload do not adversely affect safety-critical systems. Payload "must not become a path for failures, interference or resource contention" (rationale); the acceptance criteria include data and software faults injected at the interfaces.

### Design Constraints
- Three compute units (ADR 002); the payload is not safety-critical, while the compute units are.
- The telemetry/C2 link is a SiK radio on a UART (ADR 006). Its air rate is 2 to 250 kbit/s (64 kbit/s default), so it cannot carry video.
- GNSS time and a PPS input are available in the FCH (ADR 005), relevant to time-stamping payload data.

### Information

**Sources** (retrieved 2026-12-06):

| Short name | Source |
|---|---|
| STM32 lists | `docs/reference_information/STM32H5_ProductsList.xlsx` and `STM32H7_ProductsList.xlsx` (ST product selector exports) |
| AP network | https://ardupilot.org/copter/docs/common-network.html (ArduPilot, Networking) |
| PX4 Ethernet | https://docs.px4.io/main/en/advanced_config/ethernet_setup.html (PX4 Ethernet setup). Read only as a summary; verify before quoting. |
| PX4 6X | https://docs.px4.io/main/en/flight_controller/pixhawk6x.html (Holybro Pixhawk 6X). Ethernet details read only as a summary. |
| MAVLink camera | https://mavlink.io/en/services/camera.html (Camera Protocol v2). The later part of the page was read only as a summary. |
| MAVLink gimbal | https://mavlink.io/en/services/gimbal_v2.html (Gimbal Protocol v2) |
| GStreamer | https://gstreamer.freedesktop.org/documentation/rtp/rtph264pay.html, https://gstreamer.freedesktop.org/documentation/udp/udpsink.html, https://gstreamer.freedesktop.org/documentation/net/gstptpclock.html, https://github.com/GStreamer/gst-rtsp-server |
| RTP payload RFCs | RFC 6184 (H.264), https://www.rfc-editor.org/rfc/rfc6184; RFC 7798 (H.265/HEVC), https://www.rfc-editor.org/rfc/rfc7798 |

**Ethernet on the candidate MCUs (STM32 lists).**
- STM32H5: 43 of 85 part numbers have Ethernet, all listed as "100Mbps (IEEE 1588)", 1 port (STM32H563, H573, H5E4/H5E5, H5F4/H5F5).
- STM32H7: 102 of 149 part numbers have Ethernet, listed as "100Mbps (IEEE 1588)" (83 with 1 port listed, 19 with no port count given).
- So each compute unit can have **one 10/100 Ethernet MAC** with IEEE 1588 time-stamping, and needs an external PHY.

**Flight-controller Ethernet in practice.**
- Pixhawk 6X and CubeRed "provide Ethernet MAC interfaces" (AP network). The Pixhawk 6X has an integrated Microchip Ethernet PHY, 100 Mbit/s, described for "Transformerless Applications", and its FMU MCU is an STM32H753 (PX4 6X, summary).
- Cabling: "4 or 5 pin JST-GH or Picoblade connectors are used"; short runs of 1 to 2 m can use two twisted pairs of 22 to 24 AWG wire, and full CAT5 cable may be needed for longer runs (AP network). No pinout was found in text.
- Topology: peripherals on an Ethernet switch with the autopilot; "if a device is a controllable object to the autopilot, it would be a server", while a continuous data stream would be a client (AP network). ArduPilot provides four configurable UDP/TCP ports (`NET_P1_TYPE` to `NET_P4_TYPE`), static IP by default (192.168.144.14) or DHCP (`NET_DHCP`).
- PX4: MAVLink over UDP, port 14550 for a ground station and 14540 for an onboard computer; static default address 10.41.10.2 with DHCP-then-fallback; uXRCE-DDS over UDP for ROS 2 (PX4 Ethernet, summary).
- None of the pages read shows video passing through the flight controller; none warns about video bandwidth on the flight-controller network.

**Payload control over MAVLink.**
- Camera Protocol v2: cameras send HEARTBEAT with type `MAV_TYPE_CAMERA`; the ground station requests `CAMERA_INFORMATION`; still capture with `MAV_CMD_IMAGE_START_CAPTURE` and `CAMERA_IMAGE_CAPTURED` per image, "intended for geo-tagging"; video with `MAV_CMD_VIDEO_START_CAPTURE`; streams are described by `VIDEO_STREAM_INFORMATION` (transport, encoding, resolution, frame rate, status). Non-MAVLink cameras can be proxied by the autopilot or by a camera manager on a companion computer.
- Gimbal Protocol v2: the gimbal manager is "by default implemented on the autopilot"; the manager sends `GIMBAL_DEVICE_SET_ATTITUDE` and `AUTOPILOT_STATE_FOR_GIMBAL_DEVICE`; the device broadcasts `GIMBAL_DEVICE_ATTITUDE_STATUS` (about 10 Hz). The protocol is transport-agnostic.

**Video over the LAN with GStreamer.**
- H.264 is carried over RTP per RFC 6184 (H.265 per RFC 7798) with a 90 kHz RTP timestamp clock. GStreamer's `rtph264pay` packs H.264 into RTP; `config-interval` controls SPS/PPS insertion (0 disabled, -1 with every IDR frame), which matters for a receiver joining mid-stream.
- `udpsink` "sends UDP packets to the network" and "can be combined with RTP payloaders to implement RTP streaming"; properties `host` (unicast or multicast group, default localhost) and `port` (default 5004). An RTSP server library (gst-rtsp-server) is also available.
- GStreamer implements a PTP (IEEE 1588-2008) slave-only clock so that a pipeline can synchronize to a PTP master on the network.
- No source read gave typical bitrates for 720p/1080p streams; the bitrate is set by the payload/transmitter configuration.

## Decision

1. **Payload LAN**: all payload communication uses a switched **Ethernet LAN (IPv4)**. The payload(s), the video transmitter and the FCH are nodes on an **Ethernet switch**.
2. **Video does not pass through the FCH.** The payload streams video as **RTP over UDP (H.264 or H.265), produced with GStreamer**, addressed to the video transmitter, which carries it to the ground. The FCH does not receive, forward or process video.
3. **FCH LAN port**: one **10/100 Mbit/s Ethernet port** (MCU MAC with external PHY, 100BASE-TX, two twisted pairs) on a locking JST-GH connector, on the compute unit that performs payload management (see Open items).
4. **Payload data and control**: the FCH collects payload digital data and sends payload commands over **UDP/IP**. MAVLink 2 over UDP is used for payloads that support it (Camera Protocol v2, Gimbal Protocol v2, with the FCH as gimbal manager); payload-specific UDP or TCP protocols are allowed for other payloads, with the FCH as client for data streams and server for devices it controls (ArduPilot convention).
5. **Protection of the FCH from LAN traffic**:
   - video is sent **unicast** to the video transmitter's address (not broadcast; multicast only with IGMP snooping on the switch), so it is not delivered to the FCH port;
   - the FCH uses MAC address filtering and drops all traffic not addressed to it, and bounds the CPU time and buffers spent on LAN traffic;
   - the FCH has **static IP addresses** and does not depend on a DHCP server to fly.
6. **Time**: the Ethernet MAC's IEEE 1588 support is kept available, so the FCH can later act as a PTP time source (derived from GNSS/PPS, ADR 005) for payload time-stamps and video. Whether PTP is used is not decided here.

The following are **not part of the baseline**:
- routing payload video or bulk payload data over the SiK telemetry link (ADR 006);
- an Ethernet switch inside the safety-critical part of the FCH (see Open items);
- Ethernet links between the compute units (the inter-unit links are defined in ADR 010).

### 7. LAN architecture (amendment, 2026-12-07)
Decided by the decision maker: the **FCH (Primary), the high-speed video/IP radio ("HighSpeed RX/TX") and the payload** share one LAN through a switch. The payload sends video to the radio. **Ground commands** (ADR 009 LAN control input) and **payload–FCH communication** run over the same network.

1. **Only the Primary is on the LAN** (Option A). The Secondary and the Monitor are not connected to the switch, so the switch gives no Primary–Secondary data path and no shared fault point between them (ADR 010). Payload management (HLF-006) and the LAN control input are on the Primary.
2. **The switch is a separate box**, outside the FCH. It is not part of the FCH hardware or of the FCH requirement set; the FCH requirements on it are stated as interface requirements (items 3 to 6).
3. **Managed switch with a fixed configuration** (loaded from straps or EEPROM; no configuration access from the network in flight):
   - **VLANs**: a control VLAN (FCH, radio, payload control) and a video VLAN (payload and radio only), so video never reaches the FCH port; the radio and payload ports carry both VLANs;
   - **priority (QoS)**: control traffic on the higher-priority queue, video on the lower;
   - **ingress rate limiting and broadcast-storm protection** on the payload port;
   - IGMP snooping if multicast video is used (item 5).
4. **Switch power**: the switch is not powered from the payload supply. Its supply arrangement is chosen so that a switch failure only removes the LAN (Open item 10).
5. **Switch or radio failure is a loss of the LAN control input.** It is handled by ADR 009: SBUS takes over if present, otherwise the lost-link behavior (L0-FCH-CRT-0017). The FCH detects it by the HEARTBEAT and `MANUAL_CONTROL` timeouts and annunciates it.
6. **Command priority over the radio**: the video/IP radio must forward command and telemetry traffic ahead of video when its air link is congested (radio selection criterion, Open item 11).
7. **Command authentication**: MAVLink 2 message signing, or at least source-address filtering, for commands received over the LAN (Open item 8).
8. **Payload power**: the FCH switches the payload supply with a discrete output, so a hung payload can be power-cycled (LLF-HLF-006-02).

```
  Ground <=> [Video/IP radio]
                  | trunk: control VLAN + video VLAN
        +---------+-----------------------+
        | Managed Ethernet switch (box)   |
        | control VLAN: high priority     |
        | video VLAN:   low priority      |
        +----+----------------------+-----+
             | control VLAN         | video VLAN + control VLAN, rate-limited
        [FCH Primary LAN]      [Payload / EO unit]
```

## Consequences

### Positive
✅ Video (the largest data flow) goes straight from the payload to the video transmitter, so its bandwidth and failures do not reach the FCH processors.
✅ One network for video, data and control: new payloads are added by plugging into the switch, with standard IP tools and GStreamer on the ground.
✅ The STM32H5/H7 parts under consideration have a 10/100 MAC with IEEE 1588, so no extra communication chip is needed apart from the PHY.
✅ MAVLink Camera and Gimbal Protocols v2 work over UDP and are supported by common ground stations, so standard payloads need no custom FCH protocol.
✅ IEEE 1588 on the MAC and GNSS/PPS time in the FCH (ADR 005) allow payload data and video to be time-stamped against the navigation solution (geotagging).
✅ The video downlink is separate from the SiK C2 link, so video load cannot starve commands and telemetry.

### Negative
⚠️ **The LAN is a shared fault path into a safety-critical unit.** A babbling payload, a broadcast storm, a misconfigured multicast stream or malformed packets reach the FCH port. The FCH must show that no LAN fault degrades flight functions (L0-FCH-CRT-0010): MAC filtering, rate limits, bounded processing, and fault injection testing.
⚠️ **One MAC per MCU.** Only one compute unit can be on the LAN without extra hardware, so payload management depends on that unit (ADR 002).
⚠️ **The switch is a single point of failure for the payload** (not for flight). Where it is built, how it is powered, and whether it is managed (VLANs, IGMP snooping, rate limiting) affect L0-FCH-CRT-0010 and the payload's availability.
⚠️ **100 Mbit/s is the FCH port limit.** Video is not meant to reach it; if a payload sends high-rate data that the FCH must collect, the rate must fit the MCU's processing and memory budget, not only the link speed.
⚠️ **Ethernet adds hardware**: an external PHY, magnetics or a transformerless coupling circuit, and EMI/ESD protection on the connector. The transformerless option (Pixhawk 6X) has less isolation from payload ground faults.
⚠️ **Mixed protocols**: MAVLink payloads and payload-specific protocols each need a driver in the FCH.
⚠️ **UDP gives no delivery guarantee.** Loss of payload data or commands must be detected at application level (sequence numbers, acknowledgments, timeouts) where it matters.

### Neutral
- The video transmitter and video downlink, including the ground-side GStreamer pipeline and port numbers, are outside the FCH and are not selected here.
- Whether the payload streams directly as RTP/UDP or serves RTSP is a payload choice; the FCH only needs the stream URI if it publishes `VIDEO_STREAM_INFORMATION` on behalf of a non-MAVLink camera.
- The TCP/IP stack and its certification evidence become part of the FCH software scope (L0-FCH-CRT-0015 applies only if containment depends on it).

### Open items
1. ~~**Which compute unit is on the LAN**~~: **Closed (section 7)**: the Primary only. After a Primary failure, payload management and the LAN control input are lost; the payload is not safety-critical, and SBUS remains on every unit (ADR 009). Whether the Secondary's Ethernet PHY and connector are fitted for other configurations (for example the octocopter) is Open item 12.
2. ~~**Switch**~~: **Closed (section 7)**: separate box, managed, VLAN separation, QoS and rate limiting. Port count, switch product and power source: Open item 10.
3. **Physical layer**: 100BASE-TX with magnetics, transformerless, or 100BASE-T1 (single pair); connector pinout, cable length, shielding, ESD and isolation.
4. **Address plan and ports**: subnet, static addresses for the FCH, payloads and video transmitter; MAVLink UDP ports; video destination port.
5. **Payload data**: list of payload data types, rates and protocols the FCH must collect, store (LLF-HLF-007-03 flight log) or relay; budget for MCU load.
6. **Video stream parameters**: codec (H.264/H.265), resolution, frame rate, bitrate, RTP vs RTSP, and SPS/PPS repetition (`config-interval`) for receivers joining mid-stream.
7. **Time synchronization**: whether PTP is used, with the FCH as master derived from GNSS/PPS (ADR 005), and the accuracy needed for geotagging.
8. **Network security**: whether payload or video traffic must be authenticated or encrypted, and how the FCH rejects commands from unexpected LAN nodes.
9. ~~**Payload command path from the ground**~~: **Closed (section 7)**: the video/IP radio carries a bidirectional IP link; ground commands and payload commands use the LAN. The SiK link (ADR 006) remains for telemetry and commands.
10. **Switch box definition**: port count, switch product, power source (not the payload supply; for example from the vehicle power distribution), environmental qualification, VLAN and QoS configuration, and how the configuration is controlled.
11. **Video/IP radio selection**: bidirectional IP link, QoS for command and telemetry traffic, latency for `MANUAL_CONTROL`, and behavior when the air link is congested.
12. **Secondary Ethernet**: whether the Secondary's PHY and connector are fitted (unconnected in the baseline) for future configurations, and if it is ever connected, port isolation between the Primary and the Secondary on the switch (ADR 010).

## Alternatives

These were assessed by the author of this ADR for review and were not stated by the decision maker.

### Alternative 1: Video through the FCH (FCH forwards video to the transmitter)
- **Pros**: one connection from the payload; the FCH can overlay or record.
- **Cons**: puts the largest data flow through a safety-critical MCU with a 100 Mbit/s MAC; contradicts L0-FCH-CRT-0010; no benefit for the decided GStreamer path.

### Alternative 2: Payload data and control over UART or CAN, video over LAN
- **Pros**: FCH stays off the LAN entirely; fewer software layers in the FCH.
- **Cons**: contradicts the decision that all payload communication is on the LAN; uses UARTs needed elsewhere (ADR 004, ADR 006) or adds payload traffic to the flight-critical CAN bus (ADR 003).

### Alternative 3: Companion computer as the only FCH-to-LAN gateway
- **Pros**: the companion computer handles payload protocols and the network, and talks to the FCH over one serial link; the FCH has no IP stack.
- **Cons**: adds a computer and its power and failures; serial link limits payload data rates into the FCH.

### Alternative 4: 100BASE-T1 (automotive single-pair Ethernet)
- **Pros**: one twisted pair, lighter cabling, designed for vehicle EMC.
- **Cons**: needs T1 PHYs on every node or media converters; most payloads and video transmitters provide 100BASE-TX.

## Affected Functions

High-Level Functions:
  - HLF-006: Provide Payload Management
  - HLF-007: Provide Health and Status Reporting

Low-Level Functions:
  - LLF-HLF-006-02: Activate and Deactivate Payload
  - LLF-HLF-006-03: Process Payload Commands
  - LLF-HLF-006-04: Stream Payload Data
  - LLF-HLF-006-05: Monitor Payload Health
  - LLF-HLF-007-03: Record Flight Log

## Related Requirements
- L0-FCH-CRT-0010: Non-safety-critical systems, equipment and payload do not adversely affect safety-critical systems

## References
- ADR 002: Three-Unit Primary / Secondary / Monitor Compute Architecture
- ADR 005: GNSS Time Synchronization Using a PPS Input
- ADR 006: Telemetry Radio Interface
- STM32H5 and STM32H7 product lists (docs/reference_information); ArduPilot Networking; PX4 Ethernet setup and Pixhawk 6X pages; MAVLink Camera Protocol v2 and Gimbal Protocol v2; GStreamer rtph264pay, udpsink, PTP clock and gst-rtsp-server; RFC 6184; RFC 7798 (URLs in the sources table)
