# Architecture Decision Records (ADRs)

This directory contains Architecture Decision Records for the Flight Control Hardware (FCH) project.

## Overview

An ADR is a lightweight document that captures an important architectural decision made by the development team, along with:
- The context and problem being addressed
- The decision made and why
- Consequences (positive and negative) of the decision
- Alternatives considered and rejected

## ADR File Naming

ADRs are numbered sequentially: `adr-NNN-title-in-kebab-case.md`

Example: `adr-001-control-law-architecture.md`

## ADR Status Workflow

```
Proposed → Accepted → Superseded
   ↓                      ↑
   └──────→ Rejected ─────┘
```

- **Proposed**: Under discussion, decision not finalized
- **Accepted**: Decision has been made and approved
- **Superseded**: Replaced by a newer ADR (reference the new ADR)
- **Rejected**: Not chosen after evaluation

## Writing an ADR

1. **Copy the template**: Use `adr-template.md` as a starting point
2. **Choose the next number**: Increment from the highest existing ADR number
3. **Write concisely**: Keep context and decision to 1-2 pages when possible
4. **Link to requirements**: Always reference related L0/L1/L2 requirements
5. **Consider alternatives**: Document at least 2-3 options evaluated
6. **Capture consequences**: Be honest about trade-offs
7. **Date it**: Record the date of the decision
8. **Submit for review**: Create PR and request architecture review

## Related ADRs

Link to related ADRs when one decision builds on or supersedes another:

```markdown
**Relates to**: ADR-001: Control Law Architecture
**Supersedes**: ADR-002: Original Navigation Solution (use if replacing an existing ADR)
```

## Examples of Decisions Requiring ADRs

- Architecture for a major subsystem (control, navigation, power management)
- Technology choices (hardware platforms, software frameworks, communication protocols)
- Major design trade-offs (performance vs. reliability, cost vs. maintainability)
- System integration strategies
- Deployment and runtime configurations

## ADRs in This Repository

| ADR | Title | Status | Date |
|-----|-------|--------|------|
| [ADR-001](adr-001-control-system-architecture.md) | Control System Architecture | Proposed | YYYY-MM-DD |

## References

- [Architecture Decision Records (Nygard)](https://cognitect.com/blog/2011/11/15/documenting-architecture-decisions)
- [ADRs in Open Source Projects](https://github.com/joelparkerhenderson/architecture_decision_record)
- [Lightweight Architecture Decision Records](https://www.lihaoyi.com/post/ArchitectureDecisionRecords.html)

## Tips for Effective ADRs

1. **Be timely**: Write ADR soon after decision is made
2. **Be honest**: Include negative consequences and limitations
3. **Be concise**: Avoid lengthy explanations—1-3 pages is ideal
4. **Be complete**: Link to all related requirements and existing ADRs
5. **Be actionable**: Decision should be clear and implementable
6. **Be traceable**: Reference specific requirements and design artifacts

---

For questions about ADRs or the architecture documentation process, contact the systems engineering team.
