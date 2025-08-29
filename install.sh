#!/bin/bash

# Установка кластера Kubernetes в Yandex Cloud
cd terraform_k8s || exit 1
echo "=== Установка кластера Kubernetes ==="
terraform apply -auto-approve || exit 1

# Регистрация кластер локально
echo "=== Регистрация кластер локально ==="
yc managed-kubernetes cluster get-credentials k8s-otus --external --force || exit 1

# Установка Helm чарта GitLab
cd .. || exit 1
echo "=== Установка Helm чарта GitLab ==="
helm repo add gitlab https://charts.gitlab.io/
helm repo update
helm install gitlab gitlab/gitlab -f ./gitlab/gitlab-all-values.yaml || exit 1

# Вывод root пароля для GitLab
echo "=== root пароль для GitLab ==="
kubectl get secret gitlab-gitlab-initial-root-password -o jsonpath='{.data.password}' | base64 -d ; echo