# ADR 011: External USB Maintenance Interface and Per-Processor Debug Programming

Date: 2026-12-06

## Status
Proposed. **Extended by ADR 017** (2026-12-07): software loading in production and through the external USB-C port is an open decision in ADR 017, with P2 (SWD for bootloader and option bytes, USB for the application) and O2 (FCH bootloader in each processor, through the hub) proposed. Until ADR 017 is decided, this ADR remains the baseline.

## Context

The FCH needs an external interface for **maintenance mode** on the ground: configuration, parameter loading, log and diagnostic download, and checks of the installed software. Decisions given by the decision maker:
- maintenance is done through an **external USB interface**;
- **each processor (Primary, Secondary, Monitor) must be programmable separately**; this can be done through the **debug pins**.

The FCH has three compute units using the same STM32 processor (ADR 002, ADR 010). The Primary and the Secondary must not communicate with each other (ADR 010).

### Key Requirements
- **L0-FCH-CRT-0015**: Software and airborne electronic hardware affecting containment are developed to a TCCA-recognised standard (configuration control of the loaded software)
- **L0-FCH-CRT-0026**: Operationally relevant equipment behavior is predictable and unambiguous
- **L0-FCH-CRT-0028**: Equipment incorporates means to manage reasonably expected crew errors, to the extent practicable
- **L0-FCH-CRT-0010**: Non-safety-critical systems, equipment and payload do not adversely affect safety-critical systems (the maintenance interface is not used in flight)

### Information

**Sources** (retrieved 2026-12-06):

| Short name | Source |
|---|---|
| AN2606 | ST AN2606 Rev 71, "Introduction to system memory boot mode on STM32 MCUs", https://www.st.com/resource/en/application_note/an2606-stm32-microcontroller-system-memory-boot-mode-stmicroelectronics.pdf |
| STM32 lists | `docs/reference_information/STM32H5_ProductsList.xlsx` and `STM32H7_ProductsList.xlsx` |

**USB on the candidate processors (STM32 lists).** STM32H72x/H73x: "USB OTG HS" listed for 23 of 25 part numbers (one "USB OTG FS", one "USB OTG FS + USB OTG FS/HS"). STM32H5E4/H5E5/H5F4/H5F5: "USB FS" or "USB OTG FS + USB OTG FS/HS". Every candidate has a USB device controller.

**System bootloader (AN2606).**
- STM32H72xxx/73xxx: the bootloader "is activated by applying Pattern 10": Boot pin = 0 with option byte BOOT_ADD0 = 0x1FF0, or Boot pin = 1 with BOOT_ADD1 = 0x1FF0. It supports USART1, USART2, USART3, I2C1 to I2C3, SPI, FDCAN and **USB DFU** ("USB FS configured in forced device mode", PA11 USB DM, PA12 USB DP).
- STM32H5Ex/5Fx: the bootloader "is activated by applying Pattern17": **PRODUCT_STATE = Open and Boot0 pin = 1**, or PRODUCT_STATE = Provisioning. USB DFU uses USB FS on PA11/PA12 (or USB HS where enabled).
- So with the H5, the ROM bootloader is not available once the product state is advanced beyond Open/Provisioning; with the H7, entry depends on the BOOT pin and the boot-address option bytes.

**Debug port.** The candidate processors are Arm Cortex-M7/M33 devices with a Serial Wire Debug (SWD) port (SWDIO, SWCLK, with NRST and optional SWO). Pin assignments and the effect of readout protection (H7) or product state (H5) on debug access were not confirmed from a source in this ADR and are to be taken from the reference manuals.

## Decision

### 1. Programming through per-processor debug ports

> **ADR 017 (open decision).** If P2 is selected, the debug ports load only the FCH bootloader and the option bytes in production, and the application is loaded over USB. The debug ports remain for recovery and development in all options.
1. Each of the Primary, Secondary and Monitor has **its own SWD debug connector** (SWDIO, SWCLK, NRST, target voltage reference, GND, optional SWO). The three are independent: no shared debug bus, no daisy chain, so each processor is programmed, verified and debugged separately.
2. The debug connectors are **internal** (accessible with the enclosure open or through a covered maintenance access), not on the external flight connectors.
3. **Each processor's BOOT pin is held in the normal-boot state by a resistor** and is not routed to an external connector. The boot-address option bytes are set so that the processor runs the application. The ROM bootloader (USB DFU, UART, CAN) is therefore not entered in normal use.
4. After production programming, debug and readout protection are set according to the configuration-control process (H7 readout protection level, H5 product state); the level is decided in Open item 3.

### 2. External USB maintenance port
5. The FCH has **one external USB 2.0 full-speed device port** for maintenance, on a connector with a cover or cap (connector type in Open items).
6. **An on-board USB hub connects the port to the USB device controller of each processor** (USB FS on PA11/PA12). Each processor appears to the maintenance computer as **its own USB device**, so each is accessed separately, and no processor relays another processor's maintenance data. USB is host-centric, so the hub gives no data path between the Primary and the Secondary (ADR 010).
7. **The hub and USB transceivers are powered only from the maintenance computer's VBUS.** With no cable connected (in flight), the hub is unpowered. Each processor's USB pins are protected against ESD and against back-powering from or into an unpowered hub.
8. Each processor enumerates as a **USB CDC (virtual serial port) device carrying MAVLink 2**, so standard ground tools can be used for parameters, logs and status. *ADR 017: each processor reads its role from hardware strap pins and reports it in its USB descriptor, so the host can tell the three devices apart.*

### 3. Maintenance mode
9. Each processor detects **VBUS presence** on a GPIO (through a divider and protection). Maintenance mode is entered only when **all** of these are true: VBUS present, the vehicle disarmed, on the ground (not in flight by the FCH's own state), and an explicit command from the maintenance tool.
10. In maintenance mode: arming is inhibited, motor and actuator outputs are disabled (ADR 003), and the following are available: parameter and configuration read/write, log and diagnostic download (LLF-HLF-007-03, LLF-HLF-008-05/06), sensor calibration, and **read-out of each processor's software part number, version and checksum**.
11. **While armed or in flight, USB is ignored**: connecting a cable does not change the mode, and the USB controller stays disabled.
12. **Arming is inhibited while a USB cable is connected** (VBUS present), and the condition is reported to the operator.
13. Leaving maintenance mode (command or cable removal) restarts the processor in normal mode.

The following are **not part of the baseline**:
- software loading through USB (ROM bootloader DFU or an application-level loader); programming is through the debug ports; *ADR 017: reopened as open decision D2; an FCH bootloader loading signed images through the hub (O2) is proposed.*
- USB host mode (FCH reading from USB storage);
- maintenance access through the payload LAN (ADR 008) or the telemetry link (ADR 006).

## Consequences

### Positive
✅ Each processor is programmed through its own debug port and seen as its own USB device, so the three units can be loaded, verified and maintained independently, consistent with their independence in ADR 002 and ADR 010.
✅ The hub is unpowered without a maintenance cable, so the USB path is inactive in flight and cannot load or disturb the processors.
✅ Gating maintenance mode on VBUS, disarmed, on-ground and an explicit command, and inhibiting arming with a cable connected, protects against foreseeable crew errors (L0-FCH-CRT-0028) and makes the mode change predictable (L0-FCH-CRT-0026).
✅ Reading back the software part number, version and checksum of each processor supports configuration control of the loaded software (L0-FCH-CRT-0015).
✅ Keeping the BOOT pins and debug ports off the external connectors removes an easy way to start the ROM bootloader or change software in the field.
✅ USB CDC with MAVLink works with common ground tools without a custom driver.

### Negative
⚠️ **Programming needs the enclosure or a covered access opened** and an SWD probe for each processor; field software updates are slower than over USB.
⚠️ **The hub adds parts and is a common element** to all three USB paths; its failure stops maintenance access to all processors (not flight). Back-powering and ESD on the MCU USB pins must be designed carefully.
⚠️ **The USB port is an access point for configuration changes**, including Remote ID settings (ADR 007 tamper resistance) and safety parameters. Authentication of the maintenance tool or a configuration-change procedure is needed.
⚠️ **The ROM bootloader remains in the processors.** On the H7 it is entered by BOOT pin and option bytes; a fault in these or in their setting could start it. On the H5 it is available only in the Open or Provisioning product state, which links bootloader access to the product-state decision.
⚠️ Ground-state detection ("on the ground") must be reliable enough that maintenance mode cannot be entered in flight by a false indication.
⚠️ The external USB connector needs environmental sealing and ESD protection; standard USB connectors are not designed for vibration.

### Neutral
- USB DFU through the ROM bootloader (AN2606) remains available as a possible future loading method, if a loading process through USB is wanted.
- The debug ports can also be used for production test and for software-level debugging during development.

### Open items
1. **Connector**: type of the external USB connector (sealed USB-C, circular connector with USB, or maintenance harness), cover, and position on the enclosure. *ADR 017: if USB-C is used, it needs 5.1 kΩ Rd pull-downs on CC1 and CC2 so that a USB-C host supplies VBUS to the hub, and D+/D− of both orientations connected together.*
2. **Debug connector**: pinout and type for the SWD connectors, and the access arrangement (internal header or covered access port).
3. **Readout and debug protection**: H7 readout protection level or H5 product state after production, and how a unit is re-programmed after protection is set. *Also decides whether the ROM bootloader (ADR 017 option O1) can write with protection set.*
4. **Maintenance tool authentication**: whether configuration changes need authentication, and which parameters are locked (for example, Remote ID).
5. **Ground-state determination**: the criteria used to allow maintenance mode (disarmed, no motion, altitude, ground contact).
6. **Software loading process**: field loading procedure, tools, and how the loaded configuration is recorded and verified per processor. *Moved to ADR 017 (open decisions D1 and D2).*
7. **USB electrical design**: hub part, VBUS-only power of the hub, protection of each MCU's USB pins when the hub is unpowered, and VBUS sensing pins.

## Alternatives

These were assessed by the author of this ADR for review and were not stated by the decision maker.

### Alternative 1: Three external USB connectors, one per processor
- **Pros**: no hub; each processor fully separate.
- **Cons**: three external connectors to seal and protect; more cabling for the maintainer.

### Alternative 2: USB to the Monitor only, relayed to the Primary and Secondary
- **Pros**: one USB device; no hub.
- **Cons**: maintenance data for the Primary and Secondary passes over the inter-processor links (ADR 010), which then carry non-flight traffic; the Monitor becomes a gateway whose failure blocks access to all units.

### Alternative 3: Software loading through USB (ROM bootloader DFU or application loader)
- **Pros**: field loading without opening the unit or using a debug probe; AN2606 confirms USB DFU on both candidate families.
- **Cons**: requires a controlled way to enter the bootloader (BOOT pin or option bytes, or an application-level loader); a larger attack and error surface; not needed given the decision to program through the debug pins. *(ADR 017 assesses this in detail as options O1 and O2 and proposes O2.)*

### Alternative 4: Maintenance over the payload LAN
- **Pros**: no extra connector; Ethernet speed.
- **Cons**: only one processor is on the LAN (ADR 008); the payload network would gain access to configuration of flight-critical units.

## Affected Functions

High-Level Functions:
  - HLF-007: Provide Health and Status Reporting
  - HLF-008: Provide Health Monitoring

Low-Level Functions:
  - LLF-HLF-007-03: Record Flight Log
  - LLF-HLF-008-05: Log Faults
  - LLF-HLF-008-06: Collect Diagnostic Data

## Related Requirements
- L0-FCH-CRT-0015: Software and airborne electronic hardware affecting containment are developed to a TCCA-recognised standard
- L0-FCH-CRT-0026: Operationally relevant equipment behavior is predictable and unambiguous
- L0-FCH-CRT-0028: Equipment incorporates means to manage reasonably expected crew errors, to the extent practicable
- L0-FCH-CRT-0010: Non-safety-critical systems, equipment and payload do not adversely affect safety-critical systems

## References
- ADR 017: Software Loading of the Three Processors in Production and in the Field (Open Decision)
- ADR 002: Three-Unit Primary / Secondary / Monitor Compute Architecture
- ADR 003: Use CAN Bus with Optional PWM Output for Motor (ESC) Control in Multirotor Configurations
- ADR 007: Remote ID Broadcast Module Interface
- ADR 010: Inter-Processor Links and External Integration Ports
- ST AN2606 Rev 71; STM32H5 and STM32H7 product lists (sources table)
