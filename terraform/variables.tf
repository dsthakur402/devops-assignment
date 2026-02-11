variable "kubeconfig_path" {
  description = "Path to kubeconfig file (minikube)"
  type        = string
  default     = "~/.kube/config"
}

variable "namespace" {
  description = "Kubernetes namespace to create resources in"
  type        = string
  default     = "devops-interview"
}
