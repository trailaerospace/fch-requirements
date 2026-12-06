# Prompt Kit: Authoring L0 Requirements

Use this kit when you need to write a mission-level (L0) requirement for FCH.

## Situation Setup

Provide context about what you're documenting:

**Example context to give Claude**:
> I need to write an L0 requirement for the Power Supply subsystem of Flight Control Hardware.
> The UAV operates at altitudes up to 10,000 feet, temperatures from -20°C to +60°C.
> Power comes from a 11-14V LiPo battery. We need to ensure reliable power delivery across all conditions.

## Claude Prompt Template

```
Write an L0 (mission-level) requirement for Flight Control Hardware with the following context:

**Mission/Product Context**:
[Provide your situation context here]

**Requirement Focus**:
[What aspect are you documenting? Power? Thermal? Structural?]

**Constraints/Assumptions**:
[Any known limitations or design constraints]

Use the following structure:

id: L0-FCH-SUBSYS-NNNN
title: [One-line mission objective]
statement: |
  [High-level mission requirement.
   Focus on WHAT the system must do, not HOW.
   Include measurable objectives where possible.]

priority: [HIGH | MEDIUM | LOW]
status: DRAFT
owner: [My name/email]

rationale: |
  [Why is this requirement important for the mission?
   What problem does it solve?]

acceptance_criteria: |
  [How will we know the mission objective is satisfied?]

related_requirements:
  - [Any parent or related requirements]

Provide the complete YAML requirement ready to save.
```

## Example: Power Supply L0 Requirement

**Context provided**:
> Flight Control Hardware needs to reliably power a UAV in extreme conditions.
> Operating altitude: sea level to 10,000 feet
> Operating temperature: -20°C to +60°C
> Power source: 11-14V nominal LiPo battery
> Mission duration: 1-2 hours continuous flight

**Claude Output** (what you should expect):

```yaml
id: L0-FCH-PWR-0001
title: Power subsystem shall provide reliable energy for autonomous flight operations
statement: |
  The Flight Control Hardware power subsystem shall provide reliable energy distribution
  to all onboard systems, maintaining nominal voltage regulation across the full operating
  environment (sea level to 10,000 feet altitude, -20°C to +60°C ambient temperature,
  11-14V battery input) throughout the mission duration (1-2 hour continuous flight operations).

priority: HIGH
status: DRAFT
owner: your-name@trailaerospace.com

rationale: |
  Reliable power delivery is fundamental to autonomous flight control. Voltage sags, spikes,
  or dropouts can cause processor resets, sensor errors, or uncontrolled flight behavior,
  compromising mission success and safety. Temperature and altitude variations are inherent
  to UAV operations and must not degrade power regulation.

acceptance_criteria: |
  - System demonstrates stable operation across full temperature and altitude ranges
  - No processor resets or brownout events during 1-hour continuous flight test
  - Voltage regulation maintained within specification across full battery state-of-charge
  - System survives rapid thermal transients (ground to flight temperature changes)

related_requirements: []
```

## Tips for Better Requirements

1. **Start with the mission**:
   - What is the UAV trying to accomplish?
   - What are the environmental constraints?
   - What could go wrong if this doesn't work?

2. **Be specific about conditions**:
   - Temperature range? ✓ (not "extreme temperatures")
   - Altitude range? ✓ (not "high altitude")
   - Duration? ✓ (not "long flight")
   - Load variations? ✓

3. **Explain the rationale**:
   - Why does this matter for the mission?
   - What are the consequences of failure?
   - What trade-offs did we make?

4. **Make acceptance criteria measurable**:
   - "Stable operation" → "No processor resets for 1-hour continuous flight"
   - "Reliable power" → "Output within ±5% across temperature range"

5. **Don't specify HOW**:
   - L0 requirement: "Shall provide regulated 5V" ✓
   - Not L0: "Shall use a TPS5130 regulator" ✗ (that's L2)

## Iterative Refinement

After Claude generates the requirement:

1. **Read through it**: Does it capture the mission need?
2. **Adjust acceptance criteria**: Make them objective and testable
3. **Review with team**: Do they agree with the requirement?
4. **Refine rationale**: Will future engineers understand why this matters?
5. **Save and version**: Add to `L0/` directory with descriptive filename

## Next Steps

After writing L0 requirements:

1. Use the **L1 Decomposition Prompt Kit** to break each L0 into system-level requirements
2. For each L1, use **L2 Specification Prompt Kit** to detail design specs
3. Run traceability validator to ensure complete hierarchy
4. Plan verification tests for each L2 requirement

---

**Need help?** See `../../ai/instruction_sheet.md` for detailed context on FCH, domain terminology, and best practices.
