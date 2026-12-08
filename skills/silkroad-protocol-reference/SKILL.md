# Silkroad Protocol Reference

A comprehensive reference skill for Silkroad Online protocol documentation, including packet structures, file formats, game systems, and technical specifications for ISRO-R development.

## Features

- **Packet Documentation**: Complete reference for all Silkroad network packets (0x1001, 0x2001, etc.)
- **Authentication Systems**: Login, character selection, and certification protocols
- **Game Systems**: Party, guild, stall, exchange, PvP, and other game mechanics
- **File Formats**: JMX, SilkCfg, SROptionSet, and other game file structures
- **Client/Server Communication**: Gateway, agent, and download packet analysis
- **Error Codes**: Comprehensive error code references for debugging

## Usage

Query the Silkroad protocol documentation using natural language:

```
@silkroad-protocol-reference How does the login authentication work?
@silkroad-protocol-reference Show me the AGENT_AUTH packet structure
@silkroad-protocol-reference What are the party system packets?
@silkroad-protocol-reference Explain the JMX file format
@silkroad-protocol-reference How do exchanges work in Silkroad?
@silkroad-protocol-reference What error codes exist for login failures?
```

## Packet Categories

### Framework Messages (0x2000-0x6FFF)

- Handshake and identification packets
- State management and updates
- File transfer protocols
- Service mode operations

### Agent Messages (AGENT\_\*)

- Character management and selection
- Inventory and equipment systems
- Party and guild mechanics
- Trading and marketplace systems
- PvP and battle arena systems

### Gateway Messages (GATEWAY\_\*)

- Server list and shard management
- Login and authentication flow
- Patch and update systems

### Download Messages (DOWNLOAD\_\*)

- File transfer and patching
- Content delivery systems

## File Formats

- **JMX**: 3D model and animation files
- **SilkCfg**: Configuration files
- **SROptionSet**: Game options and settings
- **AINavData**: AI navigation data
- **ModData**: Module and modification data

## Game Systems

- **Authentication**: Login, character selection, certification
- **Movement**: Entity positioning and navigation
- **Combat**: Skills, damage, PvP systems
- **Economy**: Trading, stalls, consignments
- **Social**: Parties, guilds, chat systems
- **Quests**: Quest management and updates

## Technical Specifications

- **Protocol Version**: vSRO 1.88 (base reference)
- **Network Architecture**: Client-Server with gateway/agent separation
- **Security**: Basic encryption and certification systems
- **Data Formats**: Custom binary protocols with structured data

## Development Notes

This documentation is based on Silkroad Online vSRO 1.88 analysis. Different versions may have structural changes. Always verify packet formats against your target client version.

For ISRO-R development, this reference provides the foundation for:

- Server emulation
- Client modifications
- Protocol analysis
- Game mechanics implementation
- Security research

## Data Sources

All documentation is derived from reverse engineering and protocol analysis of Silkroad Online, maintained by the community for educational and development purposes.
