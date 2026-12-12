# CineVerse Cloud

CineVerse recibe un catálogo de películas en XML. MongoDB guarda las fichas y las reproducciones. Neo4j usa las calificaciones de los amigos de Ana para recomendarle qué ver.

## Cómo funciona

```mermaid
flowchart LR
    X["Catálogo XML"] --> P["Python lee M002"]
    P -->|guarda la ficha| M["MongoDB · Horizonte Cero"]
    P -->|conecta película y directora| N["Neo4j · grafo social"]
    N -->|consulta de Python| T["Terminal · recomendaciones"]
```

## Por qué Ana recibe Horizonte Cero

```mermaid
flowchart LR
    A[Ana] -->|sigue a| D[Diego]
    A -->|sigue a| B[Andrea]
    D -->|calificó con 5| M[Horizonte Cero]
    B -->|calificó con 4| M
```

Ana todavía no la ha visto. Sus amigos le dieron **4.5** en promedio.

## Ejecutar el proyecto

### 1. Preparar el entorno

Instalar Python 3.10 o posterior, BaseX 10 o posterior, MongoDB con `mongosh` y Neo4j 5.26 o posterior con Cypher Shell. Iniciar MongoDB y la instancia de Neo4j.

Abrir una terminal en la raíz del repositorio. Crear el entorno virtual, instalar las dependencias y copiar la configuración de ejemplo durante la primera instalación.

```sh
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
cp .env.example .env
```

Editar `.env` con la URI, el usuario, la contraseña y el nombre de la base de Neo4j. En cada terminal nueva, activar el entorno y cargar las variables.

```sh
source .venv/bin/activate
set -a
source .env
set +a
```

### 2. Consultar el catálogo XML

Crear la base `cineverse_xml` una sola vez con el primer comando. Ejecutar las dos consultas XPath para obtener los títulos y los directores que cumplen los filtros. Ejecutar la transformación XQuery para ordenar las películas con calificación superior a 7.5 por año de estreno, de mayor a menor.

```sh
basex -c 'CREATE DB cineverse_xml data/syndication_feed.xml'
basex xml/consultai.xq
basex xml/consulta2.xq
basex xml/transformacion.xq
```

### 3. Cargar y consultar el grafo en Neo4j

Cargar los nodos y las relaciones con el primer comando. Ejecutar el segundo para consultar las recomendaciones de Ana y el camino mínimo entre dos usuarios. En Neo4j Desktop, localizar Cypher Shell en la carpeta `bin` de la instancia.

```sh
cypher-shell -a "$NEO4J_URI" -u "$NEO4J_USER" -d "$NEO4J_DATABASE" -f neo4j/setup.cypher
cypher-shell -a "$NEO4J_URI" -u "$NEO4J_USER" -d "$NEO4J_DATABASE" -f neo4j/consultas.cypher
```

Para examinar el plan de una consulta en Neo4j Browser, anteponer `PROFILE` al primer `MATCH` y ejecutar la sentencia.

### 4. Cargar los datos en MongoDB

Poblar `cineverse_db` con diez usuarios, diez películas y veinte sesiones. Ejecutar las consultas para buscar por reparto, actualizar el historial de búsquedas y obtener los reportes de minutos reproducidos y calificación por género.

```sh
python -m mongodb.setup
mongosh "$MONGODB_URI" --quiet --file mongodb/consultas.js
```

### 5. Comparar la consulta antes y después del índice

Ejecutar la medición en la base de ensayo. El script elimina su propio índice si ya existe, ejecuta la consulta, crea el índice compuesto y repite la consulta con el mismo filtro.

```sh
mongosh "$MONGODB_URI" --quiet --file mongodb/indice.js
```

Abrir `antes.json` y `despues.json` en `docs/evidencias/mongodb/`. Comparar el plan ganador, los documentos examinados y las claves examinadas. Verificar el cambio de `COLLSCAN` a `IXSCAN` y comprobar que `nReturned` coincida. Si el motor sigue recorriendo la colección, ampliar la muestra de sesiones y repetir ambas mediciones.

### 6. Ejecutar la integración

Procesar la película `M002` desde el XML y consultar las recomendaciones para Ana.

```sh
python integration/main.py M002
```

Comprobar que aparezca **Horizonte Cero · Andrea, Diego · 4.5** en la consola. Repetir el comando para actualizar la misma ficha.

## Análisis del modelo

- [Shard key, replica set y matriz CAP](docs/Analisis_Tecnico_CineVerse.pdf)

## Evidencias de ejecución disponibles

| Consulta de Neo4j | Captura del plan |
|---|---|
| Recomendaciones para Ana | [PROFILE de recomendación](docs/evidencias/neo4j/profile_recomendacion.png) |
| Camino mínimo entre usuarios | [PROFILE de camino mínimo](docs/evidencias/neo4j/profile_camino_minimo.png) |

**MongoDB.** [Salida de consola aportada para el índice `idx_country_user`](docs/evidencias/mongodb/salida_idx_country_user.txt). La medición corresponde a `{ country: 1, user_id: 1 }`. El script de este repositorio mide un índice distinto, `{ user_id: 1, started_at: 1 }`.

**Integración.** [Transcripción aportada para MOV-107](docs/evidencias/integracion/salida_MOV-107.txt), correspondiente al script externo `modulo5_integracion/integracion.py`. Para reproducir el flujo de este repositorio, ejecutar `python integration/main.py M002`.
