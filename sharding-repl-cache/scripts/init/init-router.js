sh.addShard( "shard1/shard1-primary:27018");
sh.addShard( "shard1/shard1-secondary1:27018");
sh.addShard( "shard1/shard1-secondary2:27018");

sh.addShard( "shard2/shard2-primary:27019");
sh.addShard( "shard2/shard2-secondary1:27019");
sh.addShard( "shard2/shard2-secondary2:27019");

sh.enableSharding("somedb");
sh.shardCollection("somedb.helloDoc", { "name" : "hashed" } )