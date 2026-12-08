# Silkroad Protocol Reference

A comprehensive Claude skill for querying Silkroad Online protocol documentation, providing detailed information about network packets, game systems, file formats, and technical specifications.

## Installation

This skill is automatically available when installed in your `.claude/skills/` directory.

## Usage

Query the Silkroad protocol documentation using natural language questions:

```
@silkroad-protocol-reference How does the login authentication work?
@silkroad-protocol-reference Show me the AGENT_AUTH packet structure
@silkroad-protocol-reference What are the party system packets?
@silkroad-protocol-reference Explain the JMX file format
@silkroad-protocol-reference How do exchanges work in Silkroad?
@silkroad-protocol-reference What error codes exist for login failures?
@silkroad-protocol-reference Give me an overview of the protocol
```

## Available Query Types

### Direct Packet Queries

- Specific opcodes: `0x6003`, `0xA103`, etc.
- Packet names: `AGENT_AUTH`, `FRAMEWORKMSG_CERTIFICATION_REQ`

### System Queries

- **Authentication**: Login, certification, character selection
- **Party System**: Group mechanics and management
- **Guild System**: Organization and member management
- **Trading**: Player-to-player item exchanges
- **Stalls**: Marketplace and shop systems
- **Inventory**: Item and equipment management
- **Combat**: Skills, damage, PvP systems
- **Movement**: Entity positioning and navigation
- **Chat**: Communication and messaging

### Technical Queries

- **Error Codes**: Authentication and system errors
- **File Formats**: JMX, SilkCfg, SROptionSet structures
- **Categories**: Framework, Agent, Gateway, Download packets

### General Information

- Protocol overview and architecture
- Packet categories and counts
- System documentation summaries

## Data Sources

This skill provides access to the comprehensive Silkroad Online protocol documentation from the [SilkroadDoc.wiki](https://github.com/DummkopfOfHachtenduden/SilkroadDoc.wiki) repository, containing:

- **503 documented packets** across 9 categories
- **Complete protocol analysis** from vSRO 1.88
- **Technical specifications** for client-server communication
- **File format documentation** for game assets
- **Error code references** for debugging

## Protocol Architecture

### Network Structure

- **Gateway Server**: Initial connection, authentication, server list
- **Agent Server**: Game world, player interactions, game mechanics
- **Download Server**: File transfers, patching, content delivery

### Packet Ranges

- **0x1000-0x1FFF**: NetEngine messages
- **0x2000-0x6FFF**: Framework messages
- **0x6000-0x9FFF**: Request packets
- **0xA000-0xDFFF**: Acknowledgment packets

## Development Applications

This reference is essential for:

- **Server Emulation**: Understanding client-server communication
- **Client Modifications**: Protocol analysis and reverse engineering
- **Game Development**: Implementing Silkroad-compatible systems
- **Security Research**: Protocol analysis and vulnerability assessment
- **ISRO-R Development**: Building private server infrastructure

## Technical Notes

- Documentation based on Silkroad Online vSRO 1.88
- Packet structures may vary in different versions
- All analysis from reverse engineering and network capture
- Provided for educational and development purposes

## Scripts Included

- `query_tool.py`: Command-line interface for protocol queries
- `silkroad_reference.py`: Full-text search across documentation
- `generate_index.py`: Index generation from wiki markdown files
- `packet_index.json`: Pre-generated packet index for fast queries

## Examples

```bash
# Get authentication overview
@silkroad-protocol-reference How does authentication work?

# Query specific packet
@silkroad-protocol-reference What is 0x6003?

# System information
@silkroad-protocol-reference Show me party system packets

# Error codes
@silkroad-protocol-reference What are the login error codes?

# File formats
@silkroad-protocol-reference Explain JMX files
```

## License

This skill provides access to protocol documentation for educational and development purposes. The underlying Silkroad Online protocol documentation is maintained by the community and provided as-is for research and development use.
