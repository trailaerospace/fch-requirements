# Cross-Repository Collaboration Workflow

This document describes the workflow for collaboration between the **FCH Requirements Repository** (this repo) and **Implementation Repositories** (hardware design tools, firmware, test scripts).

## Repository Structure

### Side-by-Side Layout

```
workspace/
├── fch-requirements/              # Systems Engineering focus
│   ├── docs/requirements/         # YAML requirements (L0/L1/L2)
│   ├── docs/functions/           # YAML list of requirements (High Level/Low Level)
│   ├── docs/architecture/         # Context, ICDs, diagrams, ADRs
│   ├── docs/verification/         # Test specs, matrices (planned)
│   └── schemas/                   # Validation schemas (planned)
│
└── fch-hardware-design/           # Hardware design focus
    ├── schematics/                # KiCAD/Altium schematics
    ├── layouts/                   # PCB layouts
    ├── component_models/          # SPICE models, datasheets
    ├── analysis/                  # Thermal, signal integrity sims
    └── docs/                       # Design documentation
```

## Cross-Repository Linking

### From Requirements → Design

In L2 requirement entries, use the optional `implementation_refs` field (see `docs/requirements/templates/requirement.template.yaml`) to link to design artifacts:

```yaml
id: L2-FCH-PWR-0015
title: Primary 5V regulation
statement: The primary 5V output shall maintain ±5% under 100mA load step.
implementation_refs:
  - type: schematic
    repo: fch-hardware-design
    path: schematics/power_supply_v2.1.kicad_sch
    section: Sheet 2 - Main Regulator
  - type: layout
    repo: fch-hardware-design
    path: layouts/fcb_main_v2.1.kicad_pcb
    region: Area U15-R42-R43
  - type: component_datasheet
    repo: fch-hardware-design
    path: component_models/TPS5130_v2.1_datasheet.pdf
  - type: simulation
    repo: fch-hardware-design
    path: analysis/psu_load_transient_v2.1.cir
test_refs:
  - fch-hardware-design/test_procedures/psu_regulation_test.md
```

**Guidelines**:
- Use relative paths from implementation repo root
- Include section/page references for multi-page docs
- Reference both design source (schematic) and computed output (simulation, layout)
- Update during design reviews when artifacts change

### From Design → Requirements

In design documentation (schematics, component datasheets, test procedures), reference requirement IDs:

**In KiCAD schematic labels or comments**:
```
U15: TPS5130 Regulator
   Implements: L2-FCH-PWR-0015, L2-FCH-PWR-0016
   Input: 12V from J1 (L2-FCH-PWR-0001)
   Output: 5V ±5% (see L2-FCH-PWR-0015 acceptance criteria)
   Protection: Soft-start (L2-FCH-PWR-0018)
```

**In test procedures**:
```markdown
# PSU Regulation Load Transient Test

**Verifies**: 
- L2-FCH-PWR-0015: Primary 5V regulation
- L2-FCH-PWR-0017: Load transient response

**Setup**:
1. Connect 12V ±10% input (source per L2-FCH-PWR-0001)
2. Load: 100mA electronic load with 10mA/µs step
3. Measure: 5V output voltage, capture on oscilloscope

**Acceptance Criteria** (from L2-FCH-PWR-0015):
- Voltage deviation <±5% (target 4.75V–5.25V)
- Recovery time <500µs

**Results**:
✓ PASS: Peak deviation 4.9V, recovery 320µs
```

**Guidelines**:
- Include requirement ID in comments near implementing components
- Reference full requirement ID (e.g., `L2-FCH-PWR-0015`)
- Update when component or value changes
- One requirement ID per component (or one per significant modification)

## Workflow Scenarios

### Scenario 1: Requirements-Driven Design

**Step 1: Requirement Authoring** (Systems Engineering)
1. Write L0 requirement (mission need)
2. Decompose to L1 (subsystem allocation)
3. Decompose to L2 (design-level spec)
4. Check traceability (`parent_ids`) by review; `tools/generate_traceability.py` is planned
5. Create PR with requirement YAML

**Step 2: Design Review** (Shared)
6. Hardware designer reviews L2 requirement and acceptance criteria
7. Flags ambiguities or over-specification in comments
8. Suggests test method if not obvious
9. Approves requirement merge

**Step 3: Implementation** (Hardware Design)
10. Create schematic symbols, PCB footprints for specified components
11. Add requirement IDs to schematic labels and silk screen
12. Verify component datasheets match requirement specs
13. Create test procedure that maps to acceptance criteria

**Step 4: Backlink** (Hardware Design + Systems Engineering)
14. Hardware team updates requirements repo: `implementation_refs` → schematic/layout paths
15. Test team updates requirements repo: `test_refs` → test procedure identifiers
16. Regenerate traceability matrix

**Step 5: Verification** (Test Team)
17. Run test procedures in lab or simulation
18. Log test results (date, result) and any deviations in the requirement's `notes`
19. Raise a change request if a requirement cannot be met

### Scenario 2: Design Feedback Loop

**When hardware designer discovers requirement issue**:

1. **Designer identifies issue**: 
   - Requirement is ambiguous
   - Specified component is unavailable
   - Specified tolerance is too tight to achieve reliably
   
2. **Create change request** by copying `docs/requirements/templates/change_request.template.md`:
   ```markdown
   ---
   id: CR-2024-0001
   status: proposed # proposed | approved | rejected
   requester: hardware-design-team
   created_on: 2024-01-15
   impacted_requirements:
     - L2-FCH-PWR-0015
   change_type: update # add | update | retire
   summary: TPS5130 regulator spec requires clarification
   ---

   ## Background
   The requirement specifies ±5% regulation under 100mA load step.
   TPS5130 datasheet (page 3) shows ±7% typical. Need to clarify:
   - Is ±5% hard requirement or target?
   - Should we upgrade to TPS7130 (better spec)?
   - Or is ±7% acceptable for this application?

   ## Proposed change
   Change requirement to: "5V output shall maintain ±7% under 100mA load step
   when using TPS5130 regulator. For applications requiring <±5%, upgrade to
   TPS7130-25mA or equivalent."

   ## Impact analysis
   - Upstream (parents): L1-FCH-PWR-0001
   - Downstream (children): none
   - Verification impact: load transient test limits change
   - Risks and mitigations: implementation in progress; small change to component selection/cost

   ## Decision
   TBD
   ```

3. **Systems Engineering reviews**:
   - Understands design constraint
   - Approves change, rejects it, or proposes alternative
   
4. **If approved**: 
   - Update requirement YAML with rationale for change
   - Update the change request `status` to `approved` and the requirement's `modified_on`
   - Notify designer; design proceeds with updated requirement

### Scenario 3: Test-Driven Verification

**When creating verification procedures**:

1. **Test engineer reviews** requirement L2:
   - Understands acceptance criteria
   - Identifies measurement method (electrical test, simulation, visual inspection)
   
2. **Creates test procedure** in `fch-hardware-design/test_procedures/`:
   ```markdown
   # Test: PSU Output Regulation
   
   **Requirement**: L2-FCH-PWR-0015
   **Acceptance**: 5V ±5% under 100mA load step
   
   **Procedure**:
   [detailed steps...]
   
   **Expected Results**:
   [acceptance criteria restated...]
   ```

3. **Updates requirements repo**:
   - On requirement `L2-FCH-PWR-0015` (in its L2 `.yaml` file), adds `test_refs`:
   ```yaml
   test_refs:
     - fch-hardware-design/test_procedures/psu_regulation_test.md
   notes:
     - "Verified by test, PASS (2024-01-20)"
   ```

4. **Runs test** (lab, simulation, design review)
5. **Logs results** in the requirement's `notes`; a requirement with passing `test_refs` counts as verified

### Scenario 4: Release Synchronization

**Before cutting a hardware release**:

1. **Freeze requirements baseline** (Systems Engineering):
   ```bash
   cd fch-requirements
   git tag -a v1.0.0-requirements -m "FCH Requirements v1.0.0 - locked for release"
   ```

2. **Update implementation_refs** to point to release versions:
   - If design repo is also versioned, pin commits/tags
   - Ensure all `implementation_refs` point to v1.0.0 artifacts

3. **Regenerate verification matrix** (once the planned traceability tool exists):
   ```bash
   python tools/generate_traceability.py --output docs/verification/matrices/v1.0.0_traceability.md
   ```

4. **Hardware design team tags release**:
   ```bash
   cd fch-hardware-design
   git tag -a v1.0.0 -m "FCH Hardware v1.0.0 - implements fch-requirements v1.0.0"
   ```

5. **Release notes** document:
   - Which requirements version satisfied
   - Which design version implements them
   - Any deviations or waivers
   - Test results summary

## Synchronization Points

### Daily / Per Sprint
- Designers pull latest requirements before starting new features
- Systems engineers review design PRs for requirement traceability
- Update `implementation_refs` when design artifacts change
- Flag design issues via change request process

### Sprint End / Weekly
- Regenerate traceability matrix
- Review coverage gaps (requirements without implementation, implementations without requirements)
- Update test status for newly verified requirements
- Sync team on change requests

### Release / Major Milestone
- Freeze requirements baseline
- Verify all `approved` requirements have `implementation_refs` (L2) or waivers
- Verify all implemented requirements have passing `test_refs` or test plans
- Tag both repos with synchronized version
- Generate release verification report

## Tools and Scripts

### Traceability Matrix Generation (planned)

The scripts in this section are planned and not yet in the repository.

```bash
cd fch-requirements
python tools/generate_traceability.py \
  --output docs/verification/matrices/traceability.md \
  --include-status approved \
  --show-coverage
```

**Output**: Markdown table with columns:
- Requirement ID
- Title
- L0 Parent (if applicable)
- Status
- Implementation paths (from `implementation_refs`)
- Test procedures (from `test_refs`)
- Coverage: ✓ (passing `test_refs`), ◐ (`implementation_refs` only), ✗ (neither)

### Cross-Repository Validation (Future)
```bash
python tools/validate_cross_repo.py \
  --req-repo . \
  --design-repo ../fch-hardware-design \
  --check-paths \
  --check-ids
```

Validates:
- All `implementation_refs` paths exist in design repo
- All design artifacts mention valid requirement IDs
- No orphaned requirements or implementations

### Requirement Change Validation (planned)
```bash
python tools/validate_change_requests.py --status proposed
```

Lists all pending change requests and suggests next actions.

## Best Practices

### For Systems Engineering

✅ **Write clear L2 specs**:
- Specify "what" not "how"
- Include acceptance criteria enabling objective verification
- Link to existing component datasheets when specifying exact parts
- Explain the "why" (thermal/power/EMI budget trade-offs)

✅ **Maintain traceability**:
- Ensure every L2 has an L1 parent, every L1 has an L0 parent
- Keep `parent_ids` and `dependencies` updated as specs evolve
- Regenerate traceability matrix monthly

✅ **Collaborate on design decisions**:
- Review designer feedback on feasibility
- Approve or negotiate change requests promptly
- Understand design constraints and trade-offs

❌ **Don't over-specify**:
- Avoid mandating exact vendor/part numbers unless critical
- Avoid specifying design implementation in L2 (that's designer's job)
- Don't create requirements that can't be verified

### For Hardware Design Team

✅ **Link artifacts to requirements**:
- Add requirement IDs to schematic labels near implementing components
- Reference requirement IDs in test procedures
- Update `implementation_refs` when design changes

✅ **Communicate design constraints**:
- Use change request process for unachievable specs
- Provide datasheet evidence when disputing requirement feasibility
- Suggest alternatives when standard component isn't available

✅ **Enable verification**:
- Create test procedures that directly measure acceptance criteria
- Include measurement points in schematic/layout for probe access
- Document any test deviations (e.g., "Measured at 85°C due to lab limit")

❌ **Don't bypass requirements**:
- Avoid using different components without formal change request
- Don't modify schematic without updating requirement traceability
- Don't skip verification without formal waiver

### For Both Teams

✅ **Communicate proactively**:
- Flag issues early (design feasibility, test limitations)
- Use change request process for formal changes
- Weekly sync on blocking issues

✅ **Keep versions aligned**:
- Use synchronized version tags (both repos tagged `v1.0.0`)
- Document version mapping in release notes
- Pin `implementation_refs` commits to release versions

✅ **Review for quality**:
- Requirement review: measurable? traceable? verifiable?
- Design review: does it satisfy all linked requirements?
- Test review: does procedure objectively verify acceptance?

## Communication Channels

| Topic | Channel | Owners |
|-------|---------|--------|
| New requirement discussion | GitHub Discussions (requirements repo) | Systems Engineering |
| Design feasibility issue | Change request (from `docs/requirements/templates/change_request.template.md`) submitted with the PR | Designer + Systems Engineer |
| Test failure or deviation | GitHub Issue (requirements repo, label: `verification`) | Test Engineer + Designer |
| Design artifact update | PR comment in design repo (mention `fch-requirements`) | Designer |
| Release coordination | Project board (track both repos) | Release Manager |
| Cross-team process improvement | Meeting notes in `docs/meta/` (to be created) | Leadership |

## Example: Complete Workflow Trace

**Day 1: Requirement Authoring**
1. Systems engineer writes L2-FCH-PWR-0015 (5V regulation spec)
2. Creates PR in requirements repo
3. Hardware designer reviews, asks for clarification on load transient spec
4. Systems engineer updates acceptance criteria: "recovery <500µs"
5. Merge approved

**Day 2: Design Phase**
6. Hardware designer selects TPS5130 regulator (matches L2 spec)
7. Adds "Implements L2-FCH-PWR-0015" to schematic label near U15
8. Creates draft layout, routes power delivery traces
9. Updates requirements repo `implementation_refs` → schematic file path

**Day 3: Simulation**
10. Designer runs SPICE transient simulation of load step
11. Checks: output peaks at 4.95V, recovers in 380µs ✓ (meets <±5%, <500µs)
12. Updates requirements repo `test_refs` → simulation file path, notes "SIMULATED, waiting for lab verification"

**Day 7: Lab Test**
13. Test engineer builds prototype, runs load transient test per procedure
14. Oscilloscope capture: peaks at 4.92V, recovers in 420µs ✓
15. Updates requirement YAML: adds the procedure to `test_refs` and the test date and result to `notes`
16. Requirement now shows in traceability matrix as ✓ (verified)

**Week 2: Release**
17. All L0 → L1 → L2 traceability verified
18. All L2 requirements have passing `test_refs` or documented waivers
19. Both repos tagged `v1.0.0`
20. Release notes document FCH v1.0.0 satisfies fch-requirements v1.0.0

---

## Quick Reference

| Task | Command | Location |
|------|---------|----------|
| View traceability | Open `docs/verification/matrices/traceability.md` (generated by the planned tool) | requirements |
| Write new requirement | Use template in `docs/requirements/templates/` | requirements |
| Propose requirement change | Copy `docs/requirements/templates/change_request.template.md` | requirements |
| Find tests for requirement | Grep `test_refs` in requirement YAML | requirements |
| Find requirements for component | Grep requirement ID in schematic comments | design |

---

**Last Updated**: 2024-01-20  
**Version**: 1.0  
**Maintained by**: Trail Aerospace Systems Engineering & Hardware Design
