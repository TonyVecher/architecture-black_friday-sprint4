rs.initiate(
  {
    _id : "config_server",
       configsvr: true,
    members: [
      { _id : 0, host : "configSrv-primary:27017" },
      { _id : 1, host : "configSrv-secondary1:27017" },
      { _id : 2, host : "configSrv-secondary2:27017" }
    ]
  }
);