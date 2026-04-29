environment = "stg"

dbw_cidr = ["10.32.16.0/23", "10.32.11.64/27"]

workspace_storage_account_pep_connections = {
  stg = ["carddbxlandingstg", "carddatabrickslogs", "carddatabricksnonprd", "carddatabricksprd"]
}