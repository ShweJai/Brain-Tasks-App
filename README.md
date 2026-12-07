# Brain Tasks App – React app on AWS EKS with CodeBuild and CodePipeline

The pre-built React (Vite) app in `dist/` runs in an Nginx container on **port 3000**. **CodePipeline** pulls from GitHub, **CodeBuild** builds the image and pushes it to **Amazon ECR**, and the pipeline's **EKS deploy stage** applies the Kubernetes manifests. Logs go to **CloudWatch Logs**.

## Live

| | |
|---|---|
| App (Kubernetes LoadBalancer) | http://a47e3305185f147efab9fdbd865f9fab-453ffb026811789f.elb.us-east-1.amazonaws.com:3000 |
| LoadBalancer ARN | `arn:aws:elasticloadbalancing:us-east-1:379269295894:loadbalancer/net/a47e3305185f147efab9fdbd865f9fab/453ffb026811789f` |
| ECR image | `379269295894.dkr.ecr.us-east-1.amazonaws.com/brain-tasks-app` |

## Repository layout

| Path | What it is |
|---|---|
| `dist/` | Pre-built React app |
| `Dockerfile`, `nginx.conf` | Non-root Nginx serving `dist/` on port 3000, SPA routing, `/healthz` |
| `.dockerignore`, `.gitignore` | Keep the image and the repo clean |
| `k8s/` | Namespace, Deployment (2 replicas, probes, limits), Service (AWS NLB) |
| `buildspec.yml` | CodeBuild commands |
| `infra/` | Terraform for ECR, CodeBuild, CodePipeline, IAM, EKS access entry, log groups |

## 1. Docker

```bash
docker build -t brain-tasks .
docker run -d -p 3000:3000 brain-tasks
curl http://localhost:3000/healthz   # ok
```

## 2. Registry

Amazon ECR repository `brain-tasks-app`, scan on push, keeps the last 10 images. Tags: short commit SHA and `latest`.

## 3. Kubernetes (EKS)

Cluster `devops-eks` (us-east-1). Confirm it is running:

```bash
aws eks describe-cluster --name devops-eks --query cluster.status   # ACTIVE
aws eks update-kubeconfig --region us-east-1 --name devops-eks
kubectl get nodes
```

## 4. CodeBuild

Project `brain-tasks-app`: managed image `aws/codebuild/amazonlinux-x86_64-standard:5.0`, privileged mode for Docker, commands in `buildspec.yml`:

| Phase | Commands |
|---|---|
| pre_build | Log in to ECR, compute the image tag from the commit SHA |
| build | `docker build`, run the container and check `/healthz` and the page title |
| post_build | Push both tags; render `deploy/app.yaml` (namespace + deployment with the new image + service) |

## 5. CodePipeline

Pipeline `brain-tasks-app` (V2):

| Stage | Action |
|---|---|
| Source | GitHub `ShweJai/Brain-Tasks-App`, branch `main`, via an AWS CodeConnections connection |
| Build | CodeBuild project `brain-tasks-app` |
| Deploy | Amazon EKS deploy action: `kubectl apply` of `deploy/app.yaml` to `devops-eks` |

Every push to `main` runs the pipeline.

Set up from scratch:

```bash
cd infra
terraform init && terraform apply
# Approve the GitHub connection once: Console > Developer Tools > Settings > Connections
```

## 6. Monitoring – CloudWatch Logs

| Log group | What is in it |
|---|---|
| `/aws/codebuild/brain-tasks-app` | Build logs |
| `/aws/codepipeline/brain-tasks-app` | EKS deploy action logs |
| `/aws/eks/devops-eks/cluster` | EKS control plane (api, audit, authenticator) |
| `/aws/containerinsights/devops-eks/application` | Application (container) logs via the CloudWatch Observability add-on |

## Screenshots

See [`screenshots/`](screenshots/).
