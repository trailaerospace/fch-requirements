# FCH Reference Information

This file indexes the reference material kept in `docs/reference_information/` and the online regulatory sources used for FCH requirements.

## Documents in This Folder

| File | Document | Type |
|------|----------|------|
| `TC AC_901-001.pdf` | Transport Canada AC 901-001, Issue 01 (2025-04-01): RPAS Safety Assurance – Declaration and Pre-Validated Declaration Processes | Regulatory guidance |
| `TC AC_922-001_ISSUE_02.pdf` | Transport Canada AC 922-001, Issue 02 (2025-04-01): RPAS Safety Assurance (methods for demonstrating compliance with Standard 922) | Regulatory guidance |
| `AIR6110 - Contiguous Aircraft - System Development Process Example.pdf` | SAE AIR6110 (2011-12, reaffirmed 2020-02): Contiguous Aircraft/System Development Process Example (supports ARP4754A; worked example on a braking system) | Industry guidance (SAE) |
| `ARP5366 - Autopilot, Flight Director, and Autothrust Systems.pdf` | SAE ARP5366 (2001-10, reaffirmed 2017-01): Autopilot, Flight Director, and Autothrust Systems | Industry guidance (SAE) |
| `ARP94910 - Aerospace - Vehicle Management Systems - Flight Control Design.pdf` | SAE ARP94910 (2012-12): Aerospace – Vehicle Management Systems – Flight Control Design, Installation and Test of, Military Unmanned Aircraft, Specification Guide For | Industry guidance (SAE) |
| `Application of SAE ARP4754A to Flight Critical Systems.pdf` | NASA/CR-2015-218982 (2015-11), E. M. Peterson: Application of SAE ARP4754A to Flight Critical Systems | NASA contractor report |
| `car_901_and_standard_922.md` | CARs (SOR/96-433) sections 901.67–901.96 and Standard 922 (RPAS Safety Assurance): verbatim text with summaries, for requirement review. Retrieved 2026-12-06 | Regulatory extract (derived from the online sources below) |
| `STM32H5_ProductsList.xlsx` | STMicroelectronics STM32H5 series product selector export (85 part numbers, Arm Cortex-M33 up to 250 MHz): package, core/frequency, FPU, Flash/RAM, timers, ADC/DAC, CAN FD, I2C/I3C/SPI/USART/UART, USB, Ethernet, cryptography and security functions, supply voltage/current, operating temperature range. Exported 2026-12-06 | Component selection data (vendor) |
| `STM32H7_ProductsList.xlsx` | STMicroelectronics STM32H7 series product selector export (149 part numbers, Arm Cortex-M7 single- and dual-core up to 600 MHz): same parameters as the H5 export plus ITCM/DTCM RAM, 16-bit ADCs, co-processor and NPU fields. Exported 2026-12-06 | Component selection data (vendor) |
| `Tarhund_Proposed_FC_Sensor_Options_v0.1.xlsx` | UAV Flight Controller — Sensor Options, revision 0.1 (draft), snapshot 2026-11-26: candidate IMUs, barometers, magnetometers and airspeed sensors with lifecycle, PX4/ArduPilot driver support and distributor availability, a proposed sensor selection, and a first processor availability snapshot (STM32H753/H743 flight processor, NXP S32K344 monitor, NXP i.MX RT1176 option) | Trade study input (draft, external proposal) |

## Online Regulatory Sources

### Canadian Aviation Regulations (CARs), SOR/96-433

| Format | URL |
|--------|-----|
| Full text (HTML) | https://laws-lois.justice.gc.ca/eng/regulations/SOR-96-433/FullText.html |
| XML | https://laws-lois.justice.gc.ca/eng/XML/SOR-96-433.xml |

### CARs Standard 922: RPAS Safety Assurance

- https://tc.canada.ca/en/corporate-services/acts-regulations/list-regulations/canadian-aviation-regulations-sor-96-433/standards/standard-922-rpas-safety-assurance

## Using These References

When writing FCH requirements, cite the relevant source (document name and section, or regulation number) in the requirement `rationale` so traceability runs regulation → L0 → L1 → L2 → verification.

## Adding New References

1. Add the file to this folder (or the URL to the online sources above).
2. Add a row or entry to this file.
3. Cite it by name in the `rationale` of any requirement that depends on it.
