# 🎮 PK2 Parser - Skill Especializada

**Categoría:** Game Format Parsing  
**Versión:** 1.0  
**Especialidad:** Silkroad Online .pk2 File Format  
**Estado:** Activa

---

## 📋 Resumen

Skill especializada en parseo, análisis y mejora del formato .pk2 (JMXPack) utilizado por Silkroad Online. Incluye:

- ✅ Algoritmos de parseo optimizados
- ✅ Manejo de encriptación (XOR + Blowfish)
- ✅ Compresión Zlib
- ✅ Validación robusta
- ✅ Extracción de archivos
- ✅ Estructura jerárquica
- ✅ Optimizaciones de rendimiento

---

## 🎯 Capacidades

### 1. Parseo de Archivos .pk2

```javascript
// Lee headers, bloques, entradas
// Construye árbol jerárquico
// Valida integridad
```

### 2. Encriptación y Compresión

```javascript
// XOR desencriptación
// Blowfish decoding
// Zlib descompresión
```

### 3. Extracción de Contenido

```javascript
// Extrae archivos individuales
// Preserva estructura
// Mantiene metadata
```

### 4. Análisis y Reporte

```javascript
// Estadísticas de tipos
// Tamaños totales
// Jerarquía de carpetas
```

---

## 🔧 Implementación Actual

**Ubicación:** `server/utils/pk2Parser.js`

**Problemas Identificados:**

1. ❌ No lee correctamente algunos bloques
2. ❌ Chains no se siguen completamente
3. ❌ Validación de offsets débil
4. ❌ Manejo de compresión incompleto

**Soluciones a Aplicar:**

1. ✅ Validar offsets antes de acceder
2. ✅ Iterar correctamente sobre chains
3. ✅ Implementar fallbacks
4. ✅ Better error handling

---

## 📊 Estructura del .pk2 - Referencia Completa

### Header (256 bytes)

```
0x00-0x1D:  Signature (30 bytes) = "JoyMax Packer"
0x1E-0x21:  Version (4 bytes) = 0x02000001
0x22:       Encrypted (1 byte) = 0x00/0x01
0x23-0x32:  MD5 Verify (16 bytes)
0x33-0xFF:  Reserved (205 bytes)
```

### Block Structure (2560 bytes)

```
- 20 Entries × 128 bytes cada uno
- Offset: 256 (0x100) para root block
- Siguientes bloques en chain
```

### Entry Structure (128 bytes)

```
0x00:       Type (1 byte)
            0 = Empty
            1 = Folder
            2 = File
0x01-0x59:  Name (89 bytes, null-terminated)
0x5A-0x61:  CreateTime (8 bytes, FILETIME)
0x62-0x69:  ModifyTime (8 bytes, FILETIME)
0x6A-0x71:  Position (8 bytes)
            - Folder: offset del bloque hijo
            - File: offset del contenido
0x72-0x75:  Size (4 bytes)
0x76-0x7D:  NextChain (8 bytes)
0x7E-0x7F:  Padding (2 bytes)
```

---

## 🔍 Algoritmo de Parseo Correcto

### Paso 1: Validar Header

```javascript
function validateHeader(buffer) {
  if (buffer.length < 256) return false;

  const sig = buffer.toString("ascii", 0, 30).trim();
  if (!sig.includes("JoyMax")) return false;

  const version = buffer.readUInt32LE(0x1e);
  if (version !== 0x02000001) return false;

  return true;
}
```

### Paso 2: Parsear Bloques Recursivamente

```javascript
function parseBlock(buffer, offset, parentPath, results = {}) {
  // Seguridad: Validar offset
  if (offset < 256 || offset + 2560 > buffer.length) {
    return results;
  }

  // Leer 20 entradas
  for (let i = 0; i < 20; i++) {
    const entryOffset = offset + i * 128;
    const entry = parseEntry(buffer, entryOffset, parentPath);

    if (entry.type === 0) continue; // Empty
    if (entry.type === 1) {
      // Folder
      if (entry.position > 0) {
        // Recursión: parsear bloque hijo
        parseBlock(buffer, entry.position, entry.fullPath, results);
      }
    } else if (entry.type === 2) {
      // File
      results.files = results.files || [];
      results.files.push(entry);
    }

    // Seguir chain
    if (entry.nextChain > 0 && entry.nextChain < buffer.length) {
      parseBlock(buffer, entry.nextChain, parentPath, results);
    }
  }

  return results;
}
```

### Paso 3: Parsear Entradas

```javascript
function parseEntry(buffer, offset, parentPath) {
  const type = buffer.readUInt8(offset);

  // Leer nombre (null-terminated)
  let nameBytes = [];
  for (let i = 0; i < 89; i++) {
    const byte = buffer[offset + 1 + i];
    if (byte === 0) break;
    nameBytes.push(byte);
  }
  const name = Buffer.from(nameBytes).toString("utf-8").trim();

  // Leer timestamps
  const createTime = readBigInt64LE(buffer, offset + 0x5a);
  const modifyTime = readBigInt64LE(buffer, offset + 0x62);

  // Leer posición y tamaño
  const position = readBigInt64LE(buffer, offset + 0x6a);
  const size = buffer.readUInt32LE(offset + 0x72);
  const nextChain = readBigInt64LE(buffer, offset + 0x76);

  const fullPath = parentPath === "/" ? `/${name}` : `${parentPath}/${name}`;

  return {
    type,
    name,
    createTime: Number(createTime),
    modifyTime: Number(modifyTime),
    position: Number(position),
    size,
    nextChain: Number(nextChain),
    fullPath,
  };
}
```

### Paso 4: Construir Árbol

```javascript
function buildTree(files) {
  const tree = {
    name: "root",
    type: "folder",
    children: [],
    fullPath: "/",
  };

  const pathMap = { "/": tree };

  // Crear carpetas
  const folders = {};
  files.forEach((file) => {
    if (file.type === 1) {
      const parent =
        pathMap[file.fullPath.substring(0, file.fullPath.lastIndexOf("/"))] ||
        tree;

      const node = {
        name: file.name,
        type: "folder",
        fullPath: file.fullPath,
        children: [],
      };

      if (!parent.children) parent.children = [];
      parent.children.push(node);
      pathMap[file.fullPath] = node;
    }
  });

  // Agregar archivos
  files.forEach((file) => {
    if (file.type === 2) {
      const dirPath =
        file.fullPath.substring(0, file.fullPath.lastIndexOf("/")) || "/";

      const parent = pathMap[dirPath] || tree;
      if (!parent.children) parent.children = [];

      parent.children.push({
        name: file.name,
        type: "file",
        size: file.size,
        sizeFormatted: formatBytes(file.size),
        fullPath: file.fullPath,
        createTime: file.createTime,
        modifyTime: file.modifyTime,
      });
    }
  });

  return tree;
}
```

---

## ⚠️ Errores Comunes y Soluciones

### Error 1: "No encuentra archivos"

**Causa:** Offsets incorrectos o chains no procesados
**Solución:**

```javascript
// ❌ Mal
if (entry.nextChain > 0) {
  parseBlock(entry.nextChain, ...);
}

// ✅ Bien
if (entry.nextChain > 0 && entry.nextChain < buffer.length) {
  parseBlock(entry.nextChain, ...);
}
```

### Error 2: "Estructura vacía"

**Causa:** Root block no se parsea
**Solución:**

```javascript
// ✅ Asegurar que root block se parsea
const ROOT_BLOCK_OFFSET = 256; // 0x100
parseBlock(buffer, ROOT_BLOCK_OFFSET, "/");
```

### Error 3: "Nombres corruptos"

**Causa:** Encoding incorrecto
**Solución:**

```javascript
// ✅ Usar UTF-8 con null-terminator
const nameEnd = buffer.indexOf(0, offset + 1);
const name = buffer.toString("utf-8", offset + 1, nameEnd);
```

---

## 🚀 Mejoras a Implementar

### 1. Validación Robusta

```javascript
✓ Validar offset dentro de rango
✓ Validar tamaño sensato
✓ Detectar loops infinitos
✓ Manejo de valores inválidos
```

### 2. Desencriptación Completa

```javascript
✓ Implementar XOR correctamente
✓ Blowfish decryption
✓ Zlib decompression
✓ Fallback para archivos sin encripción
```

### 3. Performance

```javascript
✓ Buffer reutilizable
✓ Lazy loading
✓ Cache de offsets
✓ Streaming para archivos grandes
```

### 4. Error Recovery

```javascript
✓ Skip entradas inválidas
✓ Continuar con siguientes
✓ Reportar warnings
✓ Partial results en caso de error
```

---

## 📝 Checklist de Implementación

- [ ] Validar header correctamente
- [ ] Parsear bloques sin saltar entries
- [ ] Seguir chains completos
- [ ] Construir árbol jerárquico
- [ ] Formatear tamaños
- [ ] Manejar errores gracefully
- [ ] Tests con múltiples .pk2
- [ ] Performance optimization
- [ ] Documentation completa

---

## 🎯 Próximos Pasos

1. **Integrar mejoras** al `server/utils/pk2Parser.js`
2. **Añadir validaciones** en `server/routes/pk2Editor.js`
3. **Testar** con archivos reales
4. **Optimizar** rendimiento
5. **Documentar** cambios

---

## 📚 Referencias

- **Formato:** JMXPack (Silkroad Online)
- **Encriptación:** XOR + Blowfish
- **Compresión:** Zlib
- **Endianness:** Little-endian

---

**Skill activa y lista para implementación**
