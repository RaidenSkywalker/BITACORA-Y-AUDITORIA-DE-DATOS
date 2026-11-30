print(EJSON.stringify(
  db.getSiblingDB("comercial").system.profile.find(
    {},
    { op: 1, ns: 1, user: 1, client: 1, appName: 1, ts: 1, "command.q": 1, "command.u": 1 }
  ).toArray(), null, 2))