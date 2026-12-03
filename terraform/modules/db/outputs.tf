output "cluster_id" {
  value = yandex_mdb_postgresql_cluster.this.id
}

# Специальный FQDN, всегда указывающий на текущий мастер (важно для failover)
output "master_fqdn" {
  value = "c-${yandex_mdb_postgresql_cluster.this.id}.rw.mdb.yandexcloud.net"
}

output "replica_fqdn" {
  value = "c-${yandex_mdb_postgresql_cluster.this.id}.ro.mdb.yandexcloud.net"
}

output "db_name" {
  value = yandex_mdb_postgresql_database.app.name
}

output "db_user" {
  value = yandex_mdb_postgresql_user.app.name
}
