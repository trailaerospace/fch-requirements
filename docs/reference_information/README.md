# FCH Reference Information

## Regulatory Standards and Compliance

### Canadian Aviation Regulations (CARs)

**Standard 922: RPAS Safety Assurance**
- **Source**: Canadian Transportation and Logistics Council
- **URL**: https://tc.canada.ca/en/corporate-services/acts-regulations/list-regulations/canadian-aviation-regulations-sor-96-433/standards/standard-922-rpas-safety-assurance
- **Relevance**: Defines safety assurance requirements for Remotely Piloted Aircraft Systems (RPAS) operations in Canadian airspace
- **Impact on FCH**:
  - System reliability and fault tolerance requirements
  - Safety-critical function design principles
  - Electromagnetic compatibility and interference requirements
  - Environmental testing and validation procedures
  - Documentation and traceability requirements for safety-critical hardware

**Key Sections Applicable to FCH**:
- Airworthiness requirements for autonomous flight control systems
- Failure modes and effects analysis (FMEA) for critical components
- Environmental operating limits (temperature, pressure, vibration)
- Electromagnetic immunity and emissions standards
- Mean Time Between Failures (MTBF) requirements
- System validation and verification procedures

---

## Document Control

| Field | Value |
|-------|-------|
| Last Updated | 2024-01-20 |
| Maintained By | Systems Engineering Team |
| Version | 1.0 |

---

## How to Use This Reference

When creating FCH requirements:

1. **Review applicable regulations** in this document
2. **Reference regulation sources** in requirement `rationale` section
3. **Map regulatory requirements** to L0/L1/L2 specifications
4. **Ensure traceability** from regulation → L0 → L1 → L2 → verification

**Example requirement with regulatory traceability**:
```yaml
id: L0-FCH-SAF-0001
title: Flight control system shall meet Canadian Standard 922 safety requirements
statement: |
  The Flight Control Hardware shall be designed, tested, and documented to comply with
  Transport Canada's Standard 922 for RPAS Safety Assurance, including reliability,
  fault tolerance, and environmental testing requirements.

rationale: |
  Standard 922 (see: https://tc.canada.ca/.../standard-922-rpas-safety-assurance)
  establishes baseline safety assurance requirements for RPAS operations in Canadian
  airspace. FCH must demonstrate compliance for regulatory approval and safe operations.
```

---

## Adding New References

To add additional regulatory or technical references:

1. Add entry to this file with:
   - **Source**: Document/regulation name
   - **URL**: Link to authoritative source
   - **Relevance**: Why it matters for FCH
   - **Impact on FCH**: Which subsystems/requirements are affected

2. Cross-reference in requirement YAML files using URLs and requirement IDs

3. Update this document's "Last Updated" date

4. Create issue or PR if adding significant new regulatory requirements

---

## Future Reference Additions

- [ ] MIL-STD-810H: Environmental test methods
- [ ] DO-254: Design assurance guidance for airborne hardware
- [ ] MIL-HDBK-217: Reliability prediction for electronics
- [ ] IEC 60945: Safety of small craft - electrical equipment
- [ ] FCC Part 15: Electromagnetic emissions limits (US)
- [ ] CE Marking / EMC Directive (EU)

---

**Questions or new references to add?** Create an issue in the GitHub repository or contact systems-engineering@trailaerospace.com
