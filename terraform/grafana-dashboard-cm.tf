resource "kubernetes_config_map" "grafana_dashboard" {
  metadata {
    name      = "grafana-dashboard"
    namespace = kubernetes_namespace.ns.metadata[0].name
    labels = {
      grafana_dashboard = "1"
    }
  }

  data = {
    "devops-dashboard.json" = file("${path.module}/grafana-dashboard.json")
  }
}
