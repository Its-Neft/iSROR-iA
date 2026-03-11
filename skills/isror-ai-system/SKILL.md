---
name: isror-ai-system
description: Sistema completo de IA para Silkroad Online private server - incluye agentes autónomos, análisis de base de datos, detección de exploits, balance del juego, y más
version: 2.0
author: ISROR Development Team
category: AI Framework
tags:
  - silkroad
  - ai-agents
  - database-analysis
  - game-balance
  - exploit-detection
  - player-analytics
  - event-generation
applyTo:
  - "**/*.md"
  - "**/*.ts"
  - "**/*.js"
  - "**/*.py"
---

# 🤖 ISROR AI System - Complete Framework

Sistema integral de Inteligencia Artificial para análisis y desarrollo de servidores Ragnarok Online / Silkroad Online.

## 📦 Componentes Principales

### 🤖 Agentes Autónomos

- **ISROR_MASTER_AI_AGENT** - Agente principal orquestador
- **ISROR_AUTONOMOUS_DEV_AGENT** - Asistente de desarrollo automático
- **ISROR_SQL_AGENT** - Especialista en base de datos

### 🧠 Core & Decisiones

- **ISROR_AI_CORE** - Núcleo central inteligencia
- **AI_DECISION_ENGINE** - Motor de decisiones
- **AI_TASK_MANAGER** - Gestor de tareas automáticas

### 📊 Analytics & Reportes

- **PLAYER_ANALYTICS** - Análisis de jugadores
- **ECONOMY_REPORTS** - Reportes económicos
- **SERVER_HEALTH_MONITOR** - Monitor de salud del servidor

### 🗄️ Database Intelligence

- **DATABASE_EXPLORER** - Explorador de BD
- **DATABASE_MAP_GENERATOR** - Generador de mapas de datos
- **DATABASE_QUERY_LIBRARY** - Librería de queries
- **DATABASE_STRUCTURE_ANALYZER** - Analizador de estructura

### 🎮 Game Systems

- **META_BALANCE_AI** - Balance del meta del juego
- **ECONOMY_ANALYZER** - Analizador de economía
- **EVENT_GENERATOR** - Generador de eventos
- **ROYAL_RUMBLE_ENGINE** - Sistema de torneos
- **TOURNAMENT_SYSTEM** - Gestión de torneos

### 🔒 Security & Detection

- **EXPLOIT_DETECTOR** - Detector de exploits
- **BOT_DETECTION** - Detección de bots
- **DUPLICATION_DETECTOR** - Detector de duplicación de items

### 🛠️ Tools & Utilities

- **ADMIN_SQL_TOOLS** - Herramientas SQL administrativas
- **DEBUGGING_TOOLS** - Herramientas de debugging
- **EVENT_CONTROL_TOOLS** - Control de eventos
- **TOOL_GENERATOR** - Generador automático de herramientas

### 📚 Knowledge Base

- **AI_KNOWLEDGE_BASE** - Base de conocimiento central
- **AI_ERROR_LIBRARY** - Librería de errores comunes
- **SYSTEM_DISCOVERY_ENGINE** - Motor de descubrimiento de sistemas

## 🚀 Cómo Usar

### Invocación de Agentes

```bash
# Agente Principal
@isror-ai-master Analiza el servidor y dame un reporte completo

# Análisis de Base de Datos
@isror-database-explorer Explora la tabla de jugadores y encuentra patrones

# Balance del Juego
@isror-meta-balance Qué clases necesitan rebalance?

# Seguridad
@isror-exploit-detector Detecta posibles exploits en el código

# Desarrollo
@isror-dev-agent Crea una herramienta para X

# Analytics
@isror-player-analytics Por qué cae la retención?

# Economía
@isror-economy-analyzer El oro está demasiado fácil de obtener?
```

## 📂 Estructura de Carpetas

```
isror-ai-system/
├── agents/                    # Agentes autónomos
│   ├── ISROR_MASTER_AI_AGENT_PROMPT.md
│   ├── ISROR_AUTONOMOUS_DEV_AGENT.md
│   └── ISROR_SQL_AGENT.md
├── core/                      # Core de IA
│   ├── ISROR_AI_CORE.md
│   ├── AI_DECISION_ENGINE.md
│   └── AI_TASK_MANAGER.md
├── database/                  # Inteligencia de BD
│   ├── DATABASE_EXPLORER.md
│   ├── DATABASE_MAP_GENERATOR.md
│   ├── DATABASE_QUERY_LIBRARY.md
│   └── DATABASE_STRUCTURE_ANALYZER.md
├── analytics/                 # Análisis y reportes
│   ├── PLAYER_ANALYTICS.md
│   ├── ECONOMY_REPORTS.md
│   └── SERVER_HEALTH_MONITOR.md
├── modules/                   # Módulos especializados
│   ├── META_BALANCE_AI.md
│   ├── ECONOMY_ANALYZER.md
│   ├── SYSTEM_DISCOVERY_ENGINE.md
│   ├── TOOL_GENERATOR.md
│   ├── DATABASE_EXPLORER.md
│   └── PLAYER_ACTIVITY_AI.md
├── events/                    # Sistema de eventos
│   ├── EVENT_GENERATOR.md
│   ├── ROYAL_RUMBLE_ENGINE.md
│   └── TOURNAMENT_SYSTEM.md
├── security/                  # Seguridad y detección
│   ├── EXPLOIT_DETECTOR.md
│   ├── BOT_DETECTION.md
│   └── DUPLICATION_DETECTOR.md
├── knowledge/                 # Base de conocimiento
│   ├── AI_KNOWLEDGE_BASE.md
│   └── AI_ERROR_LIBRARY.md
├── tools/                     # Herramientas útiles
│   ├── ADMIN_SQL_TOOLS.md
│   ├── DEBUGGING_TOOLS.md
│   └── EVENT_CONTROL_TOOLS.md
├── docs/                      # Documentación
│   ├── AI_RULES.md
│   ├── ARCHITECTURE.md
│   └── DEVELOPMENT_GUIDE.md
└── README.md
```

## 🎯 Casos de Uso

### 1. Análisis de Servidor

```
Usa: @isror-ai-master
Resultado: Reporte completo del estado del servidor
```

### 2. Investigación de Exploits

```
Usa: @isror-exploit-detector
Resultado: Lista de posibles vulnerabilidades
```

### 3. Balance de Gameplay

```
Usa: @isror-meta-balance
Resultado: Recomendaciones de balance por clase
```

### 4. Análisis de Economía

```
Usa: @isror-economy-analyzer
Resultado: Métricas económicas y recomendaciones
```

### 5. Análisis de Jugadores

```
Usa: @isror-player-analytics
Resultado: Patrones de comportamiento de usuarios
```

### 6. Generación de Eventos

```
Usa: @isror-events
Resultado: Eventos generados automáticamente
```

## 🔄 Integración con ISROR Tools

Este sistema se integra completamente con:

- Backend Node.js de ISROR Tools
- Base de datos SILKROAD_R_SHARD
- Sistema de autenticación
- PK2 Editor
- API REST

## 📊 Capabilities

### Análisis

- ✅ Exploración de estructura de BD
- ✅ Generación de mapas de datos
- ✅ Detección de anomalías
- ✅ Análisis de patrones

### Automatización

- ✅ Generación de herramientas
- ✅ Creación de eventos
- ✅ Rebalance automático
- ✅ Optimización de queries

### Seguridad

- ✅ Detección de exploits
- ✅ Detección de bots
- ✅ Monitoreo de duplicación
- ✅ Auditoría de cambios

### Inteligencia

- ✅ Análisis predictivo
- ✅ Recomendaciones de balance
- ✅ Optimización automática
- ✅ Decisiones basadas en datos

## 💡 Ejemplos Avanzados

### Análisis Completo

```
@isror-ai-master
Contexto: 213 jugadores activos, economía inestable
Pregunta: ¿Cuál es el problema raíz?
```

### Balance de Meta

```
@isror-meta-balance
Análisis: Paladines ganan 95% de PvP
Pregunta: ¿Qué cambios hacer?
```

### Detección de Fraude

```
@isror-exploit-detector
Investigar: Duplicación de items
Resultado: Métodos de exploit identificados
```

## 🔧 Configuración

Para activar todos los agentes, asegúrate de que:

1. ✅ Archivo SKILL.md existe (este archivo)
2. ✅ Todos los módulos están en carpetas correctas
3. ✅ Conexión a BD configurada
4. ✅ Backend ISROR Tools corriendo

## 📖 Documentación

Lee los documentos en orden:

1. `docs/AI_RULES.md` - Reglas y principios
2. `docs/ARCHITECTURE.md` - Arquitectura del sistema
3. `docs/DEVELOPMENT_GUIDE.md` - Guía de desarrollo

## 🚀 Próximos Pasos

```bash
# 1. Si ISROR Tools no está corriendo
cd ../../../server && npm run dev

# 2. Si necesitas explorar la BD
@isror-database-explorer

# 3. Para análisis completo
@isror-ai-master

# 4. Para problemas específicos
@isror-exploit-detector  # Seguridad
@isror-meta-balance      # Balance
@isror-economy-analyzer  # Economía
```

## 📝 Versión

- **Versión:** 2.0
- **Última actualización:** 10 de Marzo, 2026
- **Status:** ✅ Producción
- **Archivos:** 33 módulos
- **Agentes:** 3 principales + 20+ especializados

---

**Sistema ISROR AI - Potenciando el desarrollo de servidores Ragnarok Online** 🚀
