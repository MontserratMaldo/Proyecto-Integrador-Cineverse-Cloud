distinct-values(
    db:get("cineverse_xml")/catalog/movie[
        genres/genre = "Sci-Fi"
    ]/director[@award = "true"]
)