variable "cluster_name" {
  description = "Nombre del cluster kind"
  type        = string
  default     = "local-kind-cluster"
}

variable "host_storage_path" {
  description = "Directorio del host que se montará dentro del nodo Kind (hostPath -> /data). Puede ser relativo al módulo."
  type        = string
  default     = "./kind-storage"
}

variable "kubeconfig_path" {
  description = "Ruta donde se escribirá el kubeconfig generado por kind"
  type        = string
  default     = "./kubeconfig"
}

variable "kind_wait" {
  description = "Tiempo a esperar para que kind reporte listo (ej. 60s)"
  type        = string
  default     = "60s"
}

variable "pv_name" {
  description = "Nombre del PersistentVolume a crear"
  type        = string
  default     = "local-pv"
}

variable "pvc_name" {
  description = "Nombre del PersistentVolumeClaim a crear"
  type        = string
  default     = "local-pvc"
}

variable "storage_size" {
  description = "Tamaño solicitado para PV/PVC"
  type        = string
  default     = "1Gi"
}

variable "storage_class" {
  description = "StorageClass a usar. Si está vacío, se creará con storageClassName: \"\""
  type        = string
  default     = ""
}
