# ADR 016: Inter-Processor Data Link Interface on the Card: UART or SPI (Open Decision)

Date: 2026-12-07

## Status
Proposed. **Decision open**: the interface type for Links A and B (UART or SPI) is not yet selected; see Open decision D1.

## Context

ADR 010 defines two point-to-point data links between the compute units of ADR 002: **Link A Monitor–Primary** and **Link B Monitor–Secondary**, with no Primary–Secondary link. ADR 010 selected UART for both links and assessed SPI as an alternative. Its data budget (ADR 010 open item 1) is not yet known, and the choice of interface depends on it.

The decision maker has asked to keep the interface choice open, with **UART and SPI as the two alternatives**, for links **within the card itself** (all three processors on the same card).

This ADR records the two alternatives, the criteria for choosing between them, and what has to be known before the choice is made. Everything else in ADR 010 section 1 still applies to both alternatives: point-to-point links, DMA, the message protocol (message ID, sequence number, timestamp, CRC), timeouts, and digital isolation at each power-domain boundary.

### Key Requirements
- **L0-FCH-CRT-0004**: Catastrophic failure conditions are extremely improbable
- **L0-FCH-CRT-0005**: No single failure results in a catastrophic failure condition
- **L0-FCH-CRT-0012**: Failures of systems required to prevent leaving the operational volume are annunciated to the operator
- **L0-FCH-CRT-0016**: Probability of loss of RPA control is remote or less

### Design Constraints
- No Primary–Secondary link; Links A and B are separate, each with its own peripheral at each end (ADR 010).
- Each link crosses a digital isolator at the Monitor's power-domain boundary (ADR 010; ADR 002 power lines). Isolator propagation delay affects the maximum rate of both interfaces.
- A failed unit may disturb only its own link (ADR 010, fault containment; ARP94910 section 3.1.3.2).
- A lost or corrupt link is a failure indication for the far unit, not a loss of the near unit (ADR 010).
- Processor: STM32H735ZG in LQFP144 for all three units (ADR 012), with 6 SPI and 11 USART/UART ports (as listed by ST; ADR 012). Other uses of these peripherals: SPI for the IMU, barometer and parameter memory on every unit (ADR 012 criterion M6); UARTs for the telemetry radio, SBUS, GNSS fallback and debug (ADR 012 criterion M4).
- The links are on one card, so no cable and no RS-422 transceivers are needed (ADR 010 decision 1.4 calls for RS-422 only for separate boards).

## Decision

**Open.** Links A and B will use the **same** interface type, chosen between:
- **Option U: UART**, as currently stated in ADR 010; or
- **Option S: SPI**, with the Monitor as SPI master of both links.

The choice is made under Open decision D1, using the criteria below, once the data budget (ADR 010 open item 1) is known.

### Option U: UART
- One USART at each end of each link, full duplex, 8N1 or 8E1, DMA in both directions. Optional RTS/CTS hardware flow control.
- Either end can send at any time (symmetric). Each unit sends its data on its own schedule, and the Monitor sends commands and status when it needs to.
- Signals across the isolator per link: TX and RX (2), plus RTS and CTS if flow control is used (4).

### Option S: SPI
- One SPI peripheral per link at each end: the **Monitor is master** of Link A and of Link B, using two separate SPI peripherals. The Primary and the Secondary are SPI slaves.
- The Monitor starts every transfer. Each transfer is full duplex: the Monitor's message goes out on MOSI while the unit's message comes back on MISO.
- A **data-ready line** from each unit to the Monitor lets the unit ask for a transfer (for example, an urgent fault report) between the Monitor's scheduled polls.
- Signals across the isolator per link: SCK, MOSI, MISO, NSS (4), plus data-ready (5).

### Selection criteria
| ID | Criterion | Why it matters |
|---|---|---|
| C1 | **Throughput margin**: required data rate per direction (ADR 010 open item 1) against the achievable rate through the isolator, with at least 50 % margin | Sensor, navigation and command data for cross-comparison |
| C2 | **Latency and timing**: worst-case delay from data available at the unit to data used at the Monitor, and how well the Monitor can align samples from the Primary and the Secondary | Comparison thresholds and detection time (ADR 002) |
| C3 | **Fault containment**: what a failed unit (stuck output, babbling, stopped clock, wrong timing) can do to the link and to the Monitor | ADR 010, ARP94910 section 3.1.3.2 |
| C4 | **Failure detection**: how quickly and reliably a dead or faulty far end is detected | ADR 010 decision 1.3, LLF-HLF-008-03 |
| C5 | **Initiative**: whether the Primary or the Secondary can send an urgent message without waiting | Fault reporting time |
| C6 | **Peripheral and pin budget** on the STM32H735ZG (SPI count against M6, UART count against M4, isolator channels) | ADR 012 |
| C7 | **Software complexity and verification effort** (driver, DMA handling, error recovery) | L0-FCH-CRT-0015 development assurance |

### Assessment against the criteria (author's assessment, for review)
| Criterion | Option U: UART | Option S: SPI |
|---|---|---|
| C1 Throughput | Several Mbit/s per direction. The upper limit depends on the USART kernel clock and oversampling, and on the isolator's maximum data rate and pulse-width distortion; to be confirmed in the datasheets. | Tens of Mbit/s. The clock is limited by the round trip through the isolator (SCK out, MISO back) plus the slave's output delay; to be calculated for the selected isolator. |
| C2 Latency and timing | Asynchronous: each side sends on its own schedule, and samples are aligned using the timestamps of ADR 010. | Synchronous to the Monitor: the Monitor polls both links on its own schedule, so samples from the Primary and the Secondary arrive in a fixed pattern. Polling adds up to one poll period of delay unless the data-ready line is used. |
| C3 Fault containment | A faulty unit can only send bad, missing or excess data on its own RX line to the Monitor; it cannot block Link B. A babbling unit loads the Monitor's DMA and interrupt handling. | A slave can drive MISO only while the Monitor selects it, so it cannot send unrequested data. A stuck MISO gives bad data on that link only. A faulty data-ready line could cause the Monitor to poll too often (rate limit needed). A Monitor fault stops both links (also true in practice for UART, since the Monitor is the only peer). |
| C4 Failure detection | Detected by message timeout, sequence and CRC checks. | Detected on every poll (no or invalid response), so detection time is the poll period. |
| C5 Initiative | Either end can send at any time. | Units cannot start a transfer; they need the data-ready line and must wait for the Monitor to respond to it. |
| C6 Budget | Monitor: 2 USARTs; Primary/Secondary: 1 USART each. UARTs are plentiful (11 listed). 2 isolator channels per link (4 with RTS/CTS). | Monitor: 2 SPIs; Primary/Secondary: 1 SPI each, in addition to the sensor and memory SPIs. Must be checked against M6 (6 SPI): on the Monitor, IMU, barometer, memory and 2 links take 5 if each has its own bus. 5 isolator channels per link. |
| C7 Software | Simple and widely used; DMA with idle-line detection handles variable-length messages. | Fixed-length transfers simplify DMA, but slave mode needs the response loaded before the master clocks it out (DMA must stay ahead of the Monitor), and resynchronization after a lost NSS edge or a partial transfer must be designed. |

## Consequences

### Positive
✅ The interface choice is tied to a known data budget instead of being fixed early, so the link is neither undersized nor more complex than needed.
✅ Both options keep the ADR 010 architecture unchanged: two separate point-to-point links, no Primary–Secondary path, digital isolation, and the same message protocol and integrity checks.
✅ Both options fit on one card without RS-422 transceivers.

### Negative
⚠️ **Open decision on the critical path.** The link interface affects the schematic (isolator channel count, pin assignment, ADR 012 check C1) and the Monitor software. It must be closed before the card layout starts.
⚠️ **The data budget is still unknown** (ADR 010 open item 1). Until it is estimated, neither option can be confirmed against C1.
⚠️ If the units are later put on separate cards (ADR 010 open item 5, ADR 014 open item 6), SPI over a cable is harder than UART (clock skew, round-trip delay), and RS-422 would be needed for both. This favors UART if separate cards remain possible.

### Neutral
- The discrete signals of ADR 010 (alive signals and the Monitor command pairs) are not affected by this choice.
- The interface choice does not change which data is exchanged; that is defined by ADR 010 open items 1 and 2.

### Open decision
**D1. Link A and B interface: UART or SPI.** To be decided by the decision maker once the following are known:
1. The data budget per direction and per link (ADR 010 open item 1), including the latency the Monitor's comparisons can tolerate (C1, C2).
2. The achievable rate of each option through the selected isolator, with the USART kernel clock, SPI clock and isolator timing from the datasheets (C1).
3. The SPI and UART allocation on each unit after the sensor buses are fixed (C6, ADR 012 M4 and M6).
4. Whether the three units stay on one card (ADR 010 open item 5).

Author's suggested rule for D1, for review: **choose UART if the budget, with 50 % margin, fits the confirmed UART rate; otherwise choose SPI.**

### Open items
1. **Isolator selection**: part, channel count and direction per link (2 or 4 for UART, 5 for SPI), maximum data rate, propagation delay and pulse-width distortion.
2. **For SPI**: poll period, transfer length, the data-ready protocol and its rate limit, SPI mode and clock rate, and recovery from a partial or misaligned transfer.
3. **For UART**: baud rate, frame format, whether RTS/CTS is used, and idle-line framing.
4. **ADR 010 update**: once D1 is closed, ADR 010 decision 1.1 is updated to the selected interface.

## Alternatives

Other on-card interfaces were considered and are not part of the open decision: CAN FD (FDCAN controllers are fully allocated by ADR 014), shared-memory (FMC to dual-port SRAM; couples the units, against ARP94910 section 3.1.3.2), I²C (slow, shared lines), PSSI parallel interface (many lines to isolate), SAI used as a serial link (unusual use, verification effort), USB (host/device asymmetry; only USB is the maintenance port, ADR 011), Ethernet (one MAC, used by the payload LAN, ADR 008) and OCTOSPI (master only on the STM32H735).

## Affected Functions

High-Level Functions:
  - HLF-008: Provide Health Monitoring
  - HLF-009: Provide Emergency & Failsafe Management

Low-Level Functions:
  - LLF-HLF-008-03: Detect Failures
  - LLF-HLF-008-04: Isolate Failures
  - LLF-HLF-009-01: Manage Redundant Sensors
  - LLF-HLF-009-03: Detect Failover Conditions
  - LLF-HLF-009-05: Track Redundancy Status

## Related Requirements
- L0-FCH-CRT-0004: Catastrophic failure conditions are extremely improbable
- L0-FCH-CRT-0005: No single failure results in a catastrophic failure condition
- L0-FCH-CRT-0012: Failures of systems required to prevent leaving the operational volume are annunciated to the operator
- L0-FCH-CRT-0015: Software and airborne electronic hardware affecting containment are developed to a TCCA-recognised standard
- L0-FCH-CRT-0016: Probability of loss of RPA control is remote or less

## References
- ADR 002: Three-Unit Primary / Secondary / Monitor Compute Architecture
- ADR 010: Inter-Processor Links (Monitor-to-Primary and Monitor-to-Secondary only) and External Integration Ports
- ADR 012: Processor Selection Criteria and Selected Processor (STM32H735ZG)
- ADR 014: CAN Network Architecture: Per-Unit Connector Sets, Two CAN Lines per Unit, and CAN#1 Motor-Control Ports with Listen Ports
- SAE ARP94910 (2012-12), section 3.1.3.2
