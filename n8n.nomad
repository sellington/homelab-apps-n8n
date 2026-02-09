variable update {
  type = bool
  default = false
}
job "n8n" {
  datacenters = ["homelab"]
  type        = "service"

  group "app" {
    count = 1

    network {
      port "http" {
        to = 5678
      }
    }

    task "n8n" {
      driver = "docker"

      config {
        image = "n8nio/n8n@sha256:a2e51a9b96070acec18d378c04fa1a6711213b77f2b9e1f62fa0253e63c04462"
        force_pull = var.update
        ports = ["http"]
        volumes = [
          "/mnt/storage/n8n:/home/node/.n8n",
          "/var/run/docker.sock:/var/run/docker.sock:ro"
        ]
      }

      env {
        N8N_BASIC_AUTH_ACTIVE = "true"
        N8N_BASIC_AUTH_USER = "admin"
        N8N_BASIC_AUTH_PASSWORD = "ModernTimes1!"
        DB_TYPE = "sqlite"
        DB_SQLITE_DATABASE = "/home/node/.n8n/database.sqlite"
        DB_SQLITE_POOL_SIZE = "3"
        N8N_HOST = "n8n.sellingtron.com"
        N8N_PORT = "5678"
        N8N_PROTOCOL = "https"
        WEBHOOK_URL = "https://n8n.sellingtron.com/"
        N8N_METRICS = "true"
        N8N_LOG_LEVEL = "info"
        N8N_PERSONALIZATION_ENABLED = "false"
        N8N_VERSION_NOTIFICATIONS_ENABLED = "true"
        N8N_DIAGNOSTICS_ENABLED = "false"
        N8N_RUNNERS_ENABLED = "true"
        N8N_BLOCK_ENV_ACCESS_IN_NODE = "false"
        N8N_ENFORCE_SETTINGS_FILE_PERMISSIONS = "true"
        GENERIC_TIMEZONE = "America/Los_Angeles"
      }

      service {
        name = "n8n"
        port = "http"
        tags = [
          "traefik.enable=true",
          "traefik.http.routers.n8n.rule=Host(`n8n.sellingtron.com`)",
          "traefik.http.routers.n8n.entrypoints=websecure",
          "traefik.http.routers.n8n.tls.certresolver=letsencrypt"
        ]
        check {
          type     = "http"
          path     = "/healthz"
          interval = "60s"
          timeout  = "15s"
        }
      }

      resources {
        cpu    = 1000
        memory = 1024
      }
    }
  }
}
