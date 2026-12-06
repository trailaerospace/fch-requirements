# Flight Control Hardware — Requirements and AI Workflow

This repository manages product requirements for Flight Control Hardware (FCH) for electronic board development, with emphasis on hardware specifications and rigorous traceability from L0 (product/mission) down to L2 (hardware design-level).

## Highlights

- Clear requirements structure: L0 → L1 → L2
- Single-source-of-truth YAML requirements with a JSON Schema
- Traceability matrix generation and validation via Python
- AI instruction sheet and prompt kits to prevent context drift
- Templates for requirements, change requests, and test cases

## Quick Start

- Put L0/L1/L2 requirement YAMLs in `docs/requirements/L{0,1,2}/`
- Run the traceability tool to validate and build matrices into `docs/verification/matrices/`
- Use the AI prompt kits in `ai/prompt_kits/` to draft and decompose requirements consistently

## Repository Layout

```
├── docs/
│   ├── requirements/
│   │   ├── L0/           # Mission/product-level requirements
│   │   ├── L1/           # System-level requirements  
│   │   ├── L2/           # Hardware design-level requirements
│   │   ├── templates/    # Authoring templates
│   │   ├── backlog/      # Open questions and future items
│   │   ├── changes/      # Change requests and approvals
│   │   ├── glossary.md   # Domain terminology
│   │   └── taxonomy.md   # Requirement classification
│   ├── architecture/     # Context diagrams, block diagrams, ADRs
│   └── verification/     # Test plans, cases, and matrices
├── ai/                   # Instruction sheet and prompt kits
│   ├── instruction_sheet.md
│   └── prompt_kits/      # Domain-specific prompt templates
├── schemas/              # JSON Schema for requirement validation
└── tools/                # Scripts and automation (traceability, validation)
```

## Key Concepts

### L0 Requirements (Product/Mission Level)
Top-level mission objectives and constraints. Example: "The FCH shall operate at temperatures from -40°C to +85°C"

### L1 Requirements (System Level)
How the system satisfies L0. Example: "The power supply subsystem shall provide regulated 5V ±5% output"

### L2 Requirements (Hardware Design Level)
Detailed hardware specifications. Example: "Component U1 (voltage regulator) shall be a TPS78 with ≤5% output ripple"

## Implementation Workflow

See `docs/COLLABORATION.md` for the detailed workflow on:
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
- Authoring new requirements
- Decomposing requirements to lower levels
- Generating test cases
- Change request workflows

## Prerequisites

- Python 3.9+ (or Trail Aerospace standard)
- Git

## Formatting

This repository uses **Prettier** to enforce consistent YAML formatting.

**VS Code Setup (Recommended)**:
1. Install the [Prettier - Code formatter](https://marketplace.visualstudio.com/items?itemName=esbenp.prettier-vscode) extension
2. The repository includes `.vscode/settings.json` which automatically configures Prettier to format YAML files on save

## Contributing

1. Create requirements in `docs/requirements/L{0,1,2}/` as YAML files
2. Run validation: `python tools/scripts/generate_traceability.py`
3. Submit PR with requirement changes
4. Update traceability matrix after approval

---

**Repository**: https://github.com/trailaerospace/fch-requirements  
**Organization**: Trail Aerospace  
**Maintained by**: Systems Engineering Team
