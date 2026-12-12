import os
from datetime import datetime, timedelta, timezone

from pymongo import MongoClient

from integration.catalogo import leer_catalogo

USUARIOS = ["Ana", "Diego", "Andrea", "Carlos", "Laura", "Emilio", "Isis", "Oscar", "Abraham", "Fatima"]



def sesiones():
    inicio = datetime(2026, 1, 1, 20, tzinfo=timezone.utc)
    for i in range(20):
        yield {
            "_id": f"S{i + 1:03}",
            "user_id": f"U{i % 10 + 1:03}",
            "movie_id": f"M{(i + i // 10) % 10 + 1:03}",
            "country": ["MX", "CO", "AR"][i % 3],
            "started_at": inicio + timedelta(days=i),
            "minutes": 30 + i * 3,
        }


def main():
    with MongoClient(os.environ["MONGODB_URI"]) as cliente:
        db = cliente.cineverse_db
        for i, nombre in enumerate(USUARIOS, 1):
            db.users.update_one(
                {"_id": f"U{i:03}"},
                {"$set": {"name": nombre}, "$setOnInsert": {"search_history": ["Drama", "4K", "Ecos", "Accion"]}},
                upsert=True,
            )
        for pelicula in leer_catalogo():
            db.media_catalog.replace_one({"_id": pelicula["_id"]}, pelicula, upsert=True)
        for sesion in sesiones():
            db.playback_sessions.replace_one({"_id": sesion["_id"]}, sesion, upsert=True)
        for nombre in ("users", "media_catalog", "playback_sessions"):
            print(nombre, db[nombre].count_documents({}))


if __name__ == "__main__":
    main()
