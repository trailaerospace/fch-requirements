# Architecture Documentation

This directory contains system architecture documentation for the Flight Control Hardware (FCH) project.

## Organization

- **`context.md`**: System context, design constraints, and quality attributes
- **`adr/`**: [Architecture Decision Records (ADRs)](adr/README.md) — major design decisions and trade-offs
- **`diagrams/`**: Visual representations of system architecture (data flow, state machines, sequence diagrams)
- **`icd/`**: Interface Control Documents (ICDs) defining system-level interfaces

## Architecture Decision Records (ADRs)

ADRs capture important architectural decisions with context, alternatives, and consequences. Use these to understand why systems are designed the way they are, and to find previous architectural discussions.

**[ADR Index →](adr/README.md)**

## Design Principles

The FCH architecture is designed following these principles:

1. **Safety-First**: Critical functions prioritized for safety and reliability
2. **Traceability**: All design decisions linked to requirements (L0 → L1 → L2)
3. **Modularity**: Subsystems loosely coupled, well-defined interfaces
4. **Verifiability**: Architecture supports clear verification strategies
5. **Maintainability**: Decisions documented, rationale preserved for future teams

## Subsystems

Major subsystems are defined in the functional decomposition:

- **Control**: Pitch, roll, yaw, and thrust control
- **Navigation**: GPS, INS, sensor fusion, attitude/altitude estimation
- **Power Distribution**: Voltage regulation, load management, battery monitoring
- **Health Monitoring**: Sensor validation, failure detection, fault logging
- **Failsafe & Redundancy**: Automatic failover, safe mode, return-to-launch
- **Communication**: Command reception, telemetry transmission, data logging
- **Mission Management**: Waypoint navigation, flight planning, autonomous execution
- **Payload Management**: Payload power, activation, data streaming
- **Aircraft Information Broadcasting**: ADS-B-equivalent transponder functionality

## Mapping Decisions to Functions

Each ADR should reference the high-level functions (HLF) and low-level functions (LLF) that it affects:

```markdown
## Affected Functions

- HLF-001: Provide Stability & Control
  - LLF-HLF-001-01: Control Pitch
  - LLF-HLF-001-02: Control Roll
  
- HLF-002: Provide Navigation Solution
  - LLF-HLF-002-03: Fuse Navigation Sensor Data
```

## References

- **Function Decomposition**: See [`docs/high_level_functions.yaml`](../high_level_functions.yaml) and [`docs/low_level_functions.yaml`](../low_level_functions.yaml)
- **Requirements**: See [`docs/requirements/`](../requirements/)
- **Verification Strategy**: See [`docs/verification/`](../verification/)

---

**Last Updated**: 2026-12-06  
**Maintained by**: Systems Engineering Team
