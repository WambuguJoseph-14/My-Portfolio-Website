---
name: diagram-design
description: Guidance for designing clear, consistent diagrams (Mermaid, flowcharts, sequence, architecture). Use when asked to create, review, or improve diagrams in docs, issues, or code.
---

# Diagram Design

Use this skill when creating or improving diagrams (especially Mermaid in Markdown).

## Goals
- Prioritize clarity: reduce visual noise, make the story obvious in 10 seconds.
- Prefer a single “main path”; de-emphasize secondary flows with notes or lighter styles.
- Use consistent labels: short nouns/verbs, consistent casing, no ambiguous abbreviations.

## Choosing a diagram type
- **Flowchart (`flowchart`)**: decisions, steps, branching logic.
- **Sequence (`sequenceDiagram`)**: request/response and message order between actors/systems.
- **Architecture/blocks (`flowchart` with subgraphs)**: components and boundaries.
- **State (`stateDiagram-v2`)**: lifecycle/state transitions.
- **ER (`erDiagram`)**: data relationships.

## Mermaid best practices
- Start with direction: `flowchart LR` for pipelines, `flowchart TD` for hierarchies.
- Use subgraphs for boundaries (e.g., `Client`, `API`, `DB`).
- Keep node IDs stable and labels quoted if they contain spaces/punctuation.
- Prefer explicit edge labels for conditions: `-- yes -->`, `-- no -->`.
- Avoid huge diagrams in one file; split into multiple focused diagrams.

## Styling (lightweight)
- Use classes sparingly (1–3 classes). Example pattern:
  - `classDef primary fill:#1f6feb,stroke:#0d419d,color:#fff;`
  - `classDef warn fill:#fde68a,stroke:#b45309,color:#111;`
- Highlight only the critical path; don’t color everything.

## Review checklist (use when editing an existing diagram)
- Can a new reader identify the entry point and end state?
- Are decision nodes phrased as questions?
- Are arrows labeled where meaning is not obvious?
- Are there any orphan nodes or dead ends?
- Does the diagram match the current code/docs behavior?

## Output expectations
When producing diagrams:
- Provide a complete Mermaid block that renders as-is.
- Add a 1–3 sentence caption explaining what the diagram shows.
- If assumptions were made, list them briefly.
