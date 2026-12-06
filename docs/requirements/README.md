# FCH Requirements — Writing Guide

This directory contains hardware requirements for Flight Control Hardware (FCH) organized by decomposition level.

## Directory Structure

```
L0/                    # Mission/Product-level requirements
  fch_operational_environment.yml    # Top-level mission objectives

L1/                    # System-level requirements
  power_subsystem.yml               # Power distribution strategy
  thermal_management.yml            # Thermal design principles
  structural_integrity.yml          # Mechanical robustness
  electrical_interfaces.yml         # Signal and power connectors
  board_design.yml                  # PCB implementation approach

L2/                    # Hardware design-level requirements
  power_supply_5v.yml              # Specific regulator and circuit
  thermal_design.yml               # Thermal path and heatsinking
  component_mounting.yml           # Mechanical assembly details
  signal_integrity.yml             # Trace routing and impedance
  ...

templates/             # Template files for creating new requirements
  L0_template.yml      # Mission-level requirement template
  L1_template.yml      # System-level requirement template
  L2_template.yml      # Design-level requirement template

backlog/               # Proposed requirements, questions, future work
glossary.md            # Domain terminology definitions
taxonomy.md            # Classification scheme for requirements

changes/               # Change requests and requirement modifications
  change_request_template.yml
```

## Writing Conventions

### Requirement IDs

Format: `{Level}-{Domain}-{Subsystem}-{Sequence}`

- **Level**: `L0` (product), `L1` (system), `L2` (design)
- **Domain**: `FCH` (Flight Control Hardware)
- **Subsystem**: 
  - `OPS` - Operational/Mission requirements
  - `PWR` - Power Supply subsystem
  - `THM` - Thermal Management
  - `STR` - Structural/Mechanical
  - `ELM` - Electrical (signals, impedance, EMI)
  - `BRD` - Board (PCB design, layout)
  - `INT` - Interfaces (connectors, protocols)
- **Sequence**: 4-digit zero-padded (0001, 0002, etc.)

**Example**: `L2-FCH-PWR-0010` = Level 2, FCH, Power Supply subsystem, requirement 10

### Requirement Content

Each requirement YAML must include:
- **id**: Unique identifier
- **title**: One-line summary
- **statement**: Full requirement text
- **priority**: HIGH, MEDIUM, LOW
- **status**: DRAFT, APPROVED, IMPLEMENTED, VERIFIED, DEPRECATED
- **owner**: Email of responsible engineer
- **rationale**: Why this requirement exists
- **acceptance_criteria**: Measurable criteria for verification
- **related_requirements**: Traceability links
- **change_history**: Version tracking

Additional fields for L1/L2:
- **parent_requirement**: Link to parent in hierarchy
- **implementation_refs**: Pointers to design artifacts (schematics, layouts, datasheets)
- **test_refs**: Verification test procedures
- **verification_method**: TEST, ANALYSIS, INSPECTION, DESIGN_REVIEW

### Writing Tips

✅ **DO**:
- Write in active voice: "The system shall provide..." (not "It is required that...")
- Be specific and measurable: "5V ±5%" (not "stable voltage")
- Include acceptance criteria: How will we know it's satisfied?
- Link to parent requirements: Every L2 should trace to L1 and L0
- Explain the "why": Rationale section is critical for future design decisions
- Use design artifact references: Point to schematics, layouts, datasheets

❌ **DON'T**:
- Combine multiple requirements: "Provide 5V and 3.3V" should be two requirements
- Over-specify implementation: Let designers choose HOW
- Use vague terms: "adequate," "robust," "sufficient" are unmeasurable
- Create circular dependencies: Clear hierarchy prevents confusion
- Orphan requirements: Every requirement must link to a parent

## Verification Workflow

1. **Authoring Phase**: Draft L0/L1/L2 requirements using templates
2. **Review Phase**: Team reviews for clarity, measurability, traceability
3. **Approval Phase**: Owner approves; requirement status changes to APPROVED
4. **Implementation Phase**: Design team implements per requirement spec
5. **Verification Phase**: Testing or analysis confirms acceptance criteria met
6. **Closure Phase**: Update status to VERIFIED, log test results

## Using Templates

For each new requirement:

1. Copy the appropriate template (`L0_template.yml`, `L1_template.yml`, or `L2_template.yml`)
2. Update the `id` with next sequence number in your subsystem
3. Fill in all required fields
4. Submit as PR for review
5. Address review comments
6. Merge when approved

**Example**:
```bash
cp templates/L2_template.yml L2/power_supply_3v3.yml
# Edit power_supply_3v3.yml with your content
# Submit PR, get review, merge
```

## Traceability

Always establish clear parent-child relationships:

- **L0 → L1**: Product requirement decomposes to system-level responsibility
- **L1 → L2**: System requirement decomposes to design specification
- **L2 → Design**: Design specification traces to implementation artifacts
- **L2 → Verification**: Design spec traces to test procedures

Run the traceability validator to find gaps:
```bash
python ../../../tools/generate_traceability.py
```

This will identify:
- Orphaned requirements (no parent)
- Unimplemented requirements (L1/L2 without design artifacts)
- Unverified requirements (no test procedures)

## Change Management

For requirement changes after approval:

1. Create a change request in `changes/` directory
2. Use `change_request_template.yml` as your starting point
3. Document: issue, proposed change, impact, evidence
4. Submit PR, get review and approval
5. Update requirement YAML and change_history field
6. Update status (if status changes) and implementation_refs (if details change)

## Getting Started

**For your first requirements**:

1. Start with L0: What is the mission/product objective?
2. Decompose to L1: What subsystems implement this?
3. Detail L2 specs: What components and design decisions?
4. Verify traceability: Every L2 traces back to L0
5. Plan verification: How will each requirement be tested?

**Example flow**:
- L0: "FCH shall operate in UAV environments -20 to +60°C"
- L1: "Power subsystem shall provide regulated 5V within ±5% across temperature range"
- L2: "Primary 5V regulator shall be TPS5130 with ±5% regulation under 100mA to 2A load"
- Verification: "Load transient test measures voltage regulation at temperature extremes"

## Resources

- **Instruction Sheet**: See `../../ai/instruction_sheet.md` for detailed domain context
- **Prompt Kits**: See `../../ai/prompt_kits/` for AI-assisted requirement writing
- **Example Requirements**: Review existing L0/L1/L2 files in this directory
- **Collaboration Guide**: See `../../COLLABORATION.md` for cross-team workflows

---

**Questions?** Create an issue in the GitHub repository or contact systems-engineering@trailaerospace.com
