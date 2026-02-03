terraform {
  required_providers {
    proxmox = {
      source  = "telmate/proxmox"
      version = "3.0.2-rc07"
    }
  }

  backend "s3" {
    profile = "minio-lab"       # профиль в .aws/credentials
    bucket  = "terraform-state" # Имя бакета, который ты создал
    key     = "proxmox/terraform.tfstate" # Путь к файлу внутри бакета
    region  = "main"            # Для MinIO можно писать любое слово
    # Новый синтаксис для кастомных эндпоинтов
    endpoints = {
      s3 = "http://localhost:9000"
    }

    # Обязательные параметры для работы с MinIO (не AWS):
    # Новое название для force_path_style
    use_path_style              = true 
    
    skip_credentials_validation = true
    skip_metadata_api_check     = true
    skip_region_validation      = true
    skip_requesting_account_id  = true
    skip_s3_checksum            = true
  }

}

provider "proxmox" {
  pm_api_url          = var.pm_api_url
  pm_api_token_id     = var.pm_api_token_id
  pm_api_token_secret = var.pm_api_token_secret
  pm_tls_insecure     = true
}

