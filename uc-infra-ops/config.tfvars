global = {
  catalogs = {
    card_sbx_1 = {
      storage_account = "carddatabricksnonprd"
      permissions_by_privileges = {
        "USE CATALOG" = ["data_engineers", "data_analysts"]
      }
      permissions_by_principals = {
        "data_engineers" = ["USE CATALOG", "CREATE SCHEMA", "MODIFY"]
        "data_analysts"  = ["USE CATALOG", "SELECT"]
      }
      schemas            = []   # Terraform-managed schemas
      allow_user_schemas = true # Allow users to create their own schemas
      schema_permissions = {
        bronze = {
          permissions_by_privileges = {
            "USE SCHEMA" = ["data_engineers", "data_analysts"]
            "SELECT"     = ["data_analysts"]
          }
          permissions_by_principals = {
            "data_engineers" = ["USE SCHEMA", "CREATE", "MODIFY"]
          }
        }
        silver = {
          permissions_by_privileges = {
            "USE SCHEMA" = ["data_engineers", "data_analysts"]
            "SELECT"     = ["data_analysts"]
          }
          permissions_by_principals = {
            "data_engineers" = ["USE SCHEMA", "CREATE", "MODIFY"]
          }
        }
      }
    }
    card_dev_1 = {
      storage_account = "carddatabricksnonprd"
      permissions_by_privileges = {
        "USE CATALOG" = ["data_engineers", "data_analysts"]
      }
      permissions_by_principals = {
        "data_engineers" = ["USE CATALOG", "CREATE SCHEMA", "MODIFY"]
        "data_analysts"  = ["USE CATALOG", "SELECT"]
      }
      schemas            = ["bronze", "silver", "gold", "cdna", "credit_operation", "dss", "master"]
      allow_user_schemas = true # Allow users to create their own schemas
      schema_permissions = {
        bronze = {
          permissions_by_privileges = {
            "USE SCHEMA" = ["data_engineers", "data_analysts"]
            "SELECT"     = ["data_analysts"]
          }
          permissions_by_principals = {
            "data_engineers" = ["USE SCHEMA", "CREATE", "MODIFY"]
          }
        }
        silver = {
          permissions_by_privileges = {
            "USE SCHEMA" = ["data_engineers", "data_analysts"]
            "SELECT"     = ["data_analysts"]
          }
          permissions_by_principals = {
            "data_engineers" = ["USE SCHEMA", "CREATE", "MODIFY"]
          }
        }
      }
    }
    card_stg_1 = {
      storage_account = "carddatabricksnonprd"
      permissions_by_privileges = {
        "USE CATALOG" = ["data_engineers", "data_analysts"]
      }
      permissions_by_principals = {
        "data_engineers" = ["USE CATALOG", "CREATE SCHEMA", "MODIFY"]
        "data_analysts"  = ["USE CATALOG", "SELECT"]
      }
      schemas            = ["bronze", "silver", "gold", "cdna", "credit_operation", "dss", "master"] # Terraform-managed schemas
      allow_user_schemas = false                                                                     # Do not allow user-managed schemas
      schema_permissions = {
        bronze = {
          permissions_by_privileges = {
            "USE SCHEMA" = ["data_engineers", "data_analysts"]
            "SELECT"     = ["data_analysts"]
          }
          permissions_by_principals = {
            "data_engineers" = ["USE SCHEMA", "CREATE", "MODIFY"]
          }
        }
        silver = {
          permissions_by_privileges = {
            "USE SCHEMA" = ["data_engineers", "data_analysts"]
            "SELECT"     = ["data_analysts"]
          }
          permissions_by_principals = {
            "data_engineers" = ["USE SCHEMA", "CREATE", "MODIFY"]
          }
        }
      }
    }
    card_system = {
      storage_account = "carddatabricksprd"
      permissions_by_privileges = {
        "USE CATALOG" = ["data_engineers", "data_analysts"]
      }
      permissions_by_principals = {
        "data_engineers" = ["USE CATALOG", "CREATE SCHEMA", "MODIFY"]
        "data_analysts"  = ["USE CATALOG", "SELECT"]
      }
      schemas            = ["access", "billing", "compute", "marketplace"]
      allow_user_schemas = false # Do not allow user-managed schemas
      schema_permissions = {
        bronze = {
          permissions_by_privileges = {
            "USE SCHEMA" = ["data_engineers", "data_analysts"]
            "SELECT"     = ["data_analysts"]
          }
          permissions_by_principals = {
            "data_engineers" = ["USE SCHEMA", "CREATE", "MODIFY"]
          }
        }
        silver = {
          permissions_by_privileges = {
            "USE SCHEMA" = ["data_engineers", "data_analysts"]
            "SELECT"     = ["data_analysts"]
          }
          permissions_by_principals = {
            "data_engineers" = ["USE SCHEMA", "CREATE", "MODIFY"]
          }
        }
      }
    }
    card_prd_1 = {
      storage_account = "carddatabricksprd"
      permissions_by_privileges = {
        "USE CATALOG" = ["data_engineers", "data_analysts"]
      }
      permissions_by_principals = {
        "data_engineers" = ["USE CATALOG", "CREATE SCHEMA", "MODIFY"]
        "data_analysts"  = ["USE CATALOG", "SELECT"]
      }
      schemas            = ["bronze", "silver", "gold", "cdna", "credit_operation", "dss", "master"]
      allow_user_schemas = false # Do not allow user-managed schemas
      schema_permissions = {
        bronze = {
          permissions_by_privileges = {
            "USE SCHEMA" = ["data_engineers", "data_analysts"]
            "SELECT"     = ["data_analysts"]
          }
          permissions_by_principals = {
            "data_engineers" = ["USE SCHEMA", "CREATE", "MODIFY"]
          }
        }
        silver = {
          permissions_by_privileges = {
            "USE SCHEMA" = ["data_engineers", "data_analysts"]
            "SELECT"     = ["data_analysts"]
          }
          permissions_by_principals = {
            "data_engineers" = ["USE SCHEMA", "CREATE", "MODIFY"]
          }
        }
      }
    }
    card_dr_prd = {
      storage_account = "carddatabricksprd"
      permissions_by_privileges = {
        "USE CATALOG" = ["data_engineers", "data_analysts"]
      }
      permissions_by_principals = {
        "data_engineers" = ["USE CATALOG", "CREATE SCHEMA", "MODIFY"]
        "data_analysts"  = ["USE CATALOG", "SELECT"]
      }
      schemas            = []
      allow_user_schemas = false # Do not allow user-managed schemas
      schema_permissions = {
        bronze = {
          permissions_by_privileges = {
            "USE SCHEMA" = ["data_engineers", "data_analysts"]
            "SELECT"     = ["data_analysts"]
          }
          permissions_by_principals = {
            "data_engineers" = ["USE SCHEMA", "CREATE", "MODIFY"]
          }
        }
        silver = {
          permissions_by_privileges = {
            "USE SCHEMA" = ["data_engineers", "data_analysts"]
            "SELECT"     = ["data_analysts"]
          }
          permissions_by_principals = {
            "data_engineers" = ["USE SCHEMA", "CREATE", "MODIFY"]
          }
        }
      }
    }
    card_plat_corp_business = {
      storage_account = "carddatabricksprd"
      permissions_by_privileges = {
        "USE CATALOG" = ["card_data_analyst_corp_business", "card_data_preparer_corp_business"]
      }
      permissions_by_principals = {
        "card_data_analyst_corp_business"  = ["USE CATALOG", "SELECT"]
        "card_data_preparer_corp_business" = ["USE CATALOG", "SELECT"]
        "card_data_viewer_corp_business"   = ["USE CATALOG", "SELECT"]
      }
      schemas            = []
      allow_user_schemas = true # Allow user-managed schemas
      schema_permissions = {
        bronze = {
          permissions_by_privileges = {
            "USE SCHEMA" = ["data_engineers", "data_analysts"]
            "SELECT"     = ["data_analysts"]
          }
          permissions_by_principals = {
            "data_engineers" = ["USE SCHEMA", "CREATE", "MODIFY"]
          }
        }
        silver = {
          permissions_by_privileges = {
            "USE SCHEMA" = ["data_engineers", "data_analysts"]
            "SELECT"     = ["data_analysts"]
          }
          permissions_by_principals = {
            "data_engineers" = ["USE SCHEMA", "CREATE", "MODIFY"]
          }
        }
      }
    }
    card_plat_corp_business_l1 = {
      storage_account = "carddatabricksprd"
      permissions_by_privileges = {
        "USE CATALOG" = ["data_engineers", "data_analysts"]
      }
      permissions_by_principals = {
        "card_data_analyst_L1_corp_business"  = ["USE CATALOG", "CREATE SCHEMA", "MODIFY"]
        "card_data_preparer_L1_corp_business" = ["USE CATALOG", "CREATE SCHEMA", "MODIFY"]
        "card_data_viewer_L1_corp_business"   = ["USE CATALOG", "CREATE SCHEMA", "MODIFY"]
      }
      schemas            = []
      allow_user_schemas = true # Allow user-managed schemas
      schema_permissions = {
        bronze = {
          permissions_by_privileges = {
            "USE SCHEMA" = ["data_engineers", "data_analysts"]
            "SELECT"     = ["data_analysts"]
          }
          permissions_by_principals = {
            "data_engineers" = ["USE SCHEMA", "CREATE", "MODIFY"]
          }
        }
        silver = {
          permissions_by_privileges = {
            "USE SCHEMA" = ["data_engineers", "data_analysts"]
            "SELECT"     = ["data_analysts"]
          }
          permissions_by_principals = {
            "data_engineers" = ["USE SCHEMA", "CREATE", "MODIFY"]
          }
        }
      }
    }
    card_plat_credit_operation = {
      storage_account = "carddatabricksprd"
      permissions_by_privileges = {
        "USE CATALOG" = ["data_engineers", "data_analysts"]
      }
      permissions_by_principals = {
        "card_data_analyst_credit_operation"  = ["USE CATALOG", "CREATE SCHEMA", "MODIFY"]
        "card_data_preparer_credit_operation" = ["USE CATALOG", "SELECT"]
        "card_data_viewer_credit_operation"   = ["USE CATALOG", "SELECT"]
      }
      schemas            = []
      allow_user_schemas = true # Allow user-managed schemas
      schema_permissions = {
        bronze = {
          permissions_by_privileges = {
            "USE SCHEMA" = ["data_engineers", "data_analysts"]
            "SELECT"     = ["data_analysts"]
          }
          permissions_by_principals = {
            "data_engineers" = ["USE SCHEMA", "CREATE", "MODIFY"]
          }
        }
        silver = {
          permissions_by_privileges = {
            "USE SCHEMA" = ["data_engineers", "data_analysts"]
            "SELECT"     = ["data_analysts"]
          }
          permissions_by_principals = {
            "data_engineers" = ["USE SCHEMA", "CREATE", "MODIFY"]
          }
        }
      }
    }
    card_plat_credit_operation_l1 = {
      storage_account = "carddatabricksprd"
      permissions_by_privileges = {
        "USE CATALOG" = ["data_engineers", "data_analysts"]
      }
      permissions_by_principals = {
        "card_data_analyst_L1_credit_operation"  = ["USE CATALOG", "CREATE SCHEMA", "MODIFY"]
        "card_data_preparer_L1_credit_operation" = ["USE CATALOG", "SELECT"]
        "card_data_viewer_L1_credit_operation"   = ["USE CATALOG", "SELECT"]
      }
      schemas            = []
      allow_user_schemas = true # Allow user-managed schemas
      schema_permissions = {
        bronze = {
          permissions_by_privileges = {
            "USE SCHEMA" = ["data_engineers", "data_analysts"]
            "SELECT"     = ["data_analysts"]
          }
          permissions_by_principals = {
            "data_engineers" = ["USE SCHEMA", "CREATE", "MODIFY"]
          }
        }
        silver = {
          permissions_by_privileges = {
            "USE SCHEMA" = ["data_engineers", "data_analysts"]
            "SELECT"     = ["data_analysts"]
          }
          permissions_by_principals = {
            "data_engineers" = ["USE SCHEMA", "CREATE", "MODIFY"]
          }
        }
      }
    }
    card_plat_marketing = {
      storage_account = "carddatabricksprd"
      permissions_by_privileges = {
        "USE CATALOG" = ["data_engineers", "data_analysts"]
      }
      permissions_by_principals = {
        "card_data_analyst_marketing"  = ["USE CATALOG", "CREATE SCHEMA", "MODIFY"]
        "card_data_preparer_marketing" = ["USE CATALOG", "SELECT"]
        "card_data_viewer_marketing"   = ["USE CATALOG", "SELECT"]
      }
      schemas            = []
      allow_user_schemas = true # Allow user-managed schemas
      schema_permissions = {
        bronze = {
          permissions_by_privileges = {
            "USE SCHEMA" = ["data_engineers", "data_analysts"]
            "SELECT"     = ["data_analysts"]
          }
          permissions_by_principals = {
            "data_engineers" = ["USE SCHEMA", "CREATE", "MODIFY"]
          }
        }
        silver = {
          permissions_by_privileges = {
            "USE SCHEMA" = ["data_engineers", "data_analysts"]
            "SELECT"     = ["data_analysts"]
          }
          permissions_by_principals = {
            "data_engineers" = ["USE SCHEMA", "CREATE", "MODIFY"]
          }
        }
      }
    }
    card_plat_marketing_l1 = {
      storage_account = "carddatabricksprd"
      permissions_by_privileges = {
        "USE CATALOG" = ["data_engineers", "data_analysts"]
      }
      permissions_by_principals = {
        "card_data_analyst_L1_marketing"  = ["USE CATALOG", "CREATE SCHEMA", "MODIFY"]
        "card_data_preparer_L1_marketing" = ["USE CATALOG", "SELECT"]
        "card_data_viewer_L1_marketing"   = ["USE CATALOG", "SELECT"]
      }
      schemas            = []
      allow_user_schemas = true # Allow user-managed schemas
      schema_permissions = {
        bronze = {
          permissions_by_privileges = {
            "USE SCHEMA" = ["data_engineers", "data_analysts"]
            "SELECT"     = ["data_analysts"]
          }
          permissions_by_principals = {
            "data_engineers" = ["USE SCHEMA", "CREATE", "MODIFY"]
          }
        }
        silver = {
          permissions_by_privileges = {
            "USE SCHEMA" = ["data_engineers", "data_analysts"]
            "SELECT"     = ["data_analysts"]
          }
          permissions_by_principals = {
            "data_engineers" = ["USE SCHEMA", "CREATE", "MODIFY"]
          }
        }
      }
    }
    card_plat_payment_system = {
      storage_account = "carddatabricksprd"
      permissions_by_privileges = {
        "USE CATALOG" = ["data_engineers", "data_analysts"]
      }
      permissions_by_principals = {
        "data_engineers" = ["USE CATALOG", "CREATE SCHEMA", "MODIFY"]
        "data_analysts"  = ["USE CATALOG", "SELECT"]
      }
      schemas            = []
      allow_user_schemas = true # Allow user-managed schemas
      schema_permissions = {
        bronze = {
          permissions_by_privileges = {
            "USE SCHEMA" = ["data_engineers", "data_analysts"]
            "SELECT"     = ["data_analysts"]
          }
          permissions_by_principals = {
            "data_engineers" = ["USE SCHEMA", "CREATE", "MODIFY"]
          }
        }
        silver = {
          permissions_by_privileges = {
            "USE SCHEMA" = ["data_engineers", "data_analysts"]
            "SELECT"     = ["data_analysts"]
          }
          permissions_by_principals = {
            "data_engineers" = ["USE SCHEMA", "CREATE", "MODIFY"]
          }
        }
      }
    }
    card_plat_shared = {
      storage_account = "carddatabricksprd"
      permissions_by_privileges = {
        "USE CATALOG" = ["card_data_analyst_credit_operation", "card_data_analyst_marketing", "card_data_analyst_L1_marketing", "card_data_analyst_credit_operation", "card_data_analyst_marketing", "card_data_analyst_L1_marketing", "data_engineers", "data_analysts"]
      }
      permissions_by_principals = {

      }
      schemas            = []
      allow_user_schemas = true # Allow user-managed schemas
      schema_permissions = {
        bronze = {
          permissions_by_privileges = {
            "USE SCHEMA" = ["data_engineers", "data_analysts"]
            "SELECT"     = ["data_analysts"]
          }
          permissions_by_principals = {
            "data_engineers" = ["USE SCHEMA", "CREATE", "MODIFY"]
          }
        }
        silver = {
          permissions_by_privileges = {
            "USE SCHEMA" = ["data_engineers", "data_analysts"]
            "SELECT"     = ["data_analysts"]
          }
          permissions_by_principals = {
            "data_engineers" = ["USE SCHEMA", "CREATE", "MODIFY"]
          }
        }
      }
    }
    card_plat_shared_l1 = {
      storage_account = "carddatabricksprd"
      permissions_by_privileges = {
        "USE CATALOG" = ["card_data_analyst_L1_credit_operation", "card_data_preparer_L1_credit_operation"]
      }
      permissions_by_principals = {
        "data_engineers" = ["USE CATALOG", "CREATE SCHEMA", "MODIFY"]
        "data_analysts"  = ["USE CATALOG", "SELECT"]
      }
      schemas            = []
      allow_user_schemas = true # Allow user-managed schemas
      schema_permissions = {
        bronze = {
          permissions_by_privileges = {
            "USE SCHEMA" = ["data_engineers", "data_analysts"]
            "SELECT"     = ["data_analysts"]
          }
          permissions_by_principals = {
            "data_engineers" = ["USE SCHEMA", "CREATE", "MODIFY"]
          }
        }
        silver = {
          permissions_by_privileges = {
            "USE SCHEMA" = ["data_engineers", "data_analysts"]
            "SELECT"     = ["data_analysts"]
          }
          permissions_by_principals = {
            "data_engineers" = ["USE SCHEMA", "CREATE", "MODIFY"]
          }
        }
      }
    }
    card_plat_system_l1 = {
      storage_account = "carddatabricksprd"
      permissions_by_privileges = {
        "USE CATALOG" = []
      }
      permissions_by_principals = {
        "data_engineers" = []
        "data_analysts"  = []
      }
      schemas            = []
      allow_user_schemas = true # Allow user-managed schemas
      schema_permissions = {
        bronze = {
          permissions_by_privileges = {
            "USE SCHEMA" = ["data_engineers", "data_analysts"]
            "SELECT"     = ["data_analysts"]
          }
          permissions_by_principals = {
            "data_engineers" = ["USE SCHEMA", "CREATE", "MODIFY"]
          }
        }
        silver = {
          permissions_by_privileges = {
            "USE SCHEMA" = ["data_engineers", "data_analysts"]
            "SELECT"     = ["data_analysts"]
          }
          permissions_by_principals = {
            "data_engineers" = ["USE SCHEMA", "CREATE", "MODIFY"]
          }
        }
      }
    }
    card_rgi_dpaas = {
      storage_account = "carddatabricksrgidpaas"
      permissions_by_privileges = {
        "USE CATALOG" = []
      }
      permissions_by_principals = {
        "data_engineers" = []
        "data_analysts"  = []
      }
      schemas            = []
      allow_user_schemas = true # Allow user-managed schemas
      schema_permissions = {
        bronze = {
          permissions_by_privileges = {
            "USE SCHEMA" = ["data_engineers", "data_analysts"]
            "SELECT"     = ["data_analysts"]
          }
          permissions_by_principals = {
            "data_engineers" = ["USE SCHEMA", "CREATE", "MODIFY"]
          }
        }
        silver = {
          permissions_by_privileges = {
            "USE SCHEMA" = ["data_engineers", "data_analysts"]
            "SELECT"     = ["data_analysts"]
          }
          permissions_by_principals = {
            "data_engineers" = ["USE SCHEMA", "CREATE", "MODIFY"]
          }
        }
      }
    }
  }
}

workspaces = {
  ops = {
    workspace_name = "card-dap-dbw-ops"
    catalog_bindings = {
      card_system                   = "BINDING_TYPE_READ_WRITE"
      card_sbx_1                    = "BINDING_TYPE_READ_WRITE"
      card_dev_1                    = "BINDING_TYPE_READ_WRITE"
      card_stg_1                    = "BINDING_TYPE_READ_WRITE"
      card_prd_1                    = "BINDING_TYPE_READ_WRITE"
      card_dr_prd                   = "BINDING_TYPE_READ_WRITE"
      card_plat_corp_business       = "BINDING_TYPE_READ_WRITE"
      card_plat_corp_business_l1    = "BINDING_TYPE_READ_WRITE"
      card_plat_credit_operation    = "BINDING_TYPE_READ_WRITE"
      card_plat_credit_operation_l1 = "BINDING_TYPE_READ_WRITE"
      card_plat_marketing           = "BINDING_TYPE_READ_WRITE"
      card_plat_marketing_l1        = "BINDING_TYPE_READ_WRITE"
      card_plat_payment_system      = "BINDING_TYPE_READ_WRITE"
      card_plat_shared              = "BINDING_TYPE_READ_WRITE"
      card_plat_shared_l1           = "BINDING_TYPE_READ_WRITE"
      card_plat_system_l1           = "BINDING_TYPE_READ_WRITE"
      card_rgi_dpaas                = "BINDING_TYPE_READ_WRITE"
    }
  }
  sbx = {
    workspace_name = "card-dap-dbw-sbx"
    catalog_bindings = {
      card_sbx_1 = "BINDING_TYPE_READ_WRITE"
    }
  }
  dev = {
    workspace_name = "card-dap-dbw-dev"
    catalog_bindings = {
      card_dev_1 = "BINDING_TYPE_READ_WRITE"
      card_sbx_1 = "BINDING_TYPE_READ_WRITE"
      card_stg_1 = "BINDING_TYPE_READ_ONLY"
      card_prd_1 = "BINDING_TYPE_READ_ONLY"
    }
  }
  stg = {
    workspace_name = "card-dap-dbw-stg"
    catalog_bindings = {
      card_dev_1 = "BINDING_TYPE_READ_WRITE"
      card_sbx_1 = "BINDING_TYPE_READ_WRITE"
      card_stg_1 = "BINDING_TYPE_READ_WRITE"
      card_prd_1 = "BINDING_TYPE_READ_ONLY"
    }
  }
  prd = {
    workspace_name = "card-dap-dbw-prd"
    catalog_bindings = {
      card_prd_1  = "BINDING_TYPE_READ_WRITE"
      card_dr_prd = "BINDING_TYPE_READ_WRITE"
    }
  }
  drprd = {
    workspace_name = "card-dap-dbw-drprd"
    catalog_bindings = {
      card_dr_prd = "BINDING_TYPE_READ_WRITE"
      card_prd_1  = "BINDING_TYPE_READ_WRITE"
    }
  }
  bis = {
    workspace_name = "card-dap-dbw-bis"
    catalog_bindings = {
      card_prd_1                    = "BINDING_TYPE_READ_ONLY"
      card_plat_corp_business       = "BINDING_TYPE_READ_WRITE"
      card_plat_corp_business_l1    = "BINDING_TYPE_READ_WRITE"
      card_plat_credit_operation    = "BINDING_TYPE_READ_WRITE"
      card_plat_credit_operation_l1 = "BINDING_TYPE_READ_WRITE"
      card_plat_marketing           = "BINDING_TYPE_READ_WRITE"
      card_plat_marketing_l1        = "BINDING_TYPE_READ_WRITE"
      card_plat_payment_system      = "BINDING_TYPE_READ_WRITE"
      card_plat_shared              = "BINDING_TYPE_READ_WRITE"
      card_plat_shared_l1           = "BINDING_TYPE_READ_WRITE"
    }
  }
  dmz = {
    workspace_name   = "card-dap-dbw-dmz"
    catalog_bindings = {}
  }
}
