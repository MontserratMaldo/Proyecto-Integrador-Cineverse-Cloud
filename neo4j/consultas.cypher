
// Consulta 1. Recomendacion social colaborativa

MATCH (u:User {id: "U001"})
      -[:FOLLOWS]->(friend:User)
      -[r:RATED]->(m:Movie)

WHERE r.score >= 4
AND NOT EXISTS {
    MATCH (u)-[:WATCHED]->(m)
}

RETURN
    m.title AS pelicula,
    collect(DISTINCT friend.name) AS amigos,
    avg(r.score) AS promedio,
    count(DISTINCT friend) AS recomendaciones

ORDER BY promedio DESC, recomendaciones DESC, pelicula ASC;


// Consulta 2. Camino minimo entre usuarios

MATCH (a:User {id: "U001"}),
      (b:User {id: "U006"})

MATCH path = shortestPath(
    (a)-[:FOLLOWS*1..10]->(b)
)

RETURN
    path,
    length(path) AS distancia,
    [n IN nodes(path) | n.name] AS recorrido;
