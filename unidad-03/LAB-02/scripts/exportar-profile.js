print(EJSON.stringify(
  db.getSiblingDB("comercial").system.profile.find(
    { ns: "comercial.clientes" },
    { op: 1, ns: 1, command: 1, user: 1, client: 1, appName: 1, ts: 1, millis: 1, nreturned: 1, nModified: 1, ndeleted: 1 }
  ).sort({ ts: 1 }).toArray(), null, 2))