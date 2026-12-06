# FCH Requirements — Writing Guide

This directory contains hardware requirements for Flight Control Hardware (FCH) organized by decomposition level.

## Directory Structure

```
L0/                    # Product/system-level requirements
  L0-FCH-SYSTEM.yaml   # Single file with all L0 requirements (list of objects)

L1/                    # System-level requirements (one .yaml file per level/group)
L2/                    # Hardware design-level requirements (one .yaml file per level/group)

templates/             # Template files
  requirement.template.yaml   # Template for L0/L1/L2 requirements
  change_request.template.md  # Template for requirement change requests

glossary.md            # Domain terminology definitions
taxonomy.md            # Classification scheme for requirements
```

**File extension rule:** always use `.yaml`, never `.yml`.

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
  - `CRT` - Certification (regulatory technical requirements, e.g. CAR Standard 922)
- **Sequence**: 4-digit zero-padded (0001, 0002, etc.)

**Example**: `L2-FCH-PWR-0010` = Level 2, FCH, Power Supply subsystem, requirement 10

### Requirement Content

Each requirement follows `templates/requirement.template.yaml`. Key fields:
- **id**, **tier**, **title**, **domain** (and optional **topic**)
- **statement**: Full requirement text ("shall")
- **rationale**: Why this requirement exists
- **acceptance_criteria**: List of measurable Given/When/Then criteria
- **verify_method**: Test, Analysis, Inspection, Demonstration
- **priority**: Must, Should, Could
- **status**: proposed, approved, retired
- **parent_ids**: Upstream requirement IDs (empty for L0)
- **dependencies**, **constraints**, **assumptions**, **interfaces**, **test_refs**
- **owner**, **created_on**, **modified_on**, **notes**, **tags**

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

1. Copy the entry structure from `templates/requirement.template.yaml`
2. Append it to the single requirements file of its level (e.g. `L0/L0-FCH-SYSTEM.yaml`); entries form a YAML list with no `---` separators
3. Set the `id` to the next sequence number for its topic
4. Fill in all fields (Given/When/Then acceptance criteria, `verify_method`, `parent_ids`)
5. Submit as PR for review, address comments, merge when approved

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

1. Copy `templates/change_request.template.md` and fill it in (background, proposed change, impact analysis, decision)
2. Submit it with the pull request that changes the requirement, get review and approval
3. Update the requirement entry in its `.yaml` file (including `modified_on` and `notes`)
4. Update `status` (if status changes) and `test_refs` (if verification changes)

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
