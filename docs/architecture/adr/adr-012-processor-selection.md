# ADR 012: Processor Selection Criteria and Selected Processor (STM32H735ZG)

Date: 2026-12-06

## Status
Proposed. Criterion M2 amended by ADR 014 (2026-12-07); the selection is unchanged. Criterion M9 assessed against a PX4 benchmark (2026-12-07): **M9 is not met by the STM32H735ZG if the flight software is PX4-sized**; see "Flash and RAM assessment". The decision below is unchanged until Open item 1 is closed.

## Context

All three compute units (Primary, Secondary, Monitor) use the **same STM32 processor** (decision maker, recorded in ADR 010). ADRs 002 to 011 define the interfaces each unit must provide. ADR 010 open item 6 leaves the processor choice open. This ADR records the **selection criteria**, evaluates the candidates against them, and selects a processor.

### Key Requirements
- **L0-FCH-CRT-0004**: Catastrophic failure conditions are extremely improbable
- **L0-FCH-CRT-0005**: No single failure results in a catastrophic failure condition
- **L0-FCH-CRT-0015**: Software and airborne electronic hardware affecting containment are developed to a TCCA-recognised standard

No L0 requirement yet states the operating temperature range or the processing load; the criteria below use values derived from the ADRs and should be confirmed when L1 requirements are written.

### Sources

| Short name | Source |
|---|---|
| STM32 lists | `docs/reference_information/STM32H5_ProductsList.xlsx` (85 part numbers) and `STM32H7_ProductsList.xlsx` (149 part numbers), ST product selector exports, 2026-12-06 |
| AN2606 | ST AN2606 Rev 71, "Introduction to system memory boot mode on STM32 MCUs" (URL in ADR 011) |
| PX4 6X | https://docs.px4.io/main/en/flight_controller/pixhawk6x.html (Pixhawk 6X uses an STM32H753; read as a summary) |
| Sensor workbook | `docs/reference_information/Tarhund_Proposed_FC_Sensor_Options_v0.1.xlsx` (draft sensor and processor options, 2026-11-26): sheets IMU, Barometer, Magnetometer (interface, temperature range, verdict) and Processors |

All part data below is from the STM32 lists unless stated otherwise. The UART counts are as given in the ST export (USART + UART); whether they include low-power UARTs is to be confirmed in the datasheet.

## Selection criteria

### Mandatory criteria (a candidate that fails one is rejected)

| ID | Criterion | Derived from | Threshold |
|---|---|---|---|
| M1 | One part for all three units | ADR 010 (decision maker) | Same part number, package and temperature grade for Primary, Secondary and Monitor |
| M2 | CAN FD controllers | ADR 014: CAN#1 motor control (ADR 013) and CAN#2 low speed (ADR 015) on every unit; a second listen input on the Monitor for the octocopter (ADR 014 open item 1). The external CAN port of ADR 010 is removed. | ≥ 3 (≥ 2 if the octocopter Monitor does not need a second listen input) |
| M3 | Ethernet MAC with IEEE 1588 | ADR 008 (payload LAN), ADR 005 / ADR 008 (PTP option) | ≥ 1, 10/100 Mbit/s, IEEE 1588 |
| M4 | Serial ports (USART/UART) | ADR 004 (GNSS fallback), ADR 006 (telemetry, RTS/CTS), ADR 009 (SBUS, 100000 bit/s 8E2), ADR 010 (Monitor links, external UART), debug | ≥ 6 on the Primary/Secondary (Monitor link, SBUS, GNSS fallback, telemetry, external UART, debug) plus 2 spare; ≥ 2 with RTS/CTS |
| M5 | USB device controller | ADR 011 (maintenance port) | ≥ 1, USB 2.0 full speed |
| M6 | Sensor and memory buses | ADR 002 (IMU, barometer, magnetometer per unit); sensor workbook (interfaces) | SPI: one bus per IMU (bus independence), barometer on SPI, plus 1 for non-volatile parameter/log memory (≥ 4 for ADR 002's one IMU per unit; ≥ 6 for the workbook's three IMUs and two barometers on one processor unless buses are shared). I²C or I³C: ≥ 1, for magnetometers without SPI |
| M7 | Timers | ADR 013 (4 PWM outputs and 4 RPM inputs on the Primary and the Secondary), ADR 005 (PPS input capture), ADR 010 (alive signals) | 4 PWM output channels and 4 RPM input-capture channels per Primary/Secondary, and input-capture channels for PPS and alive signals |
| M8 | Operating temperature | Airborne equipment inside an enclosure; L0 value to be set | −40 °C minimum; maximum ≥ 105 °C to leave margin above an expected 85 °C environment for self-heating |
| M9 | Memory for the flight software | Flight software size (not yet known) | Internal flash and RAM hold the flight software with ≥ 50 % spare at entry into service |
| M10 | Marketing status | Supply | "Active" in the ST list |

> **ADR 014 note on M2.** With two CAN lines per unit, 2 controllers are enough unless the octocopter Monitor uses the third controller as a second listen input (ADR 014 open item 1). If M2 is lowered to 2, the STM32H573ZI (rejected only on M2) becomes a candidate again and the ranking must be repeated. The STM32H743/H753 still fail M8. Until ADR 014 open item 1 is closed, M2 stays at 3 and the selection is unchanged.


### Weighted criteria (used to rank candidates that pass M1 to M10)

| ID | Criterion | Derived from | Weight |
|---|---|---|---|
| W1 | Processing capacity and double-precision FPU | Navigation filter and control law on the Primary (HLF-001, HLF-002); same part on all units | 3 |
| W2 | Hardware security: crypto engine, random number generator, secure boot / lifecycle | Authentication of maintenance (ADR 011), Remote ID tamper resistance (ADR 007), control-message authentication (ADR 009) | 2 |
| W3 | Leaded package (LQFP) | Solder-joint inspection and rework; avoids BGA inspection for airborne hardware | 2 |
| W4 | Margin in interface count (spare CAN, UART, SPI) | Future growth, ADR 010 external integration | 1 |
| W5 | Power (internal SMPS, run current per MHz) | Thermal margin, three units in one enclosure | 1 |
| W6 | Use in existing flight controllers and maturity of tools | Development risk, available reference designs | 1 |

### Criteria checked after selection (not available in the ST list)
- **C1** Pin assignment: all required peripherals (Ethernet RMII, 3 CAN FD, USB FS, the UARTs with RTS/CTS, SPI, timers, SWD) can be mapped to LQFP144 pins without conflict (STM32CubeMX).
- **C2** UART RX inversion for SBUS, or the need for an external inverter (ADR 009).
- **C3** Errata sheet review for the peripherals used (FDCAN, Ethernet, USB, USART, timers).
- **C4** Availability of ST certification support material (for example, a safety manual) and long-term supply (longevity programme).
- **C5** Processing load estimate with margin, once the flight software architecture is known (M9, W1).

## Candidates and evaluation

Candidates were taken from the parts in the STM32 lists that have Ethernet, plus the STM32H753 used on the Pixhawk 6X as a reference. LQFP144 versions are compared.

| Part (LQFP144) | Core / MHz | FPU | Flash / RAM (KB) | CAN FD | USART + UART | SPI | USB | Crypto | Max °C |
|---|---|---|---|---|---|---|---|---|---|
| **STM32H735ZG** | M7 / 550 | Double | 1024 / 564 | 3 | 5 + 6 | 6 | OTG HS | AES, DES/TDES, MD5, OTF DEC, SHA-1 | **125** |
| STM32H725ZG | M7 / 550 | Double | 1024 / 564 | 3 | 5 + 6 | 6 | OTG FS + OTG FS/HS | TRNG | **125** |
| STM32H733ZG | M7 / 550 | Double | 1024 / 564 | 3 | 5 + 6 | 6 | OTG FS | AES, DES/TDES, MD5, OTF DEC, SHA-1 | 85 |
| STM32H723ZG | M7 / 550 | Double | 1024 / 564 | 3 | 5 + 6 | 6 | OTG HS | TRNG | 85 |
| STM32H730ZB | M7 / 550 | Double | 128 / 564 | 3 | 5 + 6 | 6 | OTG HS | AES, ... | 85 |
| STM32H743ZI | M7 / 480 | Double | 2048 / 1024 | **2** | 4 + 4 | 6 | OTG FS + OTG FS/HS | TRNG | 85 |
| STM32H753ZI (Pixhawk 6X) | M7 / 480 | Double | 2048 / 1024 | **2** | 4 + 4 | 6 | OTG FS + OTG FS/HS | - (as listed) | 85 |
| STM32H573ZI | M33 / 250 | Single | 2048 / 640 | **2** | 6 + 7 | 6 | FS, Type-C | AES, ECDSA, PKA, ... | 125 |
| **STM32H5F5ZJ** | M33 / 250 | Single | 4096 / 1536 | 3 | 7 + 6 | 6 | OTG FS + OTG FS/HS | AES, ECDSA, OTF DEC, PKA, S-AES, ... | **125** |
| STM32H5E5ZJ | M33 / 250 | Single | 4096 / 1536 | 3 | 7 + 6 | 6 | OTG FS + OTG FS/HS | ECDSA, SHA-1/2/3, TRNG | 85 |
| STM32H5F4ZJ | M33 / 250 | Single | 4096 / 1536 | 3 | 6 + 7 | 6 | FS | AES, ECDSA, ... | 105 |

### Sensor interfaces (sensor workbook)

| Sensor type | Recommended parts (workbook verdict) | Interfaces | Operating temperature |
|---|---|---|---|
| IMU | TDK ICM-45686, TDK IIM-42653, ST LSM6DSV32X/16X, Bosch BMI088; Monitor: ST ASM330LHHX | SPI and I²C on all (I³C on some) | −40 to +85 °C where stated |
| Barometer | Bosch BMP581, TE MS5611; Monitor: ST ILPS22QS | SPI and I²C on all (I³C on BMP581, ILPS22QS) | −40 to +85 °C (ILPS22QS −40 to +105 °C) |
| Magnetometer | Bosch BMM350, ST IIS2MDC, PNI RM3100 | **BMM350: I²C/I³C only**; IIS2MDC and RM3100: SPI and I²C | −40 to +85 °C where stated |
| Parameter memory | Infineon FM25V02A FRAM (Processors sheet) | SPI | - |

Bus counts from the STM32 lists: STM32H735ZG and STM32H725ZG have 6 SPI and 5 I²C (no I³C); the STM32H5F5ZJ has 6 SPI and is listed with 2 I³C and no I²C (to be confirmed in the datasheet; the BMM350 can use I³C). All three pass M6 for both sensor arrangements.

The recommended sensors are rated to +85 °C, so the board's ambient limit is set by the sensors, not the processor; the 125 °C processor grade in M8 is margin for the processor's own heating.

### Mandatory criteria

| Part | Result | Reason |
|---|---|---|
| STM32H735ZG | Pass (M9 conditional) | Meets M1 to M8 and M10; M9 depends on software size (1 MB flash) |
| STM32H725ZG | Pass (M9 conditional) | As H735ZG |
| STM32H733ZG, STM32H723ZG | Reject | M8: 85 °C maximum |
| STM32H730ZB | Reject | M8 (85 °C); M9: 128 KB flash requires external memory |
| STM32H743ZI, STM32H753ZI | Reject | M2: 2 CAN FD; M8: 85 °C |
| STM32H573ZI | Reject | M2: 2 CAN FD |
| STM32H5F5ZJ | Pass | Meets M1 to M10 |
| STM32H5E5ZJ | Reject | M8: 85 °C maximum |
| STM32H5F4ZJ | Pass (marginal) | Meets M8 at 105 °C, the minimum |

### Weighted ranking of the passing candidates

Scores 1 (weak) to 3 (strong), multiplied by the weight.

| Criterion (weight) | H735ZG | H725ZG | H5F5ZJ | H5F4ZJ |
|---|---|---|---|---|
| W1 Processing / FPU (3) | 3: 550 MHz M7, double-precision FPU, TCM | 3 | 1: 250 MHz M33, single-precision | 1 |
| W2 Security (2) | 2: AES/SHA engine, TRNG | 1: TRNG only | 3: AES, PKA, ECDSA, TrustZone, product-state lifecycle | 3 |
| W3 LQFP package (2) | 3 | 3 | 3 | 3 |
| W4 Interface margin (1) | 2 | 2 | 2 | 2 |
| W5 Power (1) | 2: internal SMPS, 150 µA/MHz | 2 | 2: 134 µA/MHz (LQFP144) | 2 |
| W6 Flight-controller use (1) | 2: STM32H7 family used in flight controllers (H753 on Pixhawk 6X) | 2 | 1: newer family | 1 |
| **Total** | **9 + 4 + 6 + 2 + 2 + 2 = 25** | 9 + 2 + 6 + 2 + 2 + 2 = 23 | 3 + 6 + 6 + 2 + 2 + 1 = 20 | 20 (and only 105 °C) |

## Flash and RAM assessment (2026-12-07)

This section records the discussion of the flash and RAM criterion (M9) after the selection, using the PX4 flight stack as a size benchmark (decision maker's choice of benchmark).

### Benchmark: PX4 build size
| PX4 build | Flash used | Source |
|---|---|---|
| `px4_fmu-v6x_default` (Pixhawk 6X, STM32H753, 2 MB flash), recent main, simulator module disabled | 1 964 168 B of a 1920 KB linker region (99.9 %) | PX4 forum build log |
| Same target, another build | 1 990 348 B; overflows the 1920 KB region by 24 KB | PX4 forum build log |
| `px4_fmu-v2_default` (Pixhawk 1, 1 MB usable) | At the 1 MB limit; modules must be removed to build | PX4 binary-size documentation; MathWorks |

- The 1920 KB application region is 2 MB less 128 KB, probably the first flash sector reserved for the PX4 bootloader (not confirmed in a source).
- MathWorks reports that the PX4 code size grew again in v1.16.1. PX4 and MathWorks recommend airframe-specific build targets (for example multicopter-only) to reduce size; **no published size was found for those targets**.
- **No RAM figure was found** for PX4 builds.
- The benchmark is pessimistic for the FCH: the default build contains drivers and modules for many boards and airframes that the FCH would not carry. The Monitor software (comparison and health logic) is expected to be much smaller; with one part on all units (M1), the Primary's software sets the size.

### Result against M9
M9 asks for 50 % spare. Read as "used ≤ 2/3 of the flash", the budget is about 683 KB on a 1 MB part; read as "at least half of the flash free", it is 512 KB. The reading is to be fixed in Open item 1.

| Processor | Internal flash / RAM | PX4-sized software (≈ 2 MB) |
|---|---|---|
| STM32H735ZG (selected) | 1 MB / 564 KB | **Does not fit**, even without spare |
| STM32H5F5ZJ (fallback) | 4 MB / 1.5 MB | Fits with about 50 % spare, leaving room for a bootloader |
| STM32H735ZG + external Octo-SPI NOR flash | 1 MB + external / 564 KB | Fits only if most of the code executes from external flash (slower, cache-dependent, more verification evidence); the H735 can decrypt external code on the fly (OTFDEC) |

The software-loading choices of ADR 017 add to the flash need: a bootloader and A/B image slots halve the space for the application if both slots are internal.

**Consequence for this decision.** If the flight software is PX4-sized, M9 is not met by the STM32H735ZG, and under decision 3 the selection changes to the **STM32H5F5ZJ**, after its processing-load check (W1, C5). This check matters: PX4 normally runs on double-precision Cortex-M7 parts, and the H5F5ZJ is a 250 MHz Cortex-M33 with a single-precision FPU. A multicopter-only build size, measured from the linker output, is needed before the change is made (Open item 1).

### External memory interfaces
The ST product lists show **SD/MMC and Octo-SPI** on the STM32H735ZG, STM32H725ZG, STM32H5F5ZJ and STM32H5F4ZJ (number of instances not given in the lists; to be confirmed in the datasheets). External storage is therefore possible with either processor:
- **Software storage**: a separate serial NOR flash on the Octo-SPI of the Primary and of the Secondary (one per unit, in its own power domain, not shared). Proposed use: second image slot, backup image and configuration data, with the code running from internal flash; execution from external flash only if the code exceeds internal flash.
- **Log storage**: the log is not safety-critical. The decision maker wants all three units' logs on one removable SD card. An SD card has a single host, so it is proposed that the card is on the **Monitor's SDMMC**, with the Primary and the Secondary sending log records over Links A and B at the lowest priority and a limited rate (no Primary–Secondary path, ADR 010; logging must not affect the Monitor's checks, L0-FCH-CRT-0010). The added link traffic counts in the data budget of ADR 016. This is a proposal, to be decided in a storage ADR.
- SDMMC does not use an SPI port, so the SPI budget (M6) is unchanged by the SD card.

## Decision

1. The selection criteria above (M1 to M10 mandatory, W1 to W6 weighted, C1 to C5 checked after selection) are the criteria for the FCH processor.
2. **The FCH processor is the STM32H735ZG (Cortex-M7, 550 MHz, LQFP144) in its −40 to 125 °C grade**, for the Primary, the Secondary and the Monitor. The exact ordering code for the 125 °C grade is to be confirmed with ST.
3. **The selection is conditional on M9**: the flight software, with 50 % spare, must fit in 1 MB of internal flash and 564 KB of RAM. If the flight software estimate does not fit, the selection changes to the **STM32H5F5ZJ** (4 MB flash, 1.5 MB RAM, 125 °C), after a processing-load check of the 250 MHz single-precision core (W1, C5).
4. The **STM32H725ZG** is an accepted substitute if hardware cryptography is not required (same core, memory, package and temperature grade; TRNG only).

## Consequences

### Positive
✅ One part meets every interface in ADRs 003 to 011: 3 CAN FD, Ethernet with IEEE 1588, 11 serial ports, USB, 6 SPI.
✅ 550 MHz with a double-precision FPU and tightly coupled memory gives processing margin for the navigation filter and control law on the Primary, and the same margin on the Monitor for comparison.
✅ 125 °C rating gives margin above an 85 °C environment.
✅ The AES/SHA engine and TRNG support the authentication open items in ADRs 007, 009 and 011.
✅ LQFP144 allows visual inspection and rework of solder joints.
✅ The criteria are recorded, so the choice can be re-checked when the software size or environment is known.

### Negative
⚠️ **1 MB internal flash is the main risk.** Against the PX4 benchmark (≈ 2 MB for the Pixhawk 6X default build), PX4-sized software does not fit the STM32H735ZG (see "Flash and RAM assessment"). The fallback (STM32H5F5ZJ) has the flash but less processing power; external Octo-SPI flash is the alternative on the H735.
⚠️ **Identical processors on all three units** share common-mode failures (silicon errata, toolchain, shared software). ADR 002 open item 10 (dissimilarity) remains open and is made more pressing by this decision.
⚠️ The H735ZG has no TrustZone or product-state lifecycle (as in the H5 family); secure boot and debug lock rely on the H7 readout protection and option bytes.
⚠️ The UART count in the ST list may include low-power UARTs, and RTS/CTS pins depend on the package; C1 may reduce the usable count.
⚠️ Hardware cryptography may bring export-control paperwork for the part.

### Neutral
- The STM32H743/H753 used on common flight controllers was rejected only because of its 2 CAN FD controllers and 85 °C rating; its 2 MB flash would otherwise suit larger software.
- The ST list gives "Advanced Motor Control Timers" as "-" for the H72x/H73x parts; the PWM timer channels available in LQFP144 are to be confirmed in C1.

### Open items
1. **Flight software size and load estimate** (M9, W1, C5): decides between the STM32H735ZG and the STM32H5F5ZJ. Benchmark: PX4. Next steps: measure the flash and RAM use of a multicopter-only PX4 build (for example `px4_fmu-v6x_multicopter`) from the linker output; fix the reading of "50 % spare"; add the bootloader and image slots of ADR 017; run the processing-load check of the STM32H5F5ZJ if the H735ZG does not fit.
9. **Storage ADR**: log SD card (proposed on the Monitor's SDMMC) and Octo-SPI flash on the Primary and the Secondary; number of SDMMC and Octo-SPI instances on LQFP144 for both processors (C1).
2. **Pin assignment** in STM32CubeMX for LQFP144 (C1), including RTS/CTS for telemetry and the external UART, and SBUS RX inversion (C2).
3. **Ordering code** for the 125 °C grade and confirmation of the temperature definition (ambient or junction) in the datasheet.
4. **Errata and certification material** (C3, C4): errata sheet review; ST safety documentation; longevity programme.
5. **Environmental requirement**: an L0/L1 operating temperature requirement to replace the assumed 85 °C environment in M8.
6. **Dissimilarity** (ADR 002 open item 10): whether one unit (for example, the Monitor) should use a different processor despite M1.
7. **Reconcile with the draft sensor-options workbook** (`docs/reference_information/Tarhund_Proposed_FC_Sensor_Options_v0.1.xlsx`, revision 0.1, 2026-11-26). It assumes a flight processor running the stock Pixhawk 6X firmware (STM32H753 or STM32H743, PX4/ArduPilot drivers) with three IMU sites and two barometers, and a dissimilar NXP S32K344 Monitor with its own firmware; it also reports 52-week lead times for the STM32H753/H743. This conflicts with M1 (same processor on all units), with this selection, and with ADR 002 (one IMU, barometer and magnetometer per unit). The availability of the STM32H735ZG was not checked.
8. **Sensor bus allocation**: assign each IMU, barometer, magnetometer and the FRAM to SPI/I²C buses once the sensor arrangement (ADR 002 vs the workbook) is settled; one SPI bus per IMU is preferred.

## Alternatives

These were assessed by the author of this ADR for review and were not stated by the decision maker.

### Alternative 1: STM32H5F5ZJ as the baseline
- **Pros**: 4 MB flash and 1.5 MB RAM remove the software-size risk; TrustZone, product-state lifecycle and a full crypto/PKA engine; 125 °C.
- **Cons**: 250 MHz with a single-precision FPU; less margin for the navigation filter; newer family with less use in flight controllers.

### Alternative 2: STM32H743/H753 (as on the Pixhawk 6X)
- **Pros**: 2 MB flash, 1 MB RAM; widely used in flight controllers.
- **Cons**: only 2 CAN FD (fails M2); 85 °C (fails M8).

### Alternative 3: STM32H730 with external flash
- **Pros**: same core and peripherals as the H735 at lower cost; external memory removes the size limit.
- **Cons**: 85 °C; an external flash adds a part, a failure mode and certification evidence for execution from external memory.

### Alternative 4: Dissimilar processors (for example, H735ZG for Primary/Secondary and H5F5ZJ for the Monitor)
- **Pros**: reduces common-mode failures between the Monitor and the units it checks.
- **Cons**: against the decision that all units use the same processor; two hardware designs, toolchains and software builds.

## Affected Functions

High-Level Functions:
  - All high-level functions run on the selected processor; in particular HLF-001 Provide Stability & Control, HLF-002 Provide Navigation Solution, and HLF-008 Provide Health Monitoring.

## Related Requirements
- L0-FCH-CRT-0004: Catastrophic failure conditions are extremely improbable
- L0-FCH-CRT-0005: No single failure results in a catastrophic failure condition
- L0-FCH-CRT-0015: Software and airborne electronic hardware affecting containment are developed to a TCCA-recognised standard

## References
- ADR 014: CAN Network Architecture: Per-Unit Connector Sets, Two CAN Lines per Unit, and CAN#1 Motor-Control Ports with Listen Ports
- ADR 002: Three-Unit Primary / Secondary / Monitor Compute Architecture
- ADR 003 to ADR 011 (interface needs used in the criteria)
- STM32H5 and STM32H7 product lists (docs/reference_information); ST AN2606 Rev 71; PX4 Pixhawk 6X page
- ADR 016: Inter-Processor Data Link Interface on the Card: UART or SPI (Open Decision)
- ADR 017: Software Loading of the Three Processors in Production and in the Field (Open Decision)
- PX4 benchmark (flash size): PX4 forum, "Region `flash' overflowed by 18972 bytes (make px4_fmu_v6x)", https://discuss.px4.io/t/region-flash-overflowed-by-18972-bytes-make-px4-fmu-v6x/48209; PX4 forum, "Can't build SIH firmware for ARKV6X", https://discuss.px4.io/t/cant-build-sih-firmware-for-arkv6x/41766; PX4 docs, "Binary Size Profiling", https://docs.px4.io/main/en/debug/binary_size_profiling.html; MathWorks, "Troubleshooting Flash Overflow", https://mathworks.com/help/uav/px4/ug/troubleshooting-flash-overflow-px4.html
