# Prompt Kit: Decomposing L0 to L1 Requirements

Use this kit when you need to decompose a mission-level (L0) requirement into system-level (L1) requirements.

## Overview

L0 requirements describe WHAT the product must do from a mission perspective.
L1 requirements describe HOW the system achieves this by allocating responsibilities to subsystems.

**Example**:
- L0: "Power subsystem shall reliably provide energy for autonomous flight in -20°C to +60°C"
- L1: "Primary 5V rail shall maintain ±5% regulation across temperature range"
- L1: "Thermal management shall keep component junctions within safe limits"
- L1: "Battery interface shall safely charge and discharge LiPo cells"

## Situation Setup

Provide:
1. The parent L0 requirement (paste the YAML)
2. Major subsystems involved
3. Key design constraints
4. Performance targets

**Example context**:
> Parent L0 requirement:
> ```yaml
> id: L0-FCH-PWR-0001
> title: Power subsystem shall provide reliable energy for autonomous flight operations
> statement: |
>   The Flight Control Hardware power subsystem shall provide reliable energy distribution
>   to all onboard systems, maintaining nominal voltage regulation across the full operating
>   environment...
> ```
> 
> Major subsystems:
> - Voltage regulation (buck converters for 5V and 3.3V rails)
> - Power distribution and sequencing
> - Thermal management (heat dissipation from regulators)
> - Battery interface (LiPo charging/discharging)

## Claude Prompt Template

```
I have an L0 (mission-level) requirement for Flight Control Hardware that I need to decompose 
into L1 (system-level) requirements.

**Parent L0 Requirement**:
[Paste your L0 requirement YAML here]

**System Architecture Context**:
[Describe the major subsystems and their responsibilities]

**Key Constraints**:
[Temperature ranges, power levels, size/weight limits, etc.]

**Performance Targets**:
[Voltage regulation specs, efficiency, response times, etc.]

Please create L1 requirements that:
1. Allocate the L0 requirement responsibility to specific subsystems
2. Each L1 is independently verifiable at system level
3. Together, all L1 requirements satisfy the parent L0
4. Use clear, measurable acceptance criteria
5. Include rationale explaining subsystem responsibilities

Provide each L1 requirement as a YAML list entry following
docs/requirements/templates/requirement.template.yaml, to be appended to the L1 requirements
file (always use the .yaml extension), with:
- id: L1-FCH-{TOPIC}-NNNN (where TOPIC is OPS, PWR, THM, STR, ELM, BRD, INT or CRT)
- tier: L1, domain: FCH, topic: [topic code]
- title, statement, rationale, priority (Must | Should | Could), status: proposed, owner
- acceptance_criteria as Given/When/Then items, verify_method (Test | Analysis | Inspection | Demonstration)
- parent_ids: [L0 ID]
- dependencies (other L1 IDs), constraints, assumptions, notes, tags
```

## Example: Decomposing Power L0 to L1

**Input to Claude**:

```
I have an L0 requirement for the power subsystem of Flight Control Hardware.
The UAV operates at -20°C to +60°C, with a 11-14V battery input.

Parent L0:
```yaml
id: L0-FCH-PWR-0001
title: Power subsystem shall provide reliable energy for autonomous flight operations
statement: The power subsystem shall provide reliable energy distribution to all onboard 
systems, maintaining nominal voltage regulation across the full operating environment 
(sea level to 10,000 feet altitude, -20°C to +60°C ambient temperature, 11-14V battery input) 
throughout mission duration (1-2 hour continuous flight).
```

Major subsystems:
- 5V Primary Rail (microcontroller, main processor)
- 3.3V Secondary Rail (sensors, analog circuits)
- 12V Auxiliary Rail (high-current output drivers)
- Thermal cooling (heat dissipation from regulators)
- Battery management (charging, protection, monitoring)

Targets:
- Output voltage regulation: ±5% across temperature range
- Efficiency: >85% at typical load
- Thermal: component junctions <85°C
```

**Expected Claude Output**:

Will generate 4-5 L1 requirements like:

```yaml
- id: L1-FCH-PWR-0010
  tier: L1
  title: Voltage regulation subsystem supplies regulated DC rails to all FCH circuits
  domain: FCH
  topic: PWR
  statement: >-
    The voltage regulation subsystem shall convert the battery input (11-14V) to regulated
    DC outputs (5V, 3.3V, 12V) with regulation within ±5% across temperature and ripple below
    100mV peak-to-peak for digital logic, sensors, and output drivers.
  acceptance_criteria:
    - Given 10% to 100% load and -20°C to +60°C, when output voltage is measured, then it is
      within ±5% of nominal.
  verify_method: Test
  parent_ids: [L0-FCH-PWR-0001]
  # ... remaining fields as in requirement.template.yaml

- id: L1-FCH-THM-0010
  tier: L1
  title: Thermal management system maintains component temperatures within safe limits
  domain: FCH
  topic: THM
  statement: >-
    The thermal management system shall dissipate heat from power converters and high-power
    components to keep all semiconductor junction temperatures below maximum ratings across the
    full operating environment (-20°C to +60°C ambient).
  acceptance_criteria:
    - Given +60°C ambient and maximum load, when junction temperatures are measured, then each
      is below its rated maximum.
  verify_method: Test
  parent_ids: [L0-FCH-PWR-0001]
  # ... remaining fields as in requirement.template.yaml
```

## Validation Checklist

After Claude generates L1 requirements, verify:

- [ ] Every major subsystem mentioned in L0 has an L1 requirement
- [ ] Each L1 is specific to one subsystem (not mixing responsibilities)
- [ ] Each L1 is independently measurable/testable
- [ ] Together, all L1s comprehensively satisfy the parent L0
- [ ] No circular dependencies between L1s
- [ ] Each L1 specifies acceptance criteria, not design approach
- [ ] Rationale explains subsystem responsibility and trade-offs
- [ ] `parent_ids` links to the parent L0
- [ ] `domain` and `topic` (topic code) are filled in correctly
- [ ] `dependencies` links to sibling L1s where relevant

## Refining the Output

If Claude's output doesn't feel complete:

1. **Missing subsystem?** Ask Claude to add it and explain why
2. **Too detailed?** That's L2 — have Claude simplify to system level
3. **Unclear rationale?** Ask Claude to explain the engineering trade-off
4. **Acceptance criteria vague?** Ask Claude to make them measurable

Example refinement prompt:
> "The L1 for thermal management is good, but can you clarify the acceptance criteria?
>  Instead of 'maintain within safe limits,' what specific junction temperature target
>  should we use for acceptance testing?"

## Next Steps

After creating L1 requirements:

1. Have domain experts (thermal engineer, power engineer, etc.) review L1 for their subsystem
2. Ensure L1s are consistent and non-conflicting
3. Update `status` to `approved` when team agrees
4. Detail each L1 into L2 design specs (an L1 → L2 prompt kit is not yet available)
5. Check the hierarchy (`parent_ids`) by review; a traceability validator is planned

---

**Example Files**:
- `L0` requirements: See `docs/requirements/L0/`
- `L1` requirements: `docs/requirements/L1/` (no entries yet)
- Detailed instruction: See `../instruction_sheet.md`
