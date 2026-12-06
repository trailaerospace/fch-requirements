# FCH Requirements — AI Instruction Sheet

This document provides context and instructions for Claude and other AI assistants working with Flight Control Hardware requirements.

## System Context

**Product**: Flight Control Hardware (FCH)  
**Domain**: Electronic board development for aerospace applications  
**Organization**: Trail Aerospace  
**Purpose**: Manage hardware requirements with rigorous traceability from mission-level (L0) through design-level (L2) specifications

## Requirement Levels

### L0 — Product / Mission Level
- **Who writes**: Product management, systems engineering
- **Purpose**: Capture mission objectives and top-level constraints
- **Scope**: End-to-end system behavior, environmental conditions, performance targets
- **Example**: "The FCH shall operate in ambient temperatures from -40°C to +85°C without performance degradation"
- **Style**: User-centric, business-focused, measurable

### L1 — System Level
- **Who writes**: Systems engineers, hardware architects
- **Purpose**: Decompose L0 into subsystem responsibilities
- **Scope**: Major subsystems (power, thermal, structural, etc.) and their interfaces
- **Example**: "The thermal management subsystem shall maintain FCH component temperatures below 95°C when operated at +85°C ambient"
- **Style**: Subsystem-focused, allocates requirements to major components

### L2 — Hardware Design Level
- **Who writes**: Hardware designers, engineers
- **Purpose**: Specify detailed design decisions and component selections
- **Scope**: Component datasheets, circuit design, layout constraints
- **Example**: "Capacitor C15 (thermal filter on supply rail) shall be a 47µF ceramic X7R rated 16V with ≤10% ESR at 1kHz"
- **Style**: Component-specific, traceable to design artifacts (schematics, layouts, BOMs)

## Requirement Structure

The authoritative structure is `docs/requirements/templates/requirement.template.yaml`. Copy it and fill in every field; do not invent a different layout.

Key fields (see the template for the complete list and allowed values):

```yaml
- id: L0-FCH-CRT-0001           # {Level}-{Domain}-{Topic}-{Seq}
  version: 0.1.0
  status: proposed              # proposed | approved | retired
  priority: Must                # Must | Should | Could
  tier: L0                      # L0 | L1 | L2
  title: Short, testable requirement title
  domain: FCH
  topic: CRT                    # optional subdomain/topic key
  rationale: Why this is needed
  statement: >-
    The ... shall ...
  acceptance_criteria:
    - Given ..., when ..., then ... (measurable)
  verify_method: Test           # Test | Analysis | Inspection | Demonstration
  parent_ids: []                # upstream requirement IDs (empty for L0)
  interfaces: []
  constraints: []               # regulations, standards, physical constraints
  assumptions: []
  dependencies: []              # other requirement IDs
  test_refs: []
  owner: team-or-person
  created_on: "YYYY-MM-DD"
  modified_on: "YYYY-MM-DD"
  notes: []
  tags: []
```

Each requirement level lives in a **single YAML file containing a list of requirement objects** (no `---` document separators), e.g. `docs/requirements/L0/L0-FCH-SYSTEM.yaml`.

## Naming Conventions

### Requirement IDs
- Format: `{Level}-{Domain}-{Subsystem}-{Sequence}`
- Level: `L0`, `L1`, `L2`
- Domain: `FCH` (Flight Control Hardware)
- Subsystem: `PSU` (Power Supply), `THM` (Thermal), `STR` (Structural), `ELM` (Electrical), `BRD` (Board)
- Sequence: 4-digit zero-padded number (0001, 0002, etc.)
- Example: `L2-FCH-PSU-0015` → "Level 2, Flight Control Hardware, Power Supply, requirement 15"

### File Names
- **Always use the `.yaml` extension for YAML files. Never use `.yml`.** This applies to every YAML file in this repository (requirements, templates and any other); existing files have been renamed accordingly.
- Requirement files: one file per level, named `{Level}-{Domain}-{Group}.yaml` (e.g. `L0-FCH-SYSTEM.yaml`), placed in `docs/requirements/{Level}/`
- Templates: `docs/requirements/templates/requirement.template.yaml` (requirements) and `docs/requirements/templates/change_request.template.md` (change requests, Markdown)
- Do not create one file per requirement or one file per topic for the same level unless asked

### Function Names
- Write function names in direct form: imperative verb followed by the object
- Use "Control Pitch", not "Pitch Control"; "Monitor Battery Health", not "Battery Health Monitoring"
- High-level functions use the "Provide <capability>" form
- Low-level function IDs: `LLF-HLF-XX-YY` (XX = parent HLF number, YY = sequence within parent)

## Domain Terminology

**Subsystems**:
- **PSU**: Power Supply Unit (voltage regulation, power distribution)
- **THM**: Thermal Management (heat dissipation, temperature control)
- **STR**: Structural (mechanical integrity, vibration resistance, shock protection)
- **ELM**: Electrical (signal integrity, EMI/EMC, grounding, shielding)
- **BRD**: Board (PCB design, layer stackup, trace routing, component placement)

**Verification Methods**:
- **TEST**: Bench testing or flight testing to measure performance
- **ANALYSIS**: Finite element analysis, thermal simulation, signal integrity simulation
- **INSPECTION**: Visual inspection, dimensional verification, continuity checking
- **DESIGN_REVIEW**: Review of design artifacts (schematics, layouts, BOMs)

**Requirement Status**:
- **DRAFT**: Requirement under development, not yet approved
- **APPROVED**: Reviewed and approved by domain owner, ready for implementation
- **IMPLEMENTED**: Reflected in design (schematic, layout, BOM)
- **VERIFIED**: Verification test/analysis completed and passes
- **DEPRECATED**: No longer applicable; replaced by newer requirement

## AI Responsibilities

When working with this repository, follow these guidelines:

### Writing Requirements
✅ **DO**:
- Use active voice ("The subsystem shall provide..." not "It is required that...")
- Be specific and measurable (avoid vague terms like "adequate," "sufficient," "robust")
- Include acceptance criteria that enable verification
- Link to implementation artifacts (schematics, datasheets) in `implementation_refs`
- Decompose L0/L1 into atomic, testable L2 requirements
- Cross-reference related requirements for traceability
- Explain the "why" in `rationale` section

❌ **DON'T**:
- Mix multiple requirements into one statement ("The FCH shall provide 5V and 3.3V outputs")
- Specify "how" instead of "what" (let designers choose implementation)
- Use ambiguous qualifiers ("may," "could," "hopefully," "should ideally")
- Create circular dependencies between requirements
- Orphan requirements without clear L0 or L1 ancestry
- Add temporary comments; use `implementation_notes` or change history

### Decomposing Requirements
When breaking down L0 → L1 → L2:
1. Identify the stakeholder need in L0
2. Allocate to subsystems in L1 (each subsystem gets clear responsibilities)
3. Detail design-level specifications in L2 (component selections, tolerances, test points)
4. Maintain traceability: each L2 must trace back to exactly one L1, each L1 to L0
5. Verify no L0 requirement is left without L2 coverage

### Reviewing Requirements
When Claude is asked to review a requirement:
1. Check completeness: title, statement, criteria, verification method, rationale
2. Verify measurability: Can acceptance be objectively determined?
3. Check traceability: Does it link to L0/L1 ancestors and L2 descendants?
4. Validate naming: Does ID follow convention? Is filename descriptive?
5. Assess decomposition: Are related L2 requirements grouped together?
6. Flag ambiguities: Mark undefined terms or concepts for domain owner clarification

### Generating Traceability Matrices
When running traceability tools, verify:
- All L0 have at least one L1 child
- All L1 have at least one L2 child
- All L2 have verification method defined
- No orphaned requirements without parent
- No circular dependencies
- ID sequences are gap-free within each subsystem

## Prompt Kit Usage

This repository includes prompt kits in `ai/prompt_kits/` for common tasks:
- **author_L0_requirement.md**: Template for writing new L0 requirements
- **decompose_L1_to_L2.md**: Guide for breaking down requirements to the next level
- Change requests use `docs/requirements/templates/change_request.template.md`

**Recommended Workflow**:
1. Load the relevant prompt kit
2. Provide context (parent requirement, subsystem domain, constraints)
3. Claude generates draft requirement using that kit's structure
4. Human reviews, refines, and approves
5. File is added to repo with proper naming and structure

## Architecture Decision Records (ADRs)

ADRs document major architectural decisions for the FCH project, including context, alternatives considered, and consequences. Use ADRs to capture design trade-offs and ensure decisions are traceable.

### ADR Structure

Each ADR follows the template `docs/architecture/adr/adr-template.md`:

- **Title**: `# ADR NNN: Title` - clear, specific decision (not broad topics)
- **Date**: `YYYY-MM-DD`
- **Status**: Proposed, Accepted, Superseded, or Rejected
- **Context**: Problem statement motivating the decision. Add `### Key Requirements` (L0/L1/L2 IDs) and `### Design Constraints` subsections where useful
- **Decision**: What is being decided and why
- **Consequences**: What becomes easier or more difficult. Add alternatives considered, related requirements and references as subsections when useful

### ADR Naming

Format: `adr-NNN-title-in-kebab-case.md`

Example: `adr-001-control-law-architecture.md`

ADRs live in `docs/architecture/adr/` (there is no ADR index file; the template is the only non-ADR file in the folder).

### When to Write an ADR

Create an ADR for:
- Major subsystem architecture decisions
- Technology or platform choices (hardware, software frameworks, protocols)
- Significant design trade-offs affecting multiple components
- System integration strategies
- Deployment or operational configurations

**Do not** create ADRs for:
- Individual requirement specifications (use L0/L1/L2 requirements instead)
- Bug fixes or minor implementation details
- Temporary workarounds or one-off decisions

### ADR Best Practices for AI Agents

✅ **DO**:
- Link ADRs to affected high-level functions (HLF) and low-level functions (LLF)
- Reference specific L0/L1/L2 requirements that motivated the decision
- Document 2-3 realistic alternatives with honest trade-off analysis
- Clearly state positive and negative consequences
- Include implementation considerations and migration path if replacing an older decision
- Use concrete examples where possible

❌ **DON'T**:
- Create ADRs for minor design choices without system-wide impact
- Omit alternatives or present only strawman options
- Leave consequences vague ("easier to maintain") without specifics
- Forget to link to requirements and related ADRs
- Write ADRs for decisions that belong in L2 requirements (component-level details)

### ADR Workflow

1. **Draft**: Create ADR in Proposed status during design exploration
2. **Discuss**: Share with architecture review team and stakeholders
3. **Revise**: Incorporate feedback and refine decision
4. **Decide**: Change status to Accepted or Rejected
5. **Implement**: Build according to accepted ADR
6. **Supersede**: Link to new ADR if decision changes later

### Mapping ADRs to Functions

Each ADR should identify which subsystem functions it affects:

```yaml
## Affected Functions

High-Level Functions:
  - HLF-001: Provide Stability & Control
  - HLF-002: Provide Navigation Solution

Low-Level Functions:
  - LLF-HLF-001-04: Control Throttle and Thrust
  - LLF-HLF-002-03: Fuse Navigation Sensor Data
```

## Common Pitfalls and How to Avoid

| Pitfall | Example | Fix |
|---------|---------|-----|
| Ambiguous requirement | "Output shall be stable" | "Output voltage shall vary <±5% under 100mA load step" |
| Over-specification | "Use TPS5130-25mA regulator" | "Output regulator shall provide 5V ±5% at 25mA min load" |
| Missing traceability | Orphaned L2 requirement | Link to parent L1 and grandparent L0 in `related_requirements` |
| Circular dependencies | L2-A requires L2-B, L2-B requires L2-A | Restructure to establish clear hierarchy |
| Unmeasurable criteria | "Acceptable performance" | "Efficiency >90% at 50% load, measured per IEC 60146-6" |
| Missing verification | Requirement with no `test_refs` or `verification_method` | Add acceptance criteria and choose TEST, ANALYSIS, INSPECTION, or REVIEW |
| ADR without context | "We use ADR as the architecture" | Explain the problem motivating the decision and why this solution was chosen over alternatives |
| ADR too broad | "Overall system architecture" | Focus on a specific decision; use multiple ADRs for different concerns |
| Stale ADR | ADR marked Accepted but implementation diverged | Update status to Superseded and reference newer ADR |

| Pitfall | Example | Fix |
|---------|---------|-----|
| Ambiguous requirement | "Output shall be stable" | "Output voltage shall vary <±5% under 100mA load step" |
| Over-specification | "Use TPS5130-25mA regulator" | "Output regulator shall provide 5V ±5% at 25mA min load" |
| Missing traceability | Orphaned L2 requirement | Link to parent L1 and grandparent L0 in `related_requirements` |
| Circular dependencies | L2-A requires L2-B, L2-B requires L2-A | Restructure to establish clear hierarchy |
| Unmeasurable criteria | "Acceptable performance" | "Efficiency >90% at 50% load, measured per IEC 60146-6" |
| Missing verification | Requirement with no `test_refs` or `verification_method` | Add acceptance criteria and choose TEST, ANALYSIS, INSPECTION, or REVIEW |

## Tips for Success

1. **Start from L0**: Always begin with product/mission requirements, then allocate downward
2. **Involve specialists**: Domain experts (thermal, power, EMI) should own their subsystem L1/L2
3. **Iterate early**: Draft requirements in YAML early; get feedback before finalizing
4. **Test traceability early**: Run validation script frequently to catch gaps
5. **Document decisions**: Use `rationale` and `implementation_notes` to explain engineering choices
6. **Keep artifacts linked**: Update `implementation_refs` and `test_refs` as design evolves
7. **Version requirements**: Tag releases; freeze requirements baseline before implementation

## Questions or Updates?

For questions about this instruction sheet or requirements workflow:
- Create a discussion in the GitHub repository
- Contact: systems-engineering@trailaerospace.com
- Review `docs/COLLABORATION.md` for detailed cross-team workflows

---

**Last Updated**: 2024-01-20  
**Version**: 1.0  
**Maintained by**: Trail Aerospace Systems Engineering
