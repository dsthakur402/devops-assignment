**DevOps Interview — Complete Project**

Overview: Terraform manifests and Kubernetes resources to deploy a sample Node.js app on minikube, with Prometheus/Grafana, Elasticsearch/Kibana and Fluentd. The repository contains instructions to run everything locally and a CI workflow for automation.

Quick steps (local, minikube):

1. Start minikube (ensure sufficient resources):

```bash
minikube start --memory=8192 --cpus=4
```

2. Build the app image and load into minikube:

```bash
cd app
docker build -t devops-interview-app:latest .
minikube image load devops-interview-app:latest
cd ..
```

3. Initialize and apply Terraform (uses your kubeconfig at ~/.kube/config):

```bash
cd terraform
terraform init
terraform apply -auto-approve
```

4. Apply Fluentd DaemonSet (collects logs into Elasticsearch):

```bash
kubectl apply -f terraform/manifests/fluentd-daemonset.yaml
```

5. Verify the app:

```bash
# get service external IP (minikube uses tunnel or nodeport mapping)
kubectl get svc -n devops-interview

# curl health endpoint via cluster (replace PORT/IP accordingly)
kubectl port-forward svc/hello-app-svc 8080:80 -n devops-interview &
curl http://localhost:8080/health
```

6. Access Grafana and Kibana:

```bash
# Grafana (port-forward)
kubectl port-forward svc/kube-prometheus-stack-grafana 3000:80 -n devops-interview &
# open http://localhost:3000 (admin/admin)

# Kibana
kubectl port-forward svc/kibana-kibana 5601:5601 -n devops-interview &
# open http://localhost:5601
```

7. Check logs in Kibana: curl the /health endpoint multiple times, then search for "healthy" in Kibana logs.

Notes:
- Terraform outputs/URLs are available via `terraform output` in the `terraform` folder after apply.
- The included GitHub Actions workflow demonstrates how to automate `terraform apply` when a runner has a kubeconfig available in secrets.

Files of interest:
- `terraform/` — Terraform configuration and helm values
- `app/` — Node.js app + Dockerfile
- `terraform/manifests/fluentd-daemonset.yaml` — Fluentd DaemonSet for log collection
- `.github/workflows/terraform.yml` — CI workflow to apply Terraform
