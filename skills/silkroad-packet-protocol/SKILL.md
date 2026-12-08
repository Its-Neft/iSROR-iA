# Silkroad Online Packet Protocol Reference

## Overview

Complete reference for Silkroad Online network protocol packets (vSRO 1.88).

## Packet Categories

### Framework Messages (0x2000 range)

Authentication and framework-level communication.

| Opcode | Name                      | Type    | Purpose                              |
| ------ | ------------------------- | ------- | ------------------------------------ |
| 0x2001 | FRAMEWORKMSG_IDENTIFY     | Request | Initial handshake and identification |
| 0x2002 | FRAMEWORKMSG_KEEP_ALIVE   | Request | Connection heartbeat                 |
| 0x2005 | FRAMEWORKMSG_STATE_UPDATE | Request | State synchronization                |
| 0x2209 | (Undocumented)            | -       | -                                    |
| 0x2311 | FRAMEWORKMSG_SHARD_UPDATE | Request | Shard/server update                  |

### Certification Messages (0x6000/0xA000 range)

Security and authentication.

| Opcode | Name                            | Direction | Purpose                       |
| ------ | ------------------------------- | --------- | ----------------------------- |
| 0x6003 | FRAMEWORKMSG_CERTIFICATION_REQ  | Request   | Certification request         |
| 0xA003 | FRAMEWORK_MSG_CERTIFICATION_ACK | Response  | Certification acknowledgement |

### File Transfer Messages

Asset and patch download.

| Opcode | Name                            | Direction | Purpose                       |
| ------ | ------------------------------- | --------- | ----------------------------- |
| 0x1001 | NETENGINEMSG_FILE_TRANSFER_DATA | Response  | File data transfer            |
| 0x6004 | FRAMEWORKMSG_FILE_TRANSFER_REQ  | Request   | File transfer request         |
| 0xA004 | FRAMEWORKMSG_FILE_TRANSFER_ACK  | Response  | File transfer acknowledgement |

### State & Request Messages

Game state management.

| Opcode | Name                   | Direction | Purpose                          |
| ------ | ---------------------- | --------- | -------------------------------- |
| 0x6005 | FRAMEWORKMSG_STATE_REQ | Request   | Request state update             |
| 0x6006 | FRAMEWORKMSG_EMPTY_REQ | Request   | Empty request (keep-alive)       |
| 0xA006 | FRAMEWORKMSG_EMPTY_ACK | Response  | Empty acknowledgement            |
| 0x6008 | FRAMEWORKMSG_RELAY_REQ | Request   | Relay request to another service |
| 0xA008 | FRAMEWORKMSG_RELAY_ACK | Response  | Relay acknowledgement            |

### Patch & Service Messages

Patching and service operations.

| Opcode | Name                           | Direction | Purpose                           |
| ------ | ------------------------------ | --------- | --------------------------------- |
| 0x6305 | FRAMEWORKMSG_PATCH_RELAY_REQ   | Request   | Patch relay request               |
| 0xA305 | FRAMEWORKMSG_PATCH_RELAY_ACK   | Response  | Patch relay acknowledgement       |
| 0x6306 | FRAMEWORKMSG_PATCH_DATA_REQ    | Request   | Request patch data                |
| 0x6306 | FRAMEWORKMSG_PATCH_DATA_ACK    | Response  | Patch data acknowledgement        |
| 0x6308 | FRAMEWORKMSG_PATCH_PREPARE_REQ | Request   | Prepare for patch                 |
| 0xA309 | FRAMEWORK_PATCH_PREPARE_ACK    | Response  | Patch preparation acknowledgement |

### Module & Fabric Messages

Module and system operations.

| Opcode | Name                             | Direction | Purpose                       |
| ------ | -------------------------------- | --------- | ----------------------------- |
| 0x6300 | FRAMEWORKMSG_FACULTY_TEST_REQ    | Request   | Faculty/module test           |
| 0xA300 | FRAMEWORKMSG_FACULTY_TEST_ACK    | Response  | Test acknowledgement          |
| 0x6301 | FRAMEWORKMSG_MODULE_LAUNCH_REQ   | Request   | Start module                  |
| 0xA301 | FRAMEWORKMSG_MODULE_LAUNCH_ACK   | Response  | Module launch acknowledgement |
| 0x6302 | FRAMEWORKMSG_MODULE_SHUTDOWN_REQ | Request   | Stop module                   |
| 0x6303 | FRAMEWORKMSG_SERVICE_MODE_REQ    | Request   | Set service mode              |
| 0xA303 | FRAMEWORKMSG_SERVICE_MODE_ACK    | Response  | Service mode acknowledgement  |
| 0x6304 | FRAMEWORKMSG_MACHINE_STATUS_REQ  | Request   | Get machine status            |
| 0xA304 | FRAMEWORKMSG_MACHINE_STATUS_ACK  | Response  | Machine status data           |

### Content & Discovery Messages

Content and user discovery.

| Opcode | Name                               | Direction | Purpose                |
| ------ | ---------------------------------- | --------- | ---------------------- |
| 0x6200 | FRAMEWORKMSG_FIND_CONTENT_USER_REQ | Request   | Content/user discovery |

### Massive Messages

Bulk data operations.

| Opcode | Name                     | Direction | Purpose                   |
| ------ | ------------------------ | --------- | ------------------------- |
| 0x600D | FRAMEWORKMSG_MASSIVE_REQ | Request   | Massive/bulk data request |

### Agent Packets (0xB0xx range)

In-game player and character actions.

**Authentication**

- AGENT_AUTH

**Character**

- AGENT_CHARACTER_SELECTION_JOIN
- AGENT_CHARACTER_SELECTION_ACTION
- AGENT_CHARACTER_SELECTION_RENAME
- AGENT_CHARACTER_BODYSTATE_REQUEST
- AGENT_CHARACTER_INFO_UPDATE
- AGENT_CHARACTER_EXP_UPDATE

**Movement & Combat**

- AGENT_ENTITY_MOVEMENT
- AGENT_ENTITY_STATE_UPDATE
- AGENT_ENTITY_SKILL_CAST_BEGIN
- AGENT_ENTITY_SKILL_CAST_END

**Inventory & Equipment**

- AGENT_INVENTORY_ENTITY_EQUIP
- AGENT_INVENTORY_ENTITY_EQUIP_TIMER_START
- AGENT_INVENTORY_ENTITY_UNEQUIP

**Social Features**

- AGENT_PARTY_CREATE
- AGENT_PARTY_INVITE
- AGENT_PARTY_KICK
- AGENT_PARTY_LEAVE
- AGENT_PARTY_UPDATE
- AGENT_PARTY_MATCHING_FORM
- AGENT_PARTY_MATCHING_JOIN
- AGENT_CHAT
- AGENT_CHAT_UPDATE
- AGENT_CHAT_RESTRICT

**Trading & Economy**

- AGENT_EXCHANGE_START
- AGENT_EXCHANGE_UPDATE
- AGENT_EXCHANGE_CONFIRM
- AGENT_STALL_CREATE
- AGENT_STALL_BUY
- AGENT_CONSIGNMENT_REGISTER
- AGENT_CONSIGNMENT_BUY
- AGENT_CONSIGNMENT_SEARCH

**Guild**

- AGENT_GUILD_INFO_BEGIN
- AGENT_GUILD_INFO_DATA
- AGENT_GUILD_INFO_END
- AGENT_GUILD_ENTITY_UPDATE

**PvP & Events**

- AGENT_PK_UPDATE_LEVEL
- AGENT_PK_UPDATE_PENALTY
- AGENT_PK_UPDATE_DAILY
- AGENT_BARENA_REQUEST
- AGENT_BARENA_OPERATION
- AGENT_SIEGE_UPDATE
- AGENT_FLAGWAR_UPDATE

**Jobs & Quests**

- AGENT_JOB_JOIN
- AGENT_JOB_LEAVE
- AGENT_JOB_UPDATE_EXP

**Skills & Alchemy**

- AGENT_SKILL_MASTERY_LEARN
- AGENT_ALCHEMY_DISMANTLE

**Misc**

- AGENT_LOGOUT
- AGENT_LOGOUT_CANCEL
- AGENT_GAME_NOTIFY
- AGENT_GUIDE
- AGENT_TAP_INFO
- AGENT_TELEPORT_USE

## Packet Structure

### Generic Packet Header

```
Offset  Size  Name
0       2     Opcode (uint16 LE)
2       2     Size (uint16 LE, excluding header)
4       ...   Payload (variable)
```

### Response Codes

```
0x0000 - SUCCESS
0xFFFF - ERROR (generic)
0x0001 - INVALID_SESSION
0x0002 - NOT_AUTHENTICATED
0x0003 - VERSION_MISMATCH
...
```

## Protocol Flow

### Connection Lifecycle

1. **0x5000** - NETENGINEMSG_HANDSHAKE_REQ (client)
2. **0x9000** - NETENGINEMSG_HANDSHAKE_ACK (server)
3. **0x2001** - FRAMEWORKMSG_IDENTIFY (client)
4. **0x6003** - FRAMEWORKMSG_CERTIFICATION_REQ (client)
5. **0xA003** - FRAMEWORK_MSG_CERTIFICATION_ACK (server)
6. Ready for game packets

### Keep-Alive Pattern

- Client sends 0x2002 (KEEP_ALIVE) periodically
- Server responds or sends 0xA006 (EMPTY_ACK)
- Timeout after ~30 seconds without heartbeat

## Error Handling

### Common Error Codes

- **AuthenticationErrorCode** - Login failures
- **LoginErrorCode** - Session invalid
- **LogoutErrorCode** - Logout failures
- **CharacterSelectionErrorCode** - Character selection issues
- **ConsignmentErrorCode** - Trading/auction errors
- **ChatErrorCode** - Chat restrictions
- **CASErrorCode** - CAS system errors
- **FRPVPErrorCode** - PvP field errors
- **StallErrorCode** - Player stall errors

## Security Notes

- All sensitive data should be encrypted with Blowfish
- Checksums validated for integrity
- Session tokens must expire
- Duplicate packet checks required
- Rate limiting recommended

## References

- Source: Silkroad Developing Wiki
- Version: vSRO 1.88
- Gateway, Agent, Split, Download protocols documented separately
