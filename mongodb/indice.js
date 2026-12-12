const fs = require("fs")
const sesiones = db.getSiblingDB("cineverse_db").playback_sessions
const nombre = "demo_usuario_fecha"
const carpeta = "docs/evidencias/mongodb"
const filtro = {
  user_id: "U001",
  started_at: {$gte: ISODate("2026-01-01"), $lt: ISODate("2026-01-05")}
}

function guardarPlan(etapa) {
  const plan = sesiones.find(filtro).explain("executionStats")
  const stats = plan.executionStats
  fs.writeFileSync(carpeta + "/" + etapa + ".json", EJSON.stringify(plan, null, 2))
  print(etapa, "· resultados:", stats.nReturned, "· documentos:", stats.totalDocsExamined,
    "· claves:", stats.totalKeysExamined)
  printjson(plan.queryPlanner.winningPlan)
}

if (!sesiones.countDocuments(filtro)) throw new Error("Primero ejecuta la carga de sesiones.")
fs.mkdirSync(carpeta, {recursive: true})
if (sesiones.getIndexes().some(indice => indice.name === nombre)) sesiones.dropIndex(nombre)
guardarPlan("antes")
sesiones.createIndex({user_id: 1, started_at: 1}, {name: nombre})
guardarPlan("despues")
