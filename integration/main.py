import argparse
import os

from neo4j import GraphDatabase
from neo4j.exceptions import DriverError, Neo4jError
from pymongo import MongoClient
from pymongo.errors import PyMongoError

from catalogo import RAIZ, leer_catalogo


def main():
    parser = argparse.ArgumentParser(description="Carga una película del XML y muestra recomendaciones para Ana.")
    parser.add_argument("id")
    args = parser.parse_args()
    pelicula = next((p for p in leer_catalogo() if p["_id"] == args.id), None)
    if pelicula is None:
        parser.exit(1, f"{args.id} no aparece en el XML.\n")

    uri_mongo = os.environ["MONGODB_URI"]
    uri_neo4j = os.environ["NEO4J_URI"]
    auth = (os.environ["NEO4J_USER"], os.environ["NEO4J_PASSWORD"])
    base = os.environ["NEO4J_DATABASE"]
    print(f"XML · {args.id} · {pelicula['title']}")
    with MongoClient(uri_mongo) as cliente:
        campos_xml = {k: v for k, v in pelicula.items() if k not in ("_id", "cast")}
        resultado = cliente.cineverse_db.media_catalog.update_one(
            {"_id": args.id},
            {"$set": campos_xml, "$setOnInsert": {"cast": pelicula["cast"]}},
            upsert=True,
        )
        print("MongoDB · ficha insertada" if resultado.upserted_id else "MongoDB · ficha actualizada")

    consultas = (RAIZ / "neo4j/consultas.cypher").read_text(encoding="utf-8")
    with GraphDatabase.driver(uri_neo4j, auth=auth) as driver, driver.session(database=base) as sesion:
        sesion.run("""
            MERGE (m:Movie {id: $id})
            SET m.title = $title, m.year = $year, m.rating = $rating
            MERGE (p:Person {name: $director})
            MERGE (p)-[:DIRECTED]->(m)
        """, id=args.id, title=pelicula["title"], year=pelicula["year"],
                   rating=pelicula["rating"], director=pelicula["director"]).consume()
        print(f"Neo4j · {pelicula['director']} → DIRECTED → {pelicula['title']}")
        print("Recomendaciones para Ana")
        for fila in sesion.run(consultas.split(";", 1)[0]):
            print(f"{fila['pelicula']} · {', '.join(sorted(fila['amigos']))} · {fila['promedio']:g}")


if __name__ == "__main__":
    try:
        main()
    except KeyError as error:
        raise SystemExit(f"Falta la configuración {error}.") from error
    except (DriverError, Neo4jError, PyMongoError) as error:
        raise SystemExit(f"No se completó la operación: {error}") from error
