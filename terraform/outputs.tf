output "app_service_name" {
  value = kubernetes_service.app_svc.metadata[0].name
}

output "namespace" {
  value = kubernetes_namespace.ns.metadata[0].name
}

output "grafana_release" {
  value = helm_release.kube_prometheus_stack.name
}

output "elasticsearch_release" {
  value = helm_release.elasticsearch.name
}
