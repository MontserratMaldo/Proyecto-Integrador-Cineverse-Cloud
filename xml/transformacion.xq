xquery version "3.1";

serialize(
    array {
        for $movie in db:get("cineverse_xml")/catalog/movie
        let $rating := xs:decimal($movie/rating)
        where $rating > 7.5
        order by xs:integer($movie/year) descending,
                 string($movie/@id) ascending
        return map {
            "_id": string($movie/@id),
            "title": string($movie/title),
            "distributor": string($movie/@distributor),
            "year": xs:integer($movie/year),
            "rating": $rating,
            "genres": array {
                $movie/genres/genre ! string(.)
            },
            "director": string($movie/director),
            "director_awarded": 
                string($movie/director/@award) = "true",
            "technical": map {
                "resolution": string($movie/technical/resolution),
                "audio": array {
                    $movie/technical/audio ! string(.)
                }
            }
        }
    },
    map {
        "method": "json",
        "indent": true()
    }
)