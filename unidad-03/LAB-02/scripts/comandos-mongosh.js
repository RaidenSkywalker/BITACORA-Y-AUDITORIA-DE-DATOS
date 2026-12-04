// LAB-02 · Comandos de mongosh usados en las actividades (resumen documentado)
// Servidor: contenedor dba-u3-mongo (mongo:7 --auth), MongoDB 7.0.48 Community.
// Sesión DBA:  docker exec -it dba-u3-mongo mongosh "mongodb://admin:<REDACTED>@127.0.0.1:27017/comercial?authSource=admin"
// Sesión app:  mongosh "mongodb://app_ventas:<REDACTED>@127.0.0.1:27017/comercial?appName=app-ventas-web"

// Función auxiliar (cada sesión del DBA)
function bitacora() {
  return db.adminCommand({ getLog: "global" }).log.map(l => JSON.parse(l))
}

// Actividad 1
db.version()
db.adminCommand({ buildInfo: 1 }).modules
db.serverCmdLineOpts().parsed

// Actividad 2 (perfilador apagado)
db.getProfilingStatus()
// app: db.clientes.updateOne({ _id: 3 }, { $set: { rfc: "GAMA780912XXX" } })
db.system.profile.countDocuments()
bitacora().filter(e => JSON.stringify(e).includes("GAMA780912XXX")).length

// Actividad 3 (nivel 2)
db.setProfilingLevel(2)
db.getProfilingStatus()
// app: find / updateOne({ _id: 3 } ... "GAMA780912XYZ") / deleteOne({ _id: 2 })
db.system.profile.find({ ns: "comercial.clientes" }).sort({ ts: 1 })

// Actividad 4 (filtro)
db.setProfilingLevel(0)
db.system.profile.drop()
db.setProfilingLevel(1, { filter: { op: { $in: ["insert", "update", "remove"] } } })
db.getProfilingStatus()

// Actividad 5 (accesos)
bitacora().filter(e => e.c === "ACCESS" && e.msg === "Failed to authenticate")
bitacora().filter(e => e.msg === "Successfully authenticated" && e.attr.user === "app_ventas").slice(-1)

// Actividad 6 (correlación)
bitacora().filter(e => e.msg === "Profiler settings changed")
bitacora().filter(e => e.ctx === "conn14" && e.msg === "Successfully authenticated")

// Actividad 7 (privilegios: control compensatorio)
db.getSiblingDB("auditoria").instantaneas_privilegios.insertOne({
  momento: new Date(),
  tomada_por: db.runCommand({ connectionStatus: 1 }).authInfo.authenticatedUsers,
  usuarios: db.getUsers().users.map(u => ({ user: u.user, db: u.db, roles: u.roles }))
})
db.setProfilingLevel(2)
db.grantRolesToUser("app_ventas", [{ role: "dbAdmin", db: "comercial" }])
db.system.profile.countDocuments({ "command.grantRolesToUser": { $exists: true } })
bitacora().filter(e => JSON.stringify(e).includes("grantRoles")).length
db.revokeRolesFromUser("app_ventas", [{ role: "dbAdmin", db: "comercial" }])
db.setProfilingLevel(1, { filter: { op: { $in: ["insert", "update", "remove"] } } })

// Actividad 8 (conservación): ver también exportar-profile.js, exportar-profile-final.js y exportar-bitacora.js
db.getProfilingStatus()
db.system.profile.countDocuments()
bitacora().length
