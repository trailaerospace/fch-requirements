# ADR 017: Software Loading of the Three Processors in Production and in the Field (Open Decision)

Date: 2026-12-07

## Status
Proposed. **Decision open**: P2 (production) and O2 (field) are the proposed choices, but they are **not yet decided**; see Open decisions D1 and D2.

## Context

The FCH has three processors, the Primary, the Secondary and the Monitor, all the same STM32H735ZG part (ADR 002, ADR 010, ADR 012). Each needs its software loaded in production and updated during operations.

ADR 011 decides:
- **Production programming through per-processor SWD debug connectors**, which are internal, with the BOOT pins held in normal boot.
- **One external USB maintenance port**. An on-board hub, powered only from the maintenance computer's VBUS, connects it to the USB device controller of each processor, so each processor appears as its own USB device.
- Maintenance mode only when VBUS is present, the vehicle is disarmed and on the ground, and an explicit command is given. Arming is inhibited while a cable is connected.
- **Software loading through USB is not part of its baseline.**

The decision maker has asked how the three processors are programmed in production, and how they can be programmed in operations **through a single external USB-C connection**. This ADR records the options, proposes a choice for each, and leaves the decision open.

### Key Requirements
- **L0-FCH-CRT-0015**: Software and airborne electronic hardware affecting containment are developed to a TCCA-recognised standard (configuration control of the loaded software)
- **L0-FCH-CRT-0026**: Operationally relevant equipment behavior is predictable and unambiguous
- **L0-FCH-CRT-0028**: Equipment incorporates means to manage reasonably expected crew errors, to the extent practicable
- **L0-FCH-CRT-0010**: Non-safety-critical systems, equipment and payload do not adversely affect safety-critical systems (the maintenance interface is not used in flight)

### Design Constraints
- Each processor is programmed and maintained separately; no processor relays another processor's maintenance data (ADR 011 decision 6).
- No Primary–Secondary data path, and no control path from one unit into another unit's boot or reset beyond what ADR 010 defines.
- The ST ROM bootloader on the STM32H72x/73x supports USB DFU on USB FS (PA11/PA12), entered by the BOOT pin and the BOOT_ADD option bytes (AN2606, as recorded in ADR 011).
- The STM32H735ZG has hardware cryptography (ADR 012; the STM32H725ZG is the substitute without it).
- Readout and debug protection after production is open (ADR 011 open item 3). The interaction of the H7 readout protection levels with the ROM bootloader and with SWD must be confirmed in the reference manual.

## Options

### Production programming
| Option | Description | Pros | Cons |
|---|---|---|---|
| **P1. Full SWD programming per processor** (ADR 011 baseline) | A production fixture with three SWD channels (or a gang programmer) loads the application, sets option bytes, runs the functional test, and sets readout protection last. | Direct control of everything, including option bytes and protection; no bootloader needed. | The field loading path is not used in production; the full image goes through SWD on every unit. |
| **P2. SWD for bootloader and option bytes, USB for the application** (**proposed**) | SWD loads the FCH bootloader (O2) and the option bytes of each processor. The application images are then loaded over the external USB-C port, using the same tool and path as in the field. Readout protection is set last. | The field loading path is exercised on every unit in production; short SWD time; one loading tool for production and field. | Depends on the O2 bootloader; the bootloader must be qualified before production starts. |
| **P3. Pre-programmed parts** | The distributor or a programming house loads the bootloader before assembly. | Less fixture time. | Programmed parts must be controlled in the supply chain; SWD is still needed for option bytes and recovery. |

### Field programming through one USB-C connection
| Option | Description | Pros | Cons |
|---|---|---|---|
| **O1. ST ROM bootloader (USB DFU) through the hub** | In maintenance mode, the application jumps to the ROM bootloader on command (the BOOT pin is not used). Each processor then enumerates as a DFU device behind the hub. | No bootloader to develop; standard ST tools. | No authentication or image signing; weak configuration control; its behavior with readout protection set must be confirmed. |
| **O2. FCH bootloader in each processor, through the hub** (**proposed**) | A small bootloader in the first flash sectors of each processor exposes USB (DFU or a MAVLink-based loader) behind the hub. It checks the image **signature, CRC and target role** before writing, can keep A/B image slots for rollback, and reports part number, version and checksum. | Works with readout protection set; signed images using the H735 hardware crypto; supports configuration control (L0-FCH-CRT-0015); each processor is still loaded separately (ADR 011). | The bootloader is FCH software, developed and verified to the applicable assurance level; it must always recover from an interrupted update. |
| **O3. On-board USB-to-SWD probe behind the hub** | A debug-probe chip on the card, powered from VBUS only, with three independent SWD channels. | Field loading works like production, including option bytes; recovery of a unit that does not boot. | Full debug access from an external connector, so security depends entirely on readout protection; the unpowered probe must not load the SWD lines in flight; extra parts. |
| **O4. Gateway through one processor** | USB goes to one processor (for example the Monitor), which reprograms the others over the inter-processor links or their ROM bootloaders, using BOOT and reset control lines. | One USB device. | Gives one unit control over the boot and software of the others (against the independence of ADR 002 and ADR 010); the gateway is a single point of failure for maintenance; already rejected for maintenance data in ADR 011 Alternative 2. Not recommended. |

## Decision

**Open.** The proposed choices, for review by the decision maker, are:

1. **Production: P2.** SWD loads the FCH bootloader and option bytes into each processor. The application images are loaded over USB-C with the field loading tool. Readout protection is set last.
2. **Field: O2.** Each processor has an FCH bootloader that loads signed images over the ADR 011 USB hub. The host tool updates the three processors one after another, checking the role, version and CRC before writing and reading them back after.

> **Note: this is an open decision.** P2 and O2 are proposed, not decided. They are recorded so that the hardware (USB-C, hub, role straps, SWD access) can be designed to support them. The decision is made under D1 and D2 below. Until then, ADR 011 remains the baseline (programming through SWD only).

### Requirements common to all options
These apply whichever options are chosen:
1. **Role identification.** Each processor reads its role (Primary, Secondary, Monitor) from **hardware strap pins**. The role is part of its USB serial number or descriptor, so the host tool can tell the three devices apart. The loader must refuse an image built for another role.
2. **USB-C as a USB 2.0 device.** The connector has **5.1 kΩ pull-down resistors (Rd) on CC1 and CC2**, so a USB-C host supplies VBUS (without them, the VBUS-powered hub of ADR 011 stays off with a C-to-C cable). D+ and D− of both orientations are connected together. The connector is sealed (ADR 011 open item 1).
3. **Maintenance-mode gating** (ADR 011 decisions 9 to 13): software loading is possible only in maintenance mode: VBUS present, disarmed, on the ground, explicit command. Arming is inhibited while a cable is connected.
4. **Configuration record.** After loading, the tool reads back and records the part number, version and checksum of the three processors as **one configuration** of the FCH (L0-FCH-CRT-0015). A mismatch between the three is reported and prevents arming.
5. **SWD stays available** (ADR 011 decision 1) for production, recovery and development.

## Consequences

### Positive (if P2 and O2 are selected)
✅ Software can be updated in the field through one USB-C connection, without opening the enclosure or using SWD probes.
✅ Production and field use the same loading tool and path, so the field path is tested on every unit.
✅ Signed images, role checks and read-back give configuration control of the three processors (L0-FCH-CRT-0015) and protect against loading the wrong image into a unit (L0-FCH-CRT-0028).
✅ Each processor is still loaded separately through the hub; no unit reprograms another (ADR 002, ADR 010, ADR 011).
✅ Works with readout protection set, which O1 may not.

### Negative
⚠️ **The bootloader is flight-relevant software.** It runs at every start-up and decides which image runs, so it is developed and verified to the assurance level of the flight software (L0-FCH-CRT-0015).
⚠️ **Field loading widens the access surface** of the USB port (ADR 011 already notes it for configuration changes). Image signing and key management are required (Open item 2).
⚠️ **Interrupted update.** Power loss or cable removal during loading must leave the processor in a recoverable state (A/B slots, or the bootloader never erased), and must never leave the three processors running mismatched software without detection.
⚠️ **Flash use.** A bootloader and A/B slots use flash. With 1 MB of internal flash (ADR 012, conditional on criterion M9), A/B slots halve the space available for the application; this may favor a single slot with a protected bootloader, or the STM32H5F5ZJ fallback.
⚠️ **Decision dependency.** Until D1 and D2 are decided, the hardware must keep the options open (USB-C with CC resistors, hub, role straps, SWD access), which may add parts that a different choice would not need.

### Neutral
- The ROM bootloader stays in the processors whatever is chosen (ADR 011). O1 remains a possible fallback.
- O3 can be added as an internal, covered recovery means, not on the external connector, independently of D2.

### Open decisions
**D1. Production programming method: P1, P2 (proposed) or P3.** Depends on D2 (P2 needs O2) and on the production test concept.

**D2. Field programming method through one USB-C connection: O1, O2 (proposed), O3 or O4.** Depends on:
1. Whether field software loading is required by the operations concept and by the maintenance programme.
2. Readout and debug protection level (ADR 011 open item 3), and whether the ROM bootloader can write with it set.
3. Flash budget for the bootloader and image slots (ADR 012 M9).
4. The effort to develop and verify a bootloader to the required assurance level.

### Open items
1. **Bootloader design** (if O2): USB class (DFU or MAVLink-based), image format and header (role, version, part number, CRC, signature), single or A/B slot, rollback rules, start-up checks.
2. **Image signing and key management**: algorithm, key storage on the processor (using the H735 crypto), key ownership and revocation.
3. **Host loading tool**: how it identifies the three processors, loads them in sequence, and records the configuration; operator instructions and error messages (L0-FCH-CRT-0028).
4. **Production fixture**: three SWD channels (Tag-Connect or connector), sequence of programming, option-byte settings, functional test and protection setting.
5. **Role strap design**: pins, values and checks (for example, a mismatch between the strap and the image role stops the processor in the bootloader).
6. **Mismatch handling**: behavior when the three processors run software versions that are not a released configuration (arming inhibited, annunciation).

## Affected Functions

High-Level Functions:
  - HLF-007: Provide Health and Status Reporting
  - HLF-008: Provide Health Monitoring

Low-Level Functions:
  - LLF-HLF-008-03: Detect Failures
  - LLF-HLF-008-06: Collect Diagnostic Data

## Related Requirements
- L0-FCH-CRT-0010: Non-safety-critical systems, equipment and payload do not adversely affect safety-critical systems
- L0-FCH-CRT-0015: Software and airborne electronic hardware affecting containment are developed to a TCCA-recognised standard
- L0-FCH-CRT-0026: Operationally relevant equipment behavior is predictable and unambiguous
- L0-FCH-CRT-0028: Equipment incorporates means to manage reasonably expected crew errors, to the extent practicable

## References
- ADR 002: Three-Unit Primary / Secondary / Monitor Compute Architecture
- ADR 010: Inter-Processor Links (Monitor-to-Primary and Monitor-to-Secondary only) and External Integration Ports
- ADR 011: External USB Maintenance Interface and Per-Processor Debug Programming
- ADR 012: Processor Selection Criteria and Selected Processor (STM32H735ZG)
- ST AN2606 Rev 71, "Introduction to system memory boot mode on STM32 MCUs" (as recorded in ADR 011)
