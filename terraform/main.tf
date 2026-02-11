resource "kubernetes_namespace" "ns" {
  metadata {
    name = var.namespace
  }
}

resource "kubernetes_config_map" "app_config" {
  metadata {
    name      = "app-config"
    namespace = kubernetes_namespace.ns.metadata[0].name
  }
  data = {
    GREETING = "Hello from DevOps Interview!"
  }
}

resource "kubernetes_deployment" "app" {
  metadata {
    name      = "hello-app"
    namespace = kubernetes_namespace.ns.metadata[0].name
    labels = {
      app = "hello-app"
    }
  }

  spec {
    replicas = 3
    selector {
      match_labels = {
        app = "hello-app"
      }
    }

    template {
      metadata {
        labels = {
          app = "hello-app"
        }
        annotations = {
          "prometheus.io/scrape" = "true"
          "prometheus.io/path"   = "/metrics"
          "prometheus.io/port"   = "8080"
        }
      }

      spec {
        container {
          name  = "hello-app"
          image = "devops-interview-app:latest"
          port {
            container_port = 8080
          }
          env {
            name = "GREETING"
            value_from {
              config_map_key_ref {
                name = kubernetes_config_map.app_config.metadata[0].name
                key  = "GREETING"
              }
            }
          }
          resources {
            limits = {
              cpu    = "500m"
              memory = "256Mi"
            }
            requests = {
              cpu    = "200m"
              memory = "128Mi"
            }
          }
        }
      }
    }
  }
}

resource "kubernetes_service" "app_svc" {
  metadata {
    name      = "hello-app-svc"
    namespace = kubernetes_namespace.ns.metadata[0].name
  }

  spec {
    selector = {
      app = kubernetes_deployment.app.metadata[0].labels["app"]
    }
    port {
      port        = 80
      target_port = 8080
      protocol    = "TCP"
    }
    type = "LoadBalancer"
  }
}

resource "kubernetes_horizontal_pod_autoscaler" "app_hpa" {
  metadata {
    name      = "hello-app-hpa"
    namespace = kubernetes_namespace.ns.metadata[0].name
  }

  spec {
    max_replicas = 6
    min_replicas = 3
    scale_target_ref {
      kind       = "Deployment"
      name       = kubernetes_deployment.app.metadata[0].name
      api_version = "apps/v1"
    }
    target_cpu_utilization_percentage = 70
  }
}

/*
  Install Prometheus & Grafana via Helm
*/
resource "helm_release" "kube_prometheus_stack" {
  name       = "kube-prometheus-stack"
  repository = "https://prometheus-community.github.io/helm-charts"
  chart      = "kube-prometheus-stack"
  namespace  = kubernetes_namespace.ns.metadata[0].name
  version    = "45.6.0"

  values = [file("${path.module}/values/prometheus-values.yaml")]
}

resource "helm_release" "elasticsearch" {
  name       = "elasticsearch"
  repository = "https://helm.elastic.co"
  chart      = "elasticsearch"
  namespace  = kubernetes_namespace.ns.metadata[0].name
  version    = "7.17.0"
  values = [file("${path.module}/values/elasticsearch-values.yaml")]
}

resource "helm_release" "kibana" {
  name       = "kibana"
  repository = "https://helm.elastic.co"
  chart      = "kibana"
  namespace  = kubernetes_namespace.ns.metadata[0].name
  version    = "7.17.0"
  values = [file("${path.module}/values/kibana-values.yaml")]
}

/* Fluentd DaemonSet applied as manifest file referenced in README; kept in manifests/ for clarity */
