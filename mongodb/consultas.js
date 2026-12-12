const cine = db.getSiblingDB("cineverse_db")

print("Reparto de Eva Luna como Vega")
printjson(cine.media_catalog.find(
  {cast: {$elemMatch: {actor: "Eva Luna", character: "Vega"}}},
  {_id: 0, title: 1}
).toArray())

const ana = {_id: "U001"}
print("Búsquedas antes")
printjson(cine.users.findOne(ana).search_history)
cine.users.updateOne(ana, {$push: {search_history: {$each: ["Sci-Fi", "Horizonte"], $slice: -5}}})
print("Búsquedas después")
printjson(cine.users.findOne(ana).search_history)

print("Top 5 por minutos")
printjson(cine.playback_sessions.aggregate([
  {$group: {_id: "$movie_id", minutes: {$sum: "$minutes"}}},
  {$sort: {minutes: -1, _id: 1}},
  {$limit: 5},
  {$lookup: {from: "media_catalog", localField: "_id", foreignField: "_id", as: "movie"}},
  {$unwind: "$movie"},
  {$project: {_id: 0, title: "$movie.title", minutes: 1}}
]).toArray())

print("Películas y calificación por género")
printjson(cine.media_catalog.aggregate([
  {$unwind: "$genres"},
  {$group: {_id: "$genres", movies: {$sum: 1}, rating: {$avg: "$rating"}}},
  {$sort: {_id: 1}}
]).toArray())
