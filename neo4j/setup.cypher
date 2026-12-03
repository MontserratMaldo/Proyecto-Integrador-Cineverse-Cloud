// 1. RESTRICCIONES DE UNICIDAD
CREATE CONSTRAINT user_id IF NOT EXISTS
FOR (u:User) REQUIRE u.id IS UNIQUE;

CREATE CONSTRAINT movie_id IF NOT EXISTS
FOR (m:Movie) REQUIRE m.id IS UNIQUE;

CREATE CONSTRAINT person_name IF NOT EXISTS
FOR (p:Person) REQUIRE p.name IS UNIQUE;

CREATE CONSTRAINT genre_name IF NOT EXISTS
FOR (g:Genre) REQUIRE g.name IS UNIQUE;


// 2. CREACION DE USUARIOS
UNWIND [
    {id: "U001", name: "Ana"},
    {id: "U002", name: "Diego"},
    {id: "U003", name: "Andrea"},
    {id: "U004", name: "Carlos"},
    {id: "U005", name: "Laura"},
    {id: "U006", name: "Emilio"},
    {id: "U007", name: "Isis"},
    {id: "U008", name: "Oscar"},
    {id: "U009", name: "Abraham"},
    {id: "U010", name: "Fatima"}
] AS row
MERGE (u:User {id: row.id})
SET u.name = row.name;


// 3. PELICULAS, DIRECTORES Y GENEROS
UNWIND [
    {
        id: "M001",
        title: "Odisea Interestelar",
        year: 2024,
        rating: 9.1,
        director: "Elena Rostova",
        genres: ["Sci-Fi", "Adventure"]
    },
    {
        id: "M002",
        title: "Horizonte Cero",
        year: 2025,
        rating: 8.7,
        director: "Elena Rostova",
        genres: ["Sci-Fi", "Action"]
    },
    {
        id: "M003",
        title: "Ecos del Pasado",
        year: 2022,
        rating: 8.2,
        director: "Daniel Rivera",
        genres: ["Drama"]
    },
    {
        id: "M004",
        title: "Ciudad de Sombras",
        year: 2023,
        rating: 7.9,
        director: "Sofia Torres",
        genres: ["Thriller", "Action"]
    },
    {
        id: "M005",
        title: "Planeta Desconocido",
        year: 2026,
        rating: 8.5,
        director: "Marcus Lee",
        genres: ["Sci-Fi", "Adventure"]
    },
    {
        id: "M006",
        title: "El Ultimo Recuerdo",
        year: 2021,
        rating: 7.2,
        director: "Daniel Rivera",
        genres: ["Drama"]
    },
    {
        id: "M007",
        title: "Universo Paralelo",
        year: 2025,
        rating: 9.0,
        director: "Sofia Torres",
        genres: ["Sci-Fi"]
    },
    {
        id: "M008",
        title: "Camino a Casa",
        year: 2020,
        rating: 7.0,
        director: "Laura Mendez",
        genres: ["Drama", "Romance"]
    },
    {
        id: "M009",
        title: "Operacion Eclipse",
        year: 2024,
        rating: 7.5,
        director: "Marcus Lee",
        genres: ["Action"]
    },
    {
        id: "M010",
        title: "Mas Alla del Tiempo",
        year: 2026,
        rating: 8.9,
        director: "Elena Rostova",
        genres: ["Sci-Fi", "Romance"]
    }
] AS row

MERGE (m:Movie {id: row.id})
SET m.title = row.title,
    m.year = row.year,
    m.rating = row.rating

MERGE (p:Person {name: row.director})
MERGE (p)-[:DIRECTED]->(m)

WITH m, row
UNWIND row.genres AS genreName
MERGE (g:Genre {name: genreName})
MERGE (m)-[:HAS_GENRE]->(g);


// 4. RELACIONES SOCIALES
UNWIND [
    ["U001", "U002"],
    ["U001", "U003"],
    ["U002", "U004"],
    ["U003", "U005"],
    ["U004", "U006"],
    ["U005", "U006"],
    ["U006", "U007"],
    ["U007", "U008"],
    ["U008", "U009"],
    ["U009", "U010"]
] AS pair
MATCH (a:User {id: pair[0]})
MATCH (b:User {id: pair[1]})
MERGE (a)-[:FOLLOWS]->(b);


// 5. HISTORIAL DE REPRODUCCION
UNWIND [
    ["U001", "M001"],
    ["U001", "M003"],
    ["U002", "M001"],
    ["U002", "M002"],
    ["U002", "M005"],
    ["U003", "M002"],
    ["U003", "M004"],
    ["U003", "M007"],
    ["U004", "M006"],
    ["U005", "M007"],
    ["U006", "M008"],
    ["U007", "M009"],
    ["U008", "M010"],
    ["U009", "M005"],
    ["U010", "M002"]
] AS pair
MATCH (u:User {id: pair[0]})
MATCH (m:Movie {id: pair[1]})
MERGE (u)-[:WATCHED]->(m);


// 6. CALIFICACIONES DE USUARIOS
UNWIND [
    {user: "U001", movie: "M001", score: 5},
    {user: "U002", movie: "M001", score: 5},
    {user: "U002", movie: "M002", score: 5},
    {user: "U002", movie: "M005", score: 4},
    {user: "U003", movie: "M002", score: 4},
    {user: "U003", movie: "M004", score: 3},
    {user: "U003", movie: "M007", score: 5},
    {user: "U004", movie: "M006", score: 3},
    {user: "U005", movie: "M007", score: 4},
    {user: "U006", movie: "M008", score: 3},
    {user: "U007", movie: "M009", score: 4},
    {user: "U008", movie: "M010", score: 5},
    {user: "U009", movie: "M005", score: 4},
    {user: "U010", movie: "M002", score: 5}
] AS row
MATCH (u:User {id: row.user})
MATCH (m:Movie {id: row.movie})
MERGE (u)-[r:RATED]->(m)
SET r.score = row.score;
