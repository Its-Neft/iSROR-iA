# Silkroad Online Game Data Structures

## Overview

Complete reference for Silkroad Online game data structures and enumerations (vSRO 1.88).

## Character & Entity

### Character Info Update Types

```cpp
CharacterInfoUpdateType {
    HEALTH = 0x0001
    MANA = 0x0002
    STAMINA = 0x0004
    LEVEL = 0x0008
    EXP = 0x0010
    STATUS = 0x0020
    POSITION = 0x0040
}
```

### Character Selection Actions

```cpp
CharacterSelectionAction {
    CREATE = 0x00
    SELECT = 0x01
    DELETE = 0x02
}
```

### Character Member Classes

```cpp
CharacterSelectionMemberClass {
    FIGHTER = 0x00
    ARCHER = 0x01
    MAGE = 0x02
}
```

### Entity State Update Types

```cpp
EntityStateUpdateType {
    HEALTH = 0x01
    MANA = 0x02
    STAMINA = 0x04
    STATUS_EFFECT = 0x08
    EQUIPMENT = 0x10
}
```

### Entity Body State

```cpp
EntityBodyStateType {
    NORMAL = 0x00
    CLIMBING = 0x01
    FLYING = 0x02
    GHOST = 0x03
    INVISIBILITY = 0x04
}
```

### Entity Motion State

```cpp
EntityMotionStateType {
    IDLE = 0x00
    WALK = 0x01
    RUN = 0x02
    JUMP = 0x03
    FALL = 0x04
    SWIM = 0x05
}
```

### Entity Life State

```cpp
EntityLifeStateType {
    ALIVE = 0x00
    DEAD = 0x01
    REVIVE_PENDING = 0x02
}
```

### Entity Combat State

```cpp
EntityCombatStateType {
    PEACE = 0x00
    COMBAT = 0x01
    PVP_COMBAT = 0x02
    SIEGE_COMBAT = 0x03
}
```

### Entity Scrolling Type

```cpp
EntityScrollingType {
    NONE = 0x00
    HORIZONTAL = 0x01
    VERTICAL = 0x02
    BOTH = 0x03
}
```

## Inventory & Equipment

### Equipment Slot

```cpp
EquipmentSlot {
    HEAD = 0x00
    CHEST = 0x01
    LEGS = 0x02
    HANDS = 0x03
    FEET = 0x04
    BACK = 0x05
    WAIST = 0x06
    RING_LEFT = 0x07
    RING_RIGHT = 0x08
    NECKLACE = 0x09
    TWO_HANDED_WEAPON = 0x0A
    RIGHT_HAND = 0x0B
    LEFT_HAND = 0x0C
}
```

## Skills & Combat

### Skill Cast Type

```cpp
SkillCastType {
    IMMEDIATE = 0x00
    CHARGED = 0x01
    CHANNELED = 0x02
}
```

### Skill Damage Flag

```cpp
SkillDamageFlag {
    PHYSICAL = 0x01
    MAGICAL = 0x02
    CRITICAL = 0x04
    MISS = 0x08
    REFLECT = 0x10
}
```

### Skill Effect Flag

```cpp
SkillEffectFlag {
    HEAL = 0x0001
    DAMAGE = 0x0002
    BUFF = 0x0004
    DEBUFF = 0x0008
    STUN = 0x0010
    SILENCE = 0x0020
    SLOW = 0x0040
    BLEED = 0x0080
}
```

## Party System

### Party Info Flag

```cpp
PartyInfoFlag {
    LEADER = 0x01
    MEMBER = 0x02
    INVITE_SENT = 0x04
    INVITE_RECEIVED = 0x08
}
```

### Party Member Info Flag

```cpp
PartyMemberInfoFlag {
    ALIVE = 0x01
    ONLINE = 0x02
    SAME_MAP = 0x04
    CURRENT_HP = 0x08
    EXP_SHARE = 0x10
}
```

### Party Update Type

```cpp
PartyUpdateType {
    MEMBER_JOIN = 0x01
    MEMBER_LEAVE = 0x02
    MEMBER_KICKED = 0x03
    PARTY_DISBANDED = 0x04
    LEADER_CHANGED = 0x05
    LEVEL_UP = 0x06
}
```

### Party Purpose

```cpp
PartyPurpose {
    GENERAL = 0x00
    RAID = 0x01
    PVP = 0x02
    DUNGEON = 0x03
}
```

### Party Leave Type

```cpp
PartyLeaveType {
    VOLUNTARY = 0x00
    KICKED = 0x01
    DISBANDED = 0x02
    OFFLINE = 0x03
}
```

## Guild System

### Guild Member Class

```cpp
GuildMemberClass {
    MASTER = 0x00
    OFFICER = 0x01
    MEMBER = 0x02
}
```

### Guild Permissions Flags

```cpp
GuildPermissionsFlags {
    INVITE = 0x0001
    REMOVE = 0x0002
    EDIT_NOTICE = 0x0004
    MANAGE_ROLES = 0x0008
    MANAGE_STASH = 0x0010
    DECLARE_WAR = 0x0020
}
```

## Trading & Economy

### Exchange Update Type

```cpp
ExchangeUpdateType {
    ITEM_ADDED = 0x01
    ITEM_REMOVED = 0x02
    GOLD_UPDATED = 0x04
    READY = 0x08
    CANCELLED = 0x10
}
```

### Consignment Sale Status

```cpp
ConsignmentSaleStatus {
    LISTED = 0x00
    SOLD = 0x01
    EXPIRED = 0x02
    CANCELLED = 0x03
}
```

### Consignment Search Type

```cpp
ConsignmentSearchType {
    NAME = 0x00
    TYPE = 0x01
    PRICE_RANGE = 0x02
    LEVEL_RANGE = 0x03
}
```

### Consignment Detail Type

```cpp
ConsignmentDetailType {
    LISTING = 0x00
    PURCHASE_HISTORY = 0x01
    SALES_HISTORY = 0x02
}
```

### Stall Action

```cpp
StallAction {
    CREATE = 0x00
    CLOSE = 0x01
    BROWSE = 0x02
    BUY = 0x03
    TALK = 0x04
}
```

## Chat & Communication

### Chat Type

```cpp
ChatType {
    WHISPER = 0x00
    NORMAL = 0x01
    SHOUT = 0x02
    PARTY = 0x03
    GUILD = 0x04
    SYSTEM = 0x05
    NOTICE = 0x06
    BROADCAST = 0x07
}
```

## PvP System

### Arena Match Type

```cpp
BArenaMatchType {
    SOLO_1V1 = 0x00
    TEAM_2V2 = 0x01
    TEAM_3V3 = 0x02
    TEAM_4V4 = 0x03
}
```

### Arena Game Type

```cpp
BArenaGameType {
    DEATHMATCH = 0x00
    SURVIVAL = 0x01
    TEAM_DEATHMATCH = 0x02
}
```

### Arena Team

```cpp
BArenaTeam {
    RED = 0x00
    BLUE = 0x01
}
```

### Arena Operation

```cpp
BArenaOperation {
    QUEUE = 0x00
    LEAVE_QUEUE = 0x01
    START = 0x02
    SURRENDER = 0x03
}
```

## Siege System

### Siege Request Type

```cpp
SiegeRequestType {
    DECLARE = 0x00
    CANCEL = 0x01
    DEFEND = 0x02
}
```

### Siege Structure State

```cpp
SiegeStructState {
    INTACT = 0x00
    DAMAGED = 0x01
    DESTROYED = 0x02
}
```

### Siege Period Flag

```cpp
SiegePeriodFlag {
    PEACETIME = 0x01
    SIEGE_NOTICE = 0x02
    SIEGE_ACTIVE = 0x04
    POST_SIEGE = 0x08
}
```

## Job & Alchemy

### Job State

```cpp
JobState {
    NOT_STARTED = 0x00
    IN_PROGRESS = 0x01
    COMPLETED = 0x02
    CLAIMED_REWARD = 0x03
}
```

### Job Rank Type

```cpp
JobRankType {
    NOVICE = 0x00
    APPRENTICE = 0x01
    JOURNEYMAN = 0x02
    EXPERT = 0x03
    MASTER = 0x04
}
```

### Alchemy Type

```cpp
AlchemyType {
    DISASSEMBLE = 0x00
    UPGRADE = 0x01
    COMBINE = 0x02
}
```

### Alchemy Action

```cpp
AlchemyAction {
    START = 0x00
    COMPLETE = 0x01
    CANCEL = 0x02
}
```

## Miscellaneous

### Object Type

```cpp
ObjectType {
    PLAYER = 0x00
    NPC = 0x01
    MOB = 0x02
    ITEM = 0x03
    BUILDING = 0x04
    EFFECT = 0x05
}
```

### Operation Type

```cpp
OperationType {
    ADD = 0x00
    REMOVE = 0x01
    UPDATE = 0x02
    QUERY = 0x03
}
```

### Server Body State

```cpp
ServerBodyState {
    NORMAL = 0x00
    HIDDEN = 0x01
    TRANSFORMED = 0x02
}
```

### Weather Type

```cpp
WeatherType {
    CLEAR = 0x00
    RAIN = 0x01
    SNOW = 0x02
    STORM = 0x03
    FOG = 0x04
}
```

## Error Codes

### Authentication Error

```cpp
AuthenticationErrorCode {
    SUCCESS = 0x0000
    INVALID_CREDENTIALS = 0x0001
    ACCOUNT_LOCKED = 0x0002
    WRONG_VERSION = 0x0003
    BANNED = 0x0004
    NOT_FOUND = 0x0005
}
```

### Character Selection Error

```cpp
CharacterSelectionErrorCode {
    SUCCESS = 0x0000
    CHARACTER_NOT_FOUND = 0x0001
    INVALID_CLASS = 0x0002
    NAME_TAKEN = 0x0003
    INVALID_NAME = 0x0004
    LEVEL_REQUIREMENT = 0x0005
}
```

## References

- Source: Silkroad Developing Wiki
- Version: vSRO 1.88
- Community contribution: DummkopfOfHachtenduden
