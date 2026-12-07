# Flight Control Hardware — Requirements and AI Workflow

This repository manages product requirements for Flight Control Hardware (FCH) for electronic board development, with emphasis on hardware specifications and rigorous traceability from L0 (product/mission) down to L2 (hardware design-level).

## Highlights

- Clear requirements structure: L0 → L1 → L2
- Single-source-of-truth YAML requirements, one file per level, following `docs/requirements/templates/requirement.template.yaml`
- Function decomposition (`docs/high_level_functions.yaml`, `docs/low_level_functions.yaml`) and Architecture Decision Records (`docs/architecture/adr/`)
- AI instruction sheet and prompt kits to prevent context drift
- Templates for requirements and change requests
- Planned (not yet in the repository): JSON Schema validation and a Python traceability tool

## Quick Start

- Add requirements to the single YAML file of their level in `docs/requirements/L{0,1,2}/` (L0: `L0-FCH-SYSTEM.yaml`)
- Use the AI prompt kits in `ai/prompt_kits/` to draft and decompose requirements consistently
- Record architecture decisions as ADRs in `docs/architecture/adr/`
- Planned: a traceability tool (`tools/generate_traceability.py`) to validate links and build matrices into `docs/verification/matrices/`

## Repository Layout

```
├── COLLABORATION.md          # Cross-repository workflow (requirements ↔ design)
├── docs/
│   ├── requirements/
│   │   ├── L0/               # Mission/product-level requirements (L0-FCH-SYSTEM.yaml)
│   │   ├── L1/               # System-level requirements
│   │   ├── L2/               # Hardware design-level requirements
│   │   └── templates/        # Requirement and change request templates
│   ├── functions/
│   │   ├── high_level_functions.yaml   # HLF decomposition
│   │   ├── low_level_functions.yaml    # LLF decomposition
│   ├── architecture/         # context.md, icd/, diagrams/, adr/
│   └── reference_information/  # Regulations, standards and vendor data (indexed in reference_information.md)
└── ai/                       # Instruction sheet and prompt kits
    ├── instruction_sheet.md
    └── prompt_kits/
```

Planned, not yet created: `docs/requirements/glossary.md`, `docs/requirements/taxonomy.md`, `docs/verification/`, `schemas/` (JSON Schema) and `tools/` (traceability and validation scripts).

## Key Concepts

### L0 Requirements (Product/Mission Level)
Top-level mission objectives and constraints. Example: "The FCH shall operate at temperatures from -40°C to +85°C"

### L1 Requirements (System Level)
How the system satisfies L0. Example: "The power supply subsystem shall provide regulated 5V ±5% output"

### L2 Requirements (Hardware Design Level)
Detailed hardware specifications. Example: "Component U1 (voltage regulator) shall be a TPS78 with ≤5% output ripple"

## Implementation Workflow

See `COLLABORATION.md` for the detailed workflow on:
- Cross-repository collaboration with implementation teams
- Requirement traceability matrix generation
- Verification and testing workflows
- Release synchronization

## AI and Prompt Kits

See `ai/instruction_sheet.md` for:
- System context for Claude and other AI assistants
- Domain-specific terminology and conventions
- Quality standards for requirements

Use `ai/prompt_kits/` for:
- Authoring new L0 requirements (`author_L0_requirement.md`)
- Decomposing L0 requirements into L1 (`decompose_L0_to_L1.md`)

Change requests use `docs/requirements/templates/change_request.template.md`.

## Prerequisites

- Python 3.9+ (or Trail Aerospace standard)
- Git

## Formatting

This repository uses **Prettier** to enforce consistent YAML formatting.

**VS Code Setup (Recommended)**:
1. Install the [Prettier - Code formatter](https://marketplace.visualstudio.com/items?itemName=esbenp.prettier-vscode) extension
2. The repository includes `.vscode/settings.json` which automatically configures Prettier to format YAML files on save

## Contributing

1. Add requirements to the YAML file of their level in `docs/requirements/L{0,1,2}/`
2. Check traceability (`parent_ids`, `dependencies`) by review until the planned `tools/generate_traceability.py` exists
3. Submit PR with requirement changes
4. Update traceability after approval

---

**Repository**: https://github.com/trailaerospace/fch-requirements  
**Organization**: Trail Aerospace  
**Maintained by**: Systems Engineering Team
