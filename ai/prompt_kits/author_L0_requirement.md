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

Use the structure in docs/requirements/templates/requirement.template.yaml, as one list entry
(starting with "- id:") to append to docs/requirements/L0/L0-FCH-SYSTEM.yaml:

- id: L0-FCH-<TOPIC>-NNNN
  version: 0.1.0
  status: proposed
  priority: [Must | Should | Could]
  tier: L0
  title: [One-line mission objective]
  domain: FCH
  topic: [e.g. OPS, PWR, CRT]
  rationale: [Why is this requirement important for the mission?]
  statement: >-
    [High-level mission requirement. Focus on WHAT the system must do, not HOW.
     Include measurable objectives where possible.]
  acceptance_criteria:
    - Given ..., when ..., then ... (measurable)
  verify_method: [Test | Analysis | Inspection | Demonstration]
  parent_ids: []
  interfaces: []
  constraints: []
  assumptions: []
  dependencies: []
  test_refs: []
  owner: [My name/email]
  created_on: "YYYY-MM-DD"
  modified_on: "YYYY-MM-DD"
  notes: []
  tags: []

Provide the complete YAML entry ready to append to the L0 file.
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
- id: L0-FCH-PWR-0001
  version: 0.1.0
  status: proposed
  priority: Must
  tier: L0
  title: Power subsystem provides reliable energy for autonomous flight operations
  domain: FCH
  topic: PWR
  rationale: >-
    Reliable power delivery is fundamental to autonomous flight control. Voltage sags, spikes,
    or dropouts can cause processor resets, sensor errors, or uncontrolled flight behavior,
    compromising mission success and safety.
  statement: >-
    The Flight Control Hardware power subsystem shall provide regulated power to all onboard
    systems across the full operating environment (sea level to 10,000 feet altitude, -20°C to
    +60°C ambient temperature, 11-14V battery input) throughout a 1-2 hour continuous flight.
  acceptance_criteria:
    - Given the full temperature and altitude range, when the system is operated for 1 hour
      continuously, then no processor resets or brownout events occur.
    - Given any battery state of charge between 11 V and 14 V, when the system is operated,
      then voltage regulation stays within specification.
  verify_method: Test
  parent_ids: []
  interfaces: []
  constraints: []
  assumptions: []
  dependencies: []
  test_refs: []
  owner: your-name@trailaerospace.com
  created_on: "2026-01-01"
  modified_on: "2026-01-01"
  notes: []
  tags: [power]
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
5. **Save and version**: Append the entry to `docs/requirements/L0/L0-FCH-SYSTEM.yaml` (always use the `.yaml` extension)

## Next Steps

After writing L0 requirements:

1. Use the L0 → L1 kit (`decompose_L0_to_L1.md`) to break each L0 into system-level requirements
2. Detail each L1 into L2 design specs (an L1 → L2 prompt kit is not yet available)
3. Check the hierarchy (`parent_ids`) by review; a traceability validator is planned
4. Plan verification tests for each L2 requirement

---

**Need help?** See `../instruction_sheet.md` for detailed context on FCH, domain terminology, and best practices.
