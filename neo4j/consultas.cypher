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