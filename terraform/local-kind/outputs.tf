output "cluster_name" {
  description = "Nombre del cluster kind creado"
  value       = var.cluster_name
}

output "kubeconfig_path" {
  description = "Ruta al kubeconfig generado por kind"
  value       = var.kubeconfig_path
}
