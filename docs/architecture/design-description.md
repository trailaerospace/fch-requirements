# Flight Control Hardware (FCH): Design Description

| | |
|---|---|
| **Company** | **Trail Aerospace Inc.** |
| Document | FCH Design Description |
| Date | 2026-12-07 |
| Status | Draft, for the hardware developer |
| Sources | ADR 001 to ADR 017 (`docs/architecture/adr/`), L0 requirements (`docs/requirements/L0/`), sensor options workbook v0.1 |

This document gives an overview of the FCH design, so that the hardware developer can start on the schematic and the board partitioning. It summarizes the architecture decisions; the ADRs are the authoritative source, and each section names the ADR to read for details. Items still open are marked **(open)** and listed in section 8.

---

## 1. The FCH is a Configurable Element

Under the Canadian Aviation Regulations (CAR 101.01, Subpart 901), an RPAS is defined as a **set of configurable elements**: the RPA, its control station, the command and control links, and any other system elements required during flight. The manufacturer's declaration (CAR 901.194) names the configurable elements of the RPAS model, and Standard 922 requires the RPAS, "including any configurable elements", to meet its safety and reliability requirements.

The FCH is developed as **one configurable element**: the flight control hardware (the electronic boards for autonomous flight control) that is declared as part of an RPAS. This has three consequences for the design:

- **It is a product, not a one-off.** The FCH is certified first on one aircraft (section 3.3), but it is designed to be installed in other RPAS models as well.
- **Its configuration is controlled.** The hardware part number and the software loaded in the three processors are recorded together as one FCH configuration (ADR 017). A modified RPAS must still meet Standard 922, and modifications must follow the declarant's instructions (CAR 901.70, 901.96), so the permitted configurations of the FCH must be defined.
- **Its interfaces are configurable by design.** The same hardware supports CAN or PWM ESCs, quadrotor, hexarotor and (future) octocopter layouts, and several GNSS, radio, Remote ID and payload options (section 6). The hardware provides all of these interfaces; the configuration (parameters, harness) selects which are used.

---

## 2. Redundancy target: ARP94910 VMS Type T2

The FCH is designed as an **SAE ARP94910 VMS Type T2** system (ADR 001). ARP94910 is the SAE specification guide for the flight control (Vehicle Management System) of military unmanned aircraft. It is used here as the design reference for the redundancy level; Transport Canada compliance is shown against CAR Standard 922.

ARP94910 Table 6 describes a T2 system as: *"Duplex or very high integrity simplex digital processors and processor power supplies. Actuation simplex but designed for minimal hardover probability. Analytical redundancy and control reconfiguration to aid safe recovery or flight termination."*

Design targets that follow from T2:

| Target | Value |
|---|---|
| Maximum loss-of-control rate from FCH failures | 1.0 × 10⁻⁵ per flight hour (ARP94910 Table 2) |
| Behavior after failures, by probability per flight hour | ≥ 10⁻³: normal operation (State I); ≥ 10⁻⁴: restricted operation (II); ≥ 10⁻⁵: minimum safe operation, emergency landing possible (III); ≥ 10⁻⁶: controllable to a safe termination (IV); loss of control (V) only below 10⁻⁶ (ARP94910 Table 3) |
| Isolation | Redundant elements are isolated from each other; a failure must not propagate between them (ARP94910 section 3.1.3.2) |

The FCH meets T2 with **duplex processing plus an independent Monitor** (three compute units, section 4), separate power for the two flight units, and simplex actuation (one set of ESCs and motors).

---

## 3. Operations

### 3.1 Possible operations

The FCH is intended for RPAS that carry a payload (for example an electro-optical (EO) camera) beyond or within visual line of sight. Possible operations are:

| Domain | Example operations |
|---|---|
| Civilian | Infrastructure inspection (power lines, pipelines, bridges); mapping and survey; search and rescue support; public safety and security patrol; environmental and wildlife monitoring; agriculture and forestry |
| Government and defence | Surveillance and reconnaissance with an EO payload; border and coastal patrol; training areas and ranges |

The example operations above are illustrative and are for review. The design is driven by the regulatory operations in section 3.2 and by the ARP94910 operating areas in section 3.4.

### 3.2 Civilian aims: CAR operations to be declared

The FCH-equipped RPAS is to be declared for the following operations (CAR Standard 922, Table 1 of section 922.01). The L0 certification requirements (`L0-FCH-CRT-0001` to `0028`) are derived from these sections.

| Operation | RPA size | What the operation allows | Standard 922 sections | Aim for the FCH design |
|---|---|---|---|---|
| CAR 901.87(a) | Small (250 g to 25 kg) | BVLOS in uncontrolled airspace, at least 1 km from a populated area | 922.08(1, 2), 922.09, 922.10, 922.11 | Containment (no single failure takes the RPA outside the operational volume; failures annunciated), loss of control remote or less, predictable lost-link behavior, crew interface |
| CAR 901.87(a) | Medium (25 to 150 kg) | As above | 922.08(3 to 6), 922.09, 922.10, 922.11 | As above, with high-robustness containment: combined failures extremely remote, annunciation with high robustness, hardware and software developed to a recognised standard |
| CAR 901.69(g) | Medium | VLOS, less than 30 m (100 ft) from persons not involved in the operation (Acceptance Letter required) | 922.07 | Safety and reliability: failure-probability targets by kinetic energy, catastrophic failures extremely improbable and never from a single failure, crew alerting, non-critical systems (payload) cannot affect safety-critical systems |
| CAR 901.69(h) | Medium | VLOS in controlled airspace | 922.04, 922.08(1, 2) | Position accuracy (lateral ±10 m, altitude ±16 m) and low-robustness containment |

922.10 (detect and avoid) is not needed in atypical airspace or with a visual observer under Standard 923. The full mapping is in `docs/requirements/L0/fch_certification_applicability.md`.

### 3.3 Certification platform

- **First certification: a quadcopter carrying an EO unit.** The quadcopter uses four CAN ESCs on the Primary's motor bus (section 6.2). The EO unit is on the payload Ethernet LAN; its video goes directly to the video transmitter and does not pass through the FCH (ADR 008).
- **Other platforms.** The FCH can be sold for use on other RPAS. The hardware supports:
  - multirotors with CAN (DroneCAN) ESCs: quadrotor and hexarotor on one motor bus; octocopter as a future configuration (4 motors on the Primary, 4 on the Secondary);
  - multirotors with analog (PWM) ESCs, through the 4 PWM outputs of the Primary and of the Secondary;
  - other payloads on the Ethernet LAN, and external systems (for example detect and avoid) on CAN#2, the external UART and the discretes.

  Each new platform needs its own declaration and safety assessment. The quadrotor has no motor redundancy, so a motor or ESC failure is outside what the FCH can recover.

### 3.4 Government and defence aims: ARP94910 operating areas

For the T2 type, ARP94910 Table 5 gives T2 as the suggested type for **Group 3** aircraft (55 to 1320 lb) in operating areas **A1** (restricted and warning areas, combat zones) and **A2** (sparsely populated areas in Class G airspace, maritime environment). T2 exceeds the suggested type for Groups 1 and 2 in A1 and A2. Operations over densely populated areas or in Class B to E airspace (A3, A4) are above T2 in ARP94910 and need a justified deviation or flight restrictions (ADR 001).

---

## 4. Architecture

### 4.1 Three compute units

The FCH has three compute units: the **Primary**, the **Secondary** and the **Monitor** (ADR 002). Each unit has its own microcontroller (the same part in all three, section 7.1), its own IMU, barometer and magnetometer, and its **own connector set** (ADR 014).

| Unit | Role | Power |
|---|---|---|
| **Primary** | Flies the aircraft in normal operation and commands the motors | Power line A |
| **Secondary** | Independent second unit with its own sensors; its data is compared with the Primary's. In the future octocopter it commands 4 of the 8 motors | Power line B |
| **Monitor** | Compares the Primary and the Secondary, uses its own sensors as an independent third reference, and decides the health of each unit. It listens to the motor bus but never transmits on it | Logical OR of power lines A and B |

### 4.2 Failure response

| Failed unit | Response |
|---|---|
| Primary | Emergency landing or flight termination (selection criteria **(open)**) |
| Secondary | Return home |
| Monitor | Return home |
| Octocopter (future): any single failure on one side (unit, motor bus, ESC or motor) | Controlled emergency landing on the 4 motors of the other side |

### 4.3 Independence rules for the hardware

These rules come from ARP94910 section 3.1.3.2 and ADRs 002, 010, 013 and 014. They apply to every part of the schematic and layout:

1. **No data path between the Primary and the Secondary.** All cross-comparison goes through the Monitor over two separate links (Link A Monitor–Primary, Link B Monitor–Secondary).
2. **Separate power domains.** The Primary and the Secondary each have their own power line. The Monitor is supplied from the OR of both. Every signal that crosses a power-domain boundary goes through a **digital isolator**.
3. **No shared connectors.** Each unit has its own connectors. Units are connected to each other only by external harnesses.
4. **No shared buses.** The CAN buses, PWM outputs and RPM inputs of the Primary and the Secondary are never joined, ORed or switched inside the FCH.
5. **Safe state when unpowered.** Inter-unit discrete lines have pull resistors that give the safe state when the driving unit is unpowered or in reset.
6. **No actuator switching in the FCH.** If a configuration needs one ESC to be driven from either unit, a separate actuator-switching box with voting logic is used. That box is outside the scope of the FCH.

### 4.4 General architecture drawing

![FCH general architecture](diagrams/fch-general-architecture.png)

*Figure 1: FCH general architecture (source: `diagrams/fch-general-architecture.png`).*

Notes on Figure 1:
- **Not all connections are shown.** The drawing shows the units, their on-board sensors, the power arrangement and the main external connections. Connections defined in the ADRs but not drawn include: the CAN#1 listen harness from the Monitor to the Primary (ADR 014), the on-board distribution of the remote control input from the Primary's connector to the Secondary and the Monitor (ADR 009), the USB hub from the external USB port to all three processors (ADR 011), the digital isolators on the inter-unit links and discretes (ADR 010), the role straps and VBUS detection (ADR 017), and the payload power switch output (ADR 008). Section 6 is the reference for the connections.
- **Some connectors are for future growth** and are not used in the certification configuration: for example the Secondary's CAN#1 and PWM/RPM connectors (octocopter and analog-ESC configurations, ADR 013), the spare UART, GPIO and analog inputs, and the Secondary's LAN connector, which is not connected to the network in the baseline (ADR 008 section 7).
- **Labels are connector names, not processor peripherals.** "UART-n", "CAN-n" and "GPIO" name connectors on the drawing; the mapping to processor peripherals (USART, FDCAN, SDMMC, timers) is made in the pin plan (ADR 012 check C1).
- External equipment (motors, telemetry radio, GPS, Remote ID, payload, video radio, Ethernet switch, remote control receiver, power distribution cards and batteries) is outside the FCH boundary and is shown only to indicate where it connects.

### 4.5 Logical connections

Figure 2 shows the main logical connections between the units and the external equipment.

```mermaid
flowchart LR
  PA[Power line A] --> P
  PB[Power line B] --> S
  PA --> OR((OR))
  PB --> OR
  OR --> M

  subgraph P[Primary]
    PMCU[STM32H735ZG<br/>IMU, baro, mag]
  end
  subgraph M[Monitor]
    MMCU[STM32H735ZG<br/>IMU, baro, mag]
  end
  subgraph S[Secondary]
    SMCU[STM32H735ZG<br/>IMU, baro, mag]
  end

  P <-- "Link A + discretes (isolated)" --> M
  S <-- "Link B + discretes (isolated)" --> M

  P -- "CAN#1 motor bus (TX)" --> ESC[ESCs 1-4]
  ESC -. "listen port, TX not wired" .-> M
  P -- "4 PWM / 4 RPM" --> AESC[Analog ESCs, alternative]
  S -- "4 PWM / 4 RPM" --> AESC2[Analog ESCs, alternative]

  P -- CAN#2 --> D1[GNSS, Remote ID, ...]
  S -- CAN#2 --> D2[GNSS, ...]
  M -- CAN#2 --> D3[Monitor's own devices]

  P -- "Ethernet" --> LAN[Managed switch, separate box:<br/>EO unit, video/IP radio]
  USB[External USB-C] --> HUB[USB hub, VBUS-powered]
  HUB --> P
  HUB --> S
  HUB --> M
```

*Figure 2: logical connections.* Notes: only the Primary is on the LAN (ADR 008 section 7). The unit that hosts the telemetry radio is **(open)**; the Primary is shown. The Secondary's CAN#1 is used only in the octocopter.

---

## 5. Interface summary per unit

The table lists what each unit provides. Section 6 describes each interface.

| Interface | Primary | Secondary | Monitor | ADR |
|---|:-:|:-:|:-:|---|
| CAN#1 motor bus: 8 interconnected connectors (6 node ports, 2 listen ports) | ● (motor bus) | ● (used in octocopter only) | ● (listen-only, TX not wired) | 013, 014 |
| CAN#2 low-speed bus | ● | ● | ● | 015 |
| PWM outputs for analog ESCs | 4 | 4 | – | 013 |
| RPM feedback inputs | 4 | 4 | – | 013 |
| Inter-processor data link | Link A | Link B | Links A and B | 010, 016 |
| Inter-processor discretes (alive, Monitor alive, Monitor command pair) | ● | ● | ● (for both units) | 010 |
| SBUS input (fallback remote control) | ● | ● | ● | 009 |
| GNSS UART (fallback, high-end receivers) | ● | ● | **(open)** | 004 |
| GNSS PPS input | ● | ● | ● | 005 |
| Telemetry radio UART (DS-009 6-pin JST-GH) | On the unit that hosts the radio **(open)** | | – | 006 |
| Ethernet 10/100 (payload LAN) | ● | Not connected to the LAN (PHY fitted or not: **(open)**) | – | 008 |
| External integration: 1 UART + 2 discretes | ● | ● | – | 010 |
| USB device (through the on-board hub to one external USB-C port) | ● | ● | ● | 011, 017 |
| SWD debug connector (internal) | ● | ● | ● | 011 |
| Role strap pins (identify Primary, Secondary, Monitor) | ● | ● | ● | 017 |
| Debug console UART | ● | ● | ● | 010 |

---

## 6. Interfaces and connections

### 6.1 Power
- Two separate input power lines: **A** to the Primary, **B** to the Secondary. The Monitor is supplied from the **OR of A and B**, so losing one line does not remove power from the Monitor (ADR 002).
- OR element type (diode or ideal-diode controller), source of the two lines and power-line failure detection: **(open)**.
- +5 V outputs on external connectors (radio, receivers, CAN devices, external ports) are **current-limited and switchable**, so a fault in an external device cannot pull down the unit's supply (ADR 010). The telemetry radio port is rated for the 1 W radio class (1 A peak) (ADR 006).

### 6.2 CAN#1: motor control (ADR 013, ADR 014)
- **One dedicated ESC bus.** Only ESCs, the commanding unit and the listening Monitor are on it. No sensors, Remote ID or external devices.
- **8 connectors per unit, all on one bus inside the unit**: 6 **node ports** for ESCs and 2 **listen ports**. The unit's own transceiver is on the same bus.
- **Listen ports**: a device on a listen port has its CAN TX line **not wired**. On the Monitor, the transceiver's TX input from the processor is not connected (held recessive), so the Monitor cannot transmit on CAN#1 whatever its software does.
- The Monitor connects by an **external harness** from its CAN#1 connector to a listen port of the Primary.
- Classic CAN 2.0B, 29-bit identifiers, **1 Mbit/s**, on FDCAN1. Protocol: **DroneCAN** (`esc.RawCommand`, `esc.Status`), with MAVLink 2 tunneled over DroneCAN for ESC configuration.
- Reference ESC: T-MOTOR V-series (TM-UAVCAN). The T-MOTOR limit is 8 nodes per bus.
- Use per configuration:

| Configuration | Primary CAN#1 | Secondary CAN#1 | Monitor CAN#1 |
|---|---|---|---|
| Quadrotor (certification) | 4 ESCs; Monitor on listen port 1 | Not used | Harness to the Primary's listen port 1 |
| Hexarotor | 6 ESCs; Monitor on listen port 1 | Not used | Harness to the Primary's listen port 1 |
| Octocopter (future) | 4 ESCs | 4 ESCs | **(open)**: second listen input |

- Termination, stub lengths and the electrical definition of the listen port: **(open)**.

### 6.3 CAN#2: low-speed bus (ADR 015)
- One CAN#2 per unit, on FDCAN2. The CAN#2 buses of the three units are **never joined**, directly or through a device.
- Carries: **GNSS receivers** (DroneCAN), the **Remote ID module** (DroneCAN), **CAN telemetry and command-input devices** (in addition to the UART and SBUS), and **external CAN devices** (detect and avoid and others). It replaces the external CAN port of earlier ADRs.
- Protocol: DroneCAN. Bit rate (1 Mbit/s or lower), number of connectors, +5 V supply per port and termination: **(open)**.
- The third FDCAN controller (FDCAN3) is not assigned. It may become the Monitor's second listen input in the octocopter.

### 6.4 PWM outputs and RPM inputs (ADR 013)
- **4 PWM outputs on the Primary and 4 on the Secondary**, generated by each unit's own timers, from its own power domain, on its own connector. The Monitor has none and does not read the PWM outputs.
- **Alternative interface only**, for analog-input ESCs without CAN. A motor is driven either by CAN or by PWM, never both.
- **4 RPM feedback inputs on the Primary and 4 on the Secondary**, one per motor that unit drives, read by timer input capture.
- PWM signal parameters, output levels and the RPM sensor and signal type: **(open)**.

### 6.5 Inter-processor links and discretes (ADR 010, ADR 016)
- **Link A** (Monitor–Primary) and **Link B** (Monitor–Secondary): point-to-point, full duplex, with DMA. Each crosses a **digital isolator** at the power-domain boundary. On one card, no RS-422 transceivers are needed.
- Interface type: **UART or SPI (open, ADR 016 D1)**. UART needs 2 isolator channels per link (4 with RTS/CTS); SPI needs 5 (SCK, MOSI, MISO, NSS, data-ready). Keep both options open in the pin plan until D1 is closed.
- Discretes, separate for each unit, isolated like the links:

| Signal | Direction | Purpose |
|---|---|---|
| Alive | Primary → Monitor; Secondary → Monitor | Toggling signal from the main loop; read by timer input capture |
| Monitor alive | Monitor → Primary; Monitor → Secondary | Lets each unit detect a Monitor failure |
| Monitor command (pair) | Monitor → Primary; Monitor → Secondary | Two lines of opposite sense, so a single open or short cannot create a false command |

### 6.6 Navigation sensors outside the units (ADR 004, ADR 005)
- **GNSS on CAN#2 (primary interface)**: Holybro DroneCAN modules (H-RTK F9P Rover, M8N), including their compass.
- **GNSS on UART (fallback and high-end receivers)**: 3.3 V LVCMOS, 115200 to 460800 bit/s; NovAtel OEM7 is the reference. An external RS-232/RS-422 transceiver is fitted where the receiver needs one.
- **PPS input**: 3.3 V CMOS, buffered and ESD-protected, to a timer input-capture pin. The active edge is configurable (NovAtel PPS is active-low by default).

### 6.7 Telemetry radio (ADR 006)
- 3.3 V UART with **Pixhawk DS-009 telemetry pinout, 6-pin JST-GH**: 1 +5 V, 2 TX, 3 RX, 4 CTS, 5 RTS, 6 GND. RTS and CTS are wired to hardware flow-control pins.
- 57600 to 230400 bit/s (460800 where possible). Reference radios: Holybro SiK V3, RFD900x.

### 6.8 Remote control inputs (ADR 009)
- **One RC-IN connector** on the Primary's connector set for the SBUS receiver: 100000 bit/s 8E2, inverted logic.
- **The signal is split in hardware** on the board and shared with the Secondary and the Monitor through the internal connections. No processor forwards SBUS to another unit.

```
                         ┌─ buffer ────────────► Primary   UART RX
RC receiver ─► RC-IN ──► ├─ buffer ─► isolator ─► Secondary UART RX
(SBUS)                   └─ buffer ─► isolator ─► Monitor   UART RX
```

- **One buffer per branch**, rated for partial power-down (I_off), so a fault or an unpowered unit on one branch does not affect the others. The Secondary and Monitor branches cross a **digital isolator** at the power-domain boundary.
- **Receiver power**: current-limited +5 V **from the OR supply**, so the loss of one power line does not remove SBUS from the other units.
- **Inversion** by the processor's UART RX inversion if available, otherwise one inverter before the split. ESD and over-voltage protection at the connector.
- **LAN control (primary)**: MAVLink `MANUAL_CONTROL` over the Ethernet port.

### 6.9 Remote ID (ADR 007)
- External Remote ID module on **CAN#2** (DroneCAN, Holybro Remote ID module, JST-GH 4-pin, 5 V). MAVLink over a DS-009 UART is the alternative for modules without CAN.

### 6.10 Payload LAN and EO unit (ADR 008)
- One **10/100 Mbit/s Ethernet port** (MCU MAC with external PHY, 100BASE-TX) on a locking JST-GH connector, **on the Primary only**. The Secondary and the Monitor are not on the LAN, so the network gives no Primary–Secondary path.
- The Primary, the **video/IP radio** and the **EO unit** are nodes on a **managed Ethernet switch in a separate box**, outside the FCH. The switch has fixed VLANs (control and video), gives control traffic priority, and rate-limits the payload port.
- Video goes from the EO unit straight to the radio and never reaches the FCH port. **Ground commands** (LAN control input, ADR 009) and **payload control and data** (MAVLink camera and gimbal protocols, or UDP) go over the same network.
- A switch or radio failure is a loss of the LAN control input: SBUS takes over, or the lost-link behavior starts.
- The FCH switches the payload supply with a discrete output, so a hung payload can be power-cycled.
- IEEE 1588 (PTP) support in the MAC is kept available.

### 6.11 External integration ports (ADR 010)
- On the **Primary and the Secondary only**: 1 UART (3.3 V with RTS/CTS, up to 921600 bit/s, DS-009 6-pin JST-GH) and 2 discretes (input or output, buffered, ESD and over-voltage protected, input with a defined pull at power-up).
- The two units' ports are separate. An external system that needs both units connects to both.

### 6.12 Maintenance and programming (ADR 011, ADR 017)
- **One external USB-C port** (USB 2.0 full speed, device), sealed or capped. It has **5.1 kΩ pull-downs on CC1 and CC2**, so a USB-C host supplies VBUS.
- An **on-board USB hub, powered only from the cable's VBUS**, connects the port to the USB device controller of each processor (PA11/PA12). The hub is unpowered in flight. Each processor's USB pins are protected against ESD and back-powering.
- Each processor detects **VBUS on a GPIO**. Arming is inhibited while a cable is connected.
- **Role strap pins** on each processor identify it as Primary, Secondary or Monitor.
- **One internal SWD connector per processor** (SWDIO, SWCLK, NRST, VREF, GND, optional SWO); no shared debug bus. BOOT pins held in normal boot by a resistor, not routed to a connector.
- Software loading through USB (an FCH bootloader per processor) is the proposed choice, **(open, ADR 017 D1 and D2)**. The hardware above supports it.

---

## 7. Processors and sensors

### 7.1 Processors (ADR 012)

All three units use the **same processor** (part number, package and temperature grade).

| Part | Status | Key data | Notes |
|---|---|---|---|
| **STM32H735ZG** | **Selected** | Cortex-M7 550 MHz, double-precision FPU, 1 MB flash, 564 KB RAM, 3 FDCAN, 11 USART/UART, 6 SPI, 5 I²C, Ethernet with IEEE 1588, USB OTG HS (used at full speed), hardware crypto, LQFP144, −40 to 125 °C | Conditional on the flight software fitting 1 MB of flash with 50 % spare. **Against the PX4 benchmark (≈ 2 MB) this is not met**; the choice between the H735ZG and the H5F5ZJ is **(open)** (ADR 012, Flash and RAM assessment). Exact 125 °C ordering code to be confirmed with ST |
| STM32H725ZG | Accepted substitute | As H735ZG without hardware crypto (TRNG only) | Same package and pinout family |
| STM32H5F5ZJ | Fallback | Cortex-M33 250 MHz, single-precision FPU, 4 MB flash, 1.5 MB RAM, 3 FDCAN, 125 °C | Used if the software does not fit the H735ZG; processing load to be checked |
| STM32H5F4ZJ | Passes, not selected | As H5F5ZJ, 105 °C maximum | Marginal on temperature |
| STM32H743ZI / H753ZI | Rejected | 2 FDCAN, 85 °C maximum | H753 is the Pixhawk 6X processor. 52-week lead time on 2026-11-26 |
| STM32H573ZI | Rejected | 2 FDCAN | Becomes a candidate again if only 2 FDCAN are needed |
| STM32H733ZG, H723ZG, H730ZB, H5E5ZJ | Rejected | 85 °C maximum (H730ZB also has 128 KB flash) | |
| NXP S32K344 (lockstep Cortex-M7), NXP i.MX RT1176 | Proposed in the sensor workbook, not in the baseline | – | The workbook proposes a dissimilar NXP Monitor; this conflicts with the one-part rule of ADR 010/012 |

Pin assignment of all peripherals in LQFP144 (Ethernet RMII, 3 FDCAN, USB FS, UARTs with RTS/CTS, SPI, timers, SWD) is still to be checked in STM32CubeMX (ADR 012 check C1).

#### Serial port budget per unit (STM32H735ZG)

A **USART** (universal synchronous/asynchronous receiver-transmitter) is a serial port that works as an ordinary asynchronous UART and can also run in synchronous mode with a clock output (including SPI master mode). Smart-card (ISO 7816), IrDA and LIN modes are also available. A **UART** is asynchronous only. For the interfaces in this document (SBUS, GNSS, telemetry, links, debug), both types work the same way. RTS/CTS hardware flow control is available on both types on the STM32H7; confirm it for each instance in the datasheet when the pins are assigned.

| | Primary / Secondary | Monitor |
|---|---|---|
| **USART + UART available** | 11 (5 USART + 6 UART) | 11 |
| **UARTs needed** | Monitor link (if UART, ADR 016), SBUS, GNSS fallback, telemetry radio, external UART, debug console: **6** | Links A and B (if UART), SBUS, debug console: **4** (GNSS UART on the Monitor **(open)**) |
| **SPI available** | 6 | 6 |
| **SPI needed** | IMU, barometer, parameter FRAM: **3**; plus the magnetometer if on SPI and the Monitor link if SPI: **up to 5** | IMU, barometer, parameter FRAM: **3**; plus the magnetometer if on SPI and Links A and B if SPI: **up to 6** |

- The UART count has a comfortable margin on all units.
- **SPI is the tight resource on the Monitor**: with SPI links and an SPI magnetometer, all 6 SPI are used. Choosing an I²C-only magnetometer (for example the BMM350) frees one.
- The counts are from the ST product-selector export (ADR 012). Whether the 11 includes the low-power UART (LPUART1), and how many of them can be routed together on LQFP144 pins, must be confirmed in the datasheet and STM32CubeMX (ADR 012 check C1).

For comparison: STM32H725ZG 11 USART/UART and 6 SPI; STM32H5F5ZJ 13 and 6; STM32H5F4ZJ 13 and 6.

### 7.2 On-board sensors per unit

ADR 002 gives each unit **one IMU, one barometer and one magnetometer**. Each IMU is on its own SPI bus; a non-volatile parameter memory is also on SPI. Candidate parts, from the sensor options workbook (v0.1, availability snapshot 2026-11-26):

| Sensor | Recommended | Alternates and options | Interfaces | Notes |
|---|---|---|---|---|
| IMU | TDK ICM-45686 (±4000 °/s, ±32 g); TDK IIM-42653 (±4000 °/s, ±32 g, to 105 °C); ST LSM6DSV32X (±4000 °/s, ±32 g); ST LSM6DSV16X (±4000 °/s, ±16 g); Bosch BMI088 (±2000 °/s, ±24 g) | TDK IIM-42652, ICM-42688-P, ICM-40609-D; ST LSM6DSK320X; Bosch BMI270. Premium: ADI ADIS16470, ADIS16607, Murata SCH16T-K10 | SPI, I²C (I³C on some) | In stock on the snapshot date: ST LSM6DSV32X and LSM6DSV16X. TDK parts quoted at 45 weeks, BMI088 at 16 weeks |
| IMU (Monitor) | ST ASM330LHHX (automotive, ±4000 °/s, ±16 g, to 105 °C) | ST ASM330LHB, ASM330LHH, ISM330DHCX | SPI, I²C | No PX4/ArduPilot driver; suits the Monitor, which runs its own software |
| Barometer | Bosch BMP581 (±30 Pa); TE MS5611 (different maker and sensing element) | Bosch BMP390, BMP585; TE MS5607; ST LPS22HB. Monitor option: ST ILPS22QS (to 105 °C) | SPI, I²C (I³C on BMP581) | MS5611 needs a light and airflow shield |
| Magnetometer | Bosch BMM350; ST IIS2MDC; PNI RM3100 | iSentek IST8308; MEMSIC MMC5983MA; ST LIS2MDL | BMM350: **I²C/I³C only**; IIS2MDC, RM3100: SPI and I²C | The on-board magnetometer backs up the compass in the external GNSS module |
| Parameter memory | Infineon FM25V02A (256 kbit SPI FRAM) | – | SPI | |

Rules the workbook applies: active lifecycle, franchised-distributor supply, gyro range at least ±2000 °/s, accelerometer at least ±16 g (±32 g preferred), and **different manufacturers for sensors of the same type** where possible.

Most recommended sensors are rated −40 to +85 °C, so the board's ambient limit is set by the sensors, not by the processor.

The workbook proposes **three IMUs and two barometers on the flight processor** (a Pixhawk 6X-style layout). This differs from ADR 002 (one of each per unit) and is **(open)**.

### 7.3 External sensors and devices

| Device | Reference parts | Interface |
|---|---|---|
| GNSS (with compass) | Holybro H-RTK F9P Rover, Holybro M8N | CAN#2, DroneCAN |
| GNSS (high-end) | NovAtel OEM7 family | UART + PPS |
| Remote ID | Holybro Remote ID module | CAN#2, DroneCAN |
| Telemetry radio | Holybro SiK V3, RFD900x | Telemetry UART |
| RC receiver | RadioMaster ER8 (SBUS) | SBUS input |
| ESCs | T-MOTOR V-series (TM-UAVCAN); analog ESCs | CAN#1; PWM + RPM |
| Airspeed (fixed wing only, if required) | Sensirion SDP33; TE MS4525DO, MS5525DSO | External I²C |

---

## 8. Open points that affect the hardware

| # | Open point | Where |
|---|---|---|
| 1 | Link A/B interface: UART or SPI (isolator channels, pins) | ADR 016 D1 |
| 2 | Which unit hosts the telemetry radio; whether the Secondary's Ethernet PHY is fitted | ADR 006, ADR 008 |
| 3 | Quadrotor: how motors are commanded after a Primary failure (Secondary on the ESC bus with gated TX, or flight termination) | ADR 013 open item 1 |
| 4 | Octocopter: Monitor's second listen input (FDCAN3) | ADR 014 open item 1 |
| 5 | CAN#1 and CAN#2 termination, stubs, connectors; listen-port electrical definition; fault containment of the listen path | ADR 014, ADR 015 |
| 6 | CAN#2 bit rate and device allocation per unit | ADR 015 |
| 7 | PWM signal parameters and RPM sensor type | ADR 013 |
| 8 | Power: OR element, source of lines A and B, power-line failure detection | ADR 002 |
| 9 | Board partitioning: one card or separate cards (affects RS-422 on the links) | ADR 010, ADR 014 |
| 10 | Number of on-board IMUs and barometers per unit (ADR 002 vs sensor workbook) | ADR 002, ADR 012 |
| 11 | Software loading method; flash budget for bootloader and image slots | ADR 017 |
| 13 | Processor: STM32H735ZG or STM32H5F5ZJ, decided by the measured software size (PX4 benchmark); external storage (Octo-SPI flash on the Primary and the Secondary, log SD card on the Monitor's SDMMC) | ADR 012 |
| 12 | Operating temperature range and environmental envelope (no L0 value yet) | ADR 012 M8 |

---

## 9. References

- ADR 001 to ADR 017, `docs/architecture/adr/`
- L0 requirements and applicability matrix, `docs/requirements/L0/`
- CAR Part IX and Standard 922 summary, `docs/reference_information/car_901_and_standard_922.md`
- SAE ARP94910 (2012-12), Vehicle Management Systems – Flight Control Design, Installation and Test of, Military Unmanned Aircraft, Specification Guide For
- UAV Flight Controller – Sensor Options, v0.1 (draft), 2026-11-26, `docs/reference_information/Tarhund_Proposed_FC_Sensor_Options_v0.1.xlsx`
