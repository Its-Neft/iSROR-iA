# ISROR Database Explorer Skill

**Name:** ISROR AI Database Explorer  
**Description:** Explores SQL databases from ISRO-R game servers, analyzing table structures, relationships, and data patterns  
**Domain:** Database Analysis & Exploration

## Overview

This skill enables AI agents to systematically explore and analyze game server databases, discovering schema relationships, data anomalies, and system architecture.

## Capabilities

- **Table Analysis**: Explore and document database schema
- **Relationship Detection**: Identify foreign keys and data dependencies
- **Player Data Inspection**: Analyze player profiles, statistics, and progress
- **Economy Systems Analysis**: Investigate gold, items, market systems
- **Data Quality Checks**: Detect anomalies and inconsistencies

## When to Use

Use this skill when you need to:

- Understand the database structure of an ISRO-R server
- Identify relationships between tables
- Analyze player or item data
- Investigate economy systems
- Detect data inconsistencies or exploits

## Example Actions

```
"Explore the players table and find all columns"
"List all foreign key relationships from the items table"
"Analyze player inventory distribution"
"Check for duplicate accounts or impossible data"
```

## Prerequisites

- SQL Server access
- Database backup or read-only environment recommended
- Understanding of game server architecture

## Output Format

Queries return:

- Table structures and column definitions
- Data relationships and constraints
- Statistical analysis of data
- Identified patterns or anomalies
- SQL queries for further investigation

## Safety Notes

- Always work on backups when possible
- Avoid destructive queries unless explicitly requested
- Document findings for knowledge base
- Report potential exploits through proper channels
