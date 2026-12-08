# Silkroad Game File Formats Reference

## Overview

Comprehensive reference for all Silkroad Online (vSRO 1.88) file formats used in the BS engine by Joymax.

## File Extension Registry

| Format       | Extension | File Type      | Purpose                                                |
| ------------ | --------- | -------------- | ------------------------------------------------------ |
| JMXPACK      | `.pk2`    | Pack File      | Container for game assets (PK2 is encrypted/chainable) |
| JMXVNVM      | `.nvm`    | Nav Mesh       | AI navigation meshes                                   |
| JMXVDOF      | `.dof`    | Dungeon        | Dungeon data                                           |
| JMXVRES      | `.bsr`    | Resource       | Resource definitions                                   |
| JMXVCPD      | `.cpd`    | Compound       | Compound objects                                       |
| JMXVBMS      | `.bms`    | Mesh           | 3D mesh data                                           |
| JMXVBMT      | `.bmt`    | Material       | Material definitions                                   |
| JMXVDDJ      | `.ddj`    | Texture        | Texture files                                          |
| JMXVMAPO     | `.o2`     | MapObject      | Object placement data                                  |
| JMXVMAPM     | `.m`      | MapMesh        | Map mesh topology                                      |
| JMXVMAPT     | `.t`      | MapTexture     | Map textures                                           |
| JMXVMFO      | `.mfo`    | MapProject     | Map project settings                                   |
| JMXVENVI     | `.ifo`    | MapEnvironment | Weather, lighting, environment                         |
| JMXVOBJI     | `.ifo`    | MapObjectIndex | Object index and properties                            |
| JMXV2DTI     | `.ifo`    | Map2DTileIndex | 2D tile mapping                                        |
| JMXVBSK      | `.bsk`    | Skeleton       | Skeletal animation data                                |
| JMXVBAN      | `.ban`    | Animation      | Animation sequences                                    |
| JMXVEFF      | `.efp`    | Particle       | Particle effects                                       |
| AINavData    | `.dat`    | AI Navigation  | AI pathfinding data                                    |
| NewInterface | `.2dt`    | UI Interface   | New interface UI definitions                           |

## Configuration Files

| File                       | Type   | Purpose                  |
| -------------------------- | ------ | ------------------------ |
| SV.T                       | Text   | Server configuration     |
| gmwpfort.dat               | Binary | Fortress configuration   |
| DIVISIONINFO.TXT           | Text   | Division/zone info       |
| GATEPORT.TXT               | Text   | Gateway ports            |
| SilkCfg.dat                | Binary | Game configuration       |
| SRChattingBlockingList.dat | Binary | Chat blocking list       |
| SROptionSet.dat            | Binary | Player option settings   |
| SRExtQSOption.dat          | Binary | Extended quest options   |
| wndpos.dat                 | Binary | Window position settings |

## SR Engine Specifications

### Coordinate System

- **Type**: Left-handed with Y-up (Y points upward)
- **Critical**: Different from most 3D engines (OpenGL/DirectX default)

### Vertex Winding Order

- **Order**: Clock-wise (left-handed)
- **Purpose**: Engine uses this to determine face culling and visibility

### UV Mapping

- **U Channel**: Left-right (horizontal)
- **V Channel**: Up-down (vertical)
- **Standard**: Direct mapping without inversions typical to engine

## Key Insights

### PK2 Format

- Encrypted archive format with password support
- Supports chaining for multiple blocks
- Header signature: "JoyMax File Manager!"
- Blowfish encryption support
- See [[JMXPACK]] for detailed specification

### Navigation System

- `.nvm` files handle AI pathfinding
- `.dat` files contain navigation data
- Critical for mob movement and player detection

### Map System

- Maps composed of multiple format types (mesh, textures, objects)
- Environment defined separately (weather, lighting)
- Objects indexed for efficient queries
- 2D tiling layer for optimized rendering

### Resource Management

- `.bsr` resources referenced throughout
- Loading optimized through .cpd compounds
- Hierarchical structure reduces memory footprint

## Dependencies & Relationships

```
PK2 Archive (.pk2)
├── Maps (.m, .t, .o2, .ifo)
│   ├── Mesh Data (.m)
│   ├── Textures (.t)
│   ├── Objects (.o2)
│   └── Environment (.ifo)
├── Models (.bms, .bsk, .ban)
│   ├── Mesh (.bms)
│   ├── Skeleton (.bsk)
│   └── Animations (.ban)
├── Effects (.efp)
├── Resources (.bsr, .cpd)
└── UI (.2dt)
```

## Development Notes

### When Loading Game Content

1. Extract from `.pk2` containers
2. Parse format-specific headers
3. Validate checksum if encrypted
4. Load dependencies (textures before meshes)
5. Build hierarchical scene graph

### Common Pitfalls

- Forgetting left-handed coordinate conversion
- Incorrect UV mapping orientation
- Ignoring clock-wise vertex winding (causes reversed faces)
- Misaligned depth buffers due to coordinate system

### Tools & Compatible Formats

- ImHex patterns available for binary inspection
- Most formats support import/export for content creation
- Community tools available on elitepvpers forum

## References

- Source: Silkroad Developing Wiki
- Version: vSRO 1.88 (may vary in other versions)
- Maintainer: DummkopfOfHachtenduden (DaxterSoul)
