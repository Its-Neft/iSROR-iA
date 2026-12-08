# API Map

## Official docs

- [Wiki](https://vanguard-r.online/wiki)
- [Event API](https://vanguard-r.online/tut_api/event.md)
- [Item API](https://vanguard-r.online/tut_api/item.md)
- [Misc API](https://vanguard-r.online/tut_api/misc.md)
- [Packet API](https://vanguard-r.online/tut_api/packet.md)
- [Pet API](https://vanguard-r.online/tut_api/pet.md)
- [Player API](https://vanguard-r.online/tut_api/player.md)
- [Skill API](https://vanguard-r.online/tut_api/skill.md)

## Fast selection guide

- `Event`: trigger points and blockers
- `Player`: identity, state, stats and notices
- `Item`: reward, consume, inspect
- `Misc`: spawns, timers, counters, SQL, logging
- `Pet`: transport and pet cleanup
- `Skill`: buffs, masteries and skill metadata
- `Packet`: last-resort interception

## Strong combinations

- event restriction: `Event + Player + Item`
- boss event: `Event + Misc + Player`
- anti-bot: `Event + Player + Redis`
- job movement rules: `Event + Player + Pet`
- reward exchange: `Event + Item + Player`
