# Event Patterns

## Preferred order

1. find a stable event hook
2. choose fail-open or fail-closed
3. validate state
4. send notice if needed
5. write side effects
6. return block decision

## Good control-hook fits

- chat cooldown
- captcha enforcement
- restricted teleport
- job-only areas
- attendance restrictions
- item use restrictions

## Good post-action fits

- kill counters
- milestone rewards
- audit logging
- event scoreboards
- unique DPS tracking

## Safer system blocks

- `API_CreateCounter`
- `API_BroadcastAdvancedTimer`
- `API_SpawnObjectByKey`
- `API_RemoveObjectByKey`
- `API_RemoveAllSpawnedPets`

## Avoid unless necessary

- main-thread Vanguard SQL
- packet interception without payload notes
- direct destructive item manipulation without slot checks
