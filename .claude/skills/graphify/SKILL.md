---
name: graphify
description: Mapa del código de YupanaPay para ubicarse sin leer todo el proyecto. Úsalo para saber dónde vive algo, quién usa una función o qué podría romper un cambio. Necesita el programa graphify instalado; si no está, usa docs/ARCHIVOS.md.
---

# Graphify en YupanaPay

1. Comprueba que esté: `graphify --version`. Si no está, **no lo instales sin permiso**: sigue con
   `docs/ARCHIVOS.md` y búsquedas normales.
2. Crear o actualizar el mapa, desde la raíz del proyecto y después de cada `git pull`:
   `graphify extract . --code-only`
3. Preguntar:
   - `graphify explain "RegistradorAvisos"`: dónde está y quién lo usa. Es la más corta: empieza por esta.
   - `graphify query "quién usa RegistradorAvisos"`: más amplia y con una respuesta más larga.
   - `graphify path "RegistradorAvisos" "InicioPantalla" --undirected`: qué los une.
4. Abre los archivos que señale antes de cambiar algo.

## Límites

- **Siempre `--code-only`.** Sin eso, usa la clave de IA que encuentre en la computadora y envía los
  documentos a ese servicio, con costo. Así trabaja solo en tu computadora.
- **No subir `graphify-out/`** a GitHub: ya está en `.gitignore`.
- No usar `graphify install` ni `graphify hook install`: cambian `CLAUDE.md` y los ajustes de todos.
- Lee Dart de forma aproximada. Si el mapa y el código no coinciden, manda el código.

Programa: https://github.com/Graphify-Labs/graphify (Apache-2.0). Este archivo es propio de YupanaPay.
