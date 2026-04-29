environment = "ops"

is_ops_workspace = true

dbw_cidr = ["10.32.240.0/26", "10.32.240.64/27"]

workspace_storage_account_pep_connections = {
  ops = [ "carddatabrickslogs", "carddatabrickstest", "carddatabrickslanding", "carddbxlandingstg", "carddatabricksnonprd", "carddatabricksprd", "carddatabricksdrprd", "carddatabricksrgidpaas"]
}


