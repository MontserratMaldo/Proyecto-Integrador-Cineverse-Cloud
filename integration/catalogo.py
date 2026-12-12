from pathlib import Path
from xml.etree import ElementTree

RAIZ = Path(__file__).resolve().parents[1]
REPARTO = {
    "M001": [("Eva Luna", "Elena")],
    "M002": [("Eva Luna", "Vega"), ("Leo Paz", "Bruno")],
    "M003": [("Isa Rios", "Sara")],
    "M004": [("Leo Paz", "Andres")],
    "M005": [("Mar Gil", "Sol")],
    "M006": [("Isa Rios", "Clara")],
    "M007": [("Mar Gil", "Ada")],
    "M008": [("Luz Rey", "Julia")],
    "M009": [("Leo Paz", "Teo")],
    "M010": [("Luz Rey", "Ines")],
}


def leer_catalogo():
    feed = ElementTree.parse(RAIZ / "data/syndication_feed.xml")
    for movie in feed.findall("movie"):
        movie_id = movie.attrib["id"]
        yield {
            "_id": movie_id,
            "cast": [{"actor": actor, "character": personaje} for actor, personaje in REPARTO.get(movie_id, [])],
            "title": movie.findtext("title"),
            "distributor": movie.attrib["distributor"],
            "year": int(movie.findtext("year")),
            "rating": float(movie.findtext("rating")),
            "genres": [genre.text for genre in movie.findall("genres/genre")],
            "director": movie.findtext("director"),
            "director_awarded": movie.find("director").get("award") == "true",
            "technical": {
                "resolution": movie.findtext("technical/resolution"),
                "audio": [audio.text for audio in movie.findall("technical/audio")],
            },
        }
