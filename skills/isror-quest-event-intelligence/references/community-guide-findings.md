# Community Guide Findings

Useful external references that complement the local source and DB validation.

## Sources

- https://www.elitepvpers.com/forum/sro-pserver-guides-releases/4717865-re-release-how-create-your-own-quest.html
- https://srodevs.gitbook.io/docs/lua
- https://www.elitepvpers.com/forum/sro-pserver-guides-releases/5281737-inventory-quest-no-5-a.html

## Reliability rule

- local source and local DB are higher confidence than community guides
- community guides are still useful for patterns not yet covered by local examples
- mark community-only findings explicitly in handoffs

## What the quest creation guide adds

The ElitePvPers "create your own quest" guide reinforces the standard stack:

- aligned quest code naming across Lua and SQL
- start conditions and mission setup in Lua
- registration plus client-facing string work
- practical quest packaging workflow rather than isolated code snippets

Use it as a sanity check for the classic `QNO_*` quest lane.

## What the SRODevs Lua docs add

SRODevs documents lower-level Lua APIs that are especially useful for event-style logic:

- `LuaInsertFunctionStringList`
- `LuaShowMenu`
- `LuaGetEventMenuResponse`
- `LuaEventInQuireSameItem`
- `LuaGetCountEmptyInventory`
- `LuaAddItem_EXT`
- `LuaDelItem_EXT`

This is important because not every player-facing scripted flow should be forced into a `MISSION_TYPE_*` quest.

## What the inventory quest guide adds

The inventory quest guide adds a valuable special-case pattern:

- inventory-related quest rewards may behave differently from standard item rewards
- client portability may require extra textdata beyond quest header and reward tables
- quest items and inventory growth behavior can touch item data and map guidance assets too

Status in this repo:

- useful pattern
- not yet fully proven by a live local example

## Safe usage rule

When a community guide suggests a pattern that is not already validated locally:

- keep the idea
- do not over-claim certainty
- map it into a proof plan
- note exactly which pieces are still unproven in local source
