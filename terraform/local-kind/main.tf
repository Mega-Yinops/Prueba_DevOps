```hcl
terraform {
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.0"
    }
    null = {
      source  = "hashicorp/null"
      version = "~> 3.0"
    }
  }
  required_version = ">= 0.13"
}

provider "local" {}

# Escribir archivo de configuración de kind
resource "local_file" "kind_config" {
  content  = templatefile("${path.module}/templates/kind-config.yaml.tpl", { host_storage = var.host_storage_path })
  filename = "${path.module}/kind-config.yaml"
}

# Asegurar directorio host (intento cross-platform)
resource "null_resource" "ensure_host_storage" {
  provisioner "local-exec" {
    command = <<EOT
if [ -d "${var.host_storage_path}" ]; then
  echo "host storage exists"
else
  mkdir -p "${var.host_storage_path}" || powershell -Command "New-Item -ItemType Directory -Force -Path '${var.host_storage_path}'"
fi
EOT
    interpreter = ["bash", "-c"]
  }
  triggers = {
    host_storage = var.host_storage_path
  }
}

# Crear cluster Kind usando la config
resource "null_resource" "create_kind_cluster" {
  depends_on = [local_file.kind_config, null_resource.ensure_host_storage]

  provisioner "local-exec" {
    command = "kind create cluster --name ${var.cluster_name} --config ${local_file.kind_config.filename} --wait ${var.kind_wait}"
  }

  triggers = {
    cluster_name = var.cluster_name
    kind_config  = sha1(file(local_file.kind_config.filename))
  }
}

# Escribir kubeconfig en disco
resource "null_resource" "write_kubeconfig" {
  depends_on = [null_resource.create_kind_cluster]

  provisioner "local-exec" {
    command     = "kind get kubeconfig --name ${var.cluster_name} > \"${var.kubeconfig_path}\""
    interpreter = ["bash", "-c"]
  }

  triggers = {
    cluster_name    = var.cluster_name
    kubeconfig_path = var.kubeconfig_path
  }
}

# Crear archivos PV/PVC desde templates
resource "local_file" "pv_yaml" {
  content  = templatefile("${path.module}/templates/pv.yaml.tpl", {
    pv_name       = var.pv_name
    storage_size  = var.storage_size
    storage_class = var.storage_class
  })
  filename = "${path.module}/pv.yaml"
}

resource "local_file" "pvc_yaml" {
  content  = templatefile("${path.module}/templates/pvc.yaml.tpl", {
    pvc_name      = var.pvc_name
    storage_size  = var.storage_size
    storage_class = var.storage_class
  })
  filename = "${path.module}/pvc.yaml"
}

# Aplicar manifiestos con kubectl usando el kubeconfig generado
resource "null_resource" "apply_manifests" {
  depends_on = [null_resource.write_kubeconfig, local_file.pv_yaml, local_file.pvc_yaml]

  provisioner "local-exec" {
    command = <<EOT
kubectl --kubeconfig="${var.kubeconfig_path}" apply -f "${local_file.pv_yaml.filename}"
kubectl --kubeconfig="${var.kubeconfig_path}" apply -f "${local_file.pvc_yaml.filename}"
EOT
    interpreter = ["bash", "-c"]
  }

  triggers = {
    pv_yaml_sha  = sha1(file(local_file.pv_yaml.filename))
    pvc_yaml_sha = sha1(file(local_file.pvc_yaml.filename))
    kubeconfig   = fileexists(var.kubeconfig_path) ? sha1(file(var.kubeconfig_path)) : timestamp()
  }
}
```