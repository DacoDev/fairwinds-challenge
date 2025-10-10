# Kubernetes resources for Fairwinds Challenge Django application

resource "kubernetes_deployment" "fairwinds_challenge" {
  depends_on = [module.eks]

  metadata {
    name = "fairwinds-challenge"
    labels = {
      app = "fairwinds-challenge"
    }
  }

  spec {
    replicas = 3
    revision_history_limit = 0

    selector {
      match_labels = {
        app = "fairwinds-challenge"
      }
    }

    template {
      metadata {
        labels = {
          app = "fairwinds-challenge"
        }
      }

      spec {
        container {
          name  = "django"
          image = var.django_image

          port {
            container_port = 8000
          }

          env {
            name  = "DJANGO_SETTINGS_MODULE"
            value = "fairwinds_challenge.settings"
          }

          env {
            name  = "DEBUG"
            value = "False"
          }

          env {
            name  = "ALLOWED_HOSTS"
            value = "*"
          }

          resources {
            requests = {
              memory = "256Mi"
              cpu    = "250m"
            }
            limits = {
              memory = "512Mi"
              cpu    = "500m"
            }
          }

          liveness_probe {
            http_get {
              path = "/"
              port = 8000
            }
            initial_delay_seconds = 30
            period_seconds        = 10
          }

          readiness_probe {
            http_get {
              path = "/"
              port = 8000
            }
            initial_delay_seconds = 5
            period_seconds        = 5
          }
        }
      }
    }
  }
}

resource "kubernetes_service" "fairwinds_challenge" {
  depends_on = [module.eks]

  metadata {
    name = "fairwinds-challenge-service"
    labels = {
      app = "fairwinds-challenge"
    }
  }

  spec {
    type = "ClusterIP"

    selector = {
      app = "fairwinds-challenge"
    }

    port {
      protocol    = "TCP"
      port        = 80
      target_port = 8000
    }
  }
}

resource "kubernetes_ingress_v1" "fairwinds_challenge" {
  depends_on = [
    helm_release.aws_load_balancer_controller,
    kubernetes_service.fairwinds_challenge
  ]

  metadata {
    name = "fairwinds-challenge-ingress"
    annotations = {
      "alb.ingress.kubernetes.io/scheme"          = "internet-facing"
      "alb.ingress.kubernetes.io/target-type"     = "ip"
      "alb.ingress.kubernetes.io/listen-ports"    = "[{\"HTTP\": 80}]"
      "alb.ingress.kubernetes.io/healthcheck-path" = "/"
    }
  }

  spec {
    ingress_class_name = "alb"

    rule {
      http {
        path {
          path      = "/"
          path_type = "Prefix"

          backend {
            service {
              name = kubernetes_service.fairwinds_challenge.metadata[0].name
              port {
                number = 80
              }
            }
          }
        }
      }
    }
  }
}
