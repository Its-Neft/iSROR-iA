# Skills Registry

This repository treats `skills/` as the canonical ISROR skill system.

## Main entry

- `skills/isror-command-center`

Start there unless the task already clearly belongs to a narrower domain.

## Core orchestration skills

- `skills/isror-command-center`
- `skills/isror-master-agent`
- `skills/isror-system-discovery`
- `skills/isror-tool-generator`

## Domain skills

- `skills/isror-database-explorer`
- `skills/isror-vanguard-engineering`
- `skills/isror-quest-event-intelligence`

## Reference skills

- `skills/jmxpack-format-reference`
- `skills/joymax-file-format-reference`
- `skills/silkroad-packet-reference`
- `skills/silkroad-script-ui-reference`
- `skills/silkroad-security-reference`

## Supplementary references

Recovered on 2026-12-07 from local installs that were never pushed. They overlap partly with the reference skills above; prefer the `*-reference` skill when both apply.

- `skills/silkroad-protocol-reference` (packet and opcode tables)
- `skills/silkroad-packet-protocol`
- `skills/silkroad-security`
- `skills/silkroad-enum-reference`
- `skills/silkroad-game-formats`
- `skills/silkroad-game-structures`
- `skills/silkroad-dev-tools`
- `skills/pk2-parser-expert`

## Archive

- `skills/isror-ai-system`

Keep this only as a legacy framework map and migration source. Do not use it as the default entry point for new work.

## Usage rule

1. Start with `isror-command-center`.
2. Route into one focused skill once the domain is clear.
3. Use `isror-master-agent` only for cross-domain investigations.
4. Use `isror-ai-system` only when mining or migrating legacy material.
