#!/bin/bash
set -euo pipefail

export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y ca-certificates curl

curl -sfL https://get.k3s.io | INSTALL_K3S_CHANNEL=stable sh -s - server --disable=traefik --disable=servicelb --write-kubeconfig-mode 600

cat > /opt/hello-web.yaml <<'MANIFEST'
apiVersion: v1
kind: ConfigMap
metadata:
  name: hello-web-content
data:
  index.html: |
    <!doctype html>
    <html lang="en">
    <head><meta charset="utf-8"><title>Telekom Cloud Demo</title></head>
    <body><h1>Hello Deutsche Telekom!</h1></body>
    </html>
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: hello-web
spec:
  replicas: 3
  selector:
    matchLabels:
      app: hello-web
  template:
    metadata:
      labels:
        app: hello-web
    spec:
      containers:
        - name: nginx
          image: nginx:alpine
          ports:
            - name: http
              containerPort: 80
          resources:
            requests:
              cpu: 25m
              memory: 32Mi
            limits:
              cpu: 100m
              memory: 128Mi
          readinessProbe:
            httpGet:
              path: /
              port: http
            initialDelaySeconds: 2
            periodSeconds: 5
          livenessProbe:
            httpGet:
              path: /
              port: http
            initialDelaySeconds: 10
            periodSeconds: 10
          volumeMounts:
            - name: web-content
              mountPath: /usr/share/nginx/html/index.html
              subPath: index.html
              readOnly: true
      volumes:
        - name: web-content
          configMap:
            name: hello-web-content
---
apiVersion: v1
kind: Service
metadata:
  name: hello-web
spec:
  type: NodePort
  selector:
    app: hello-web
  ports:
    - name: http
      port: 80
      targetPort: http
      nodePort: 30080
MANIFEST

for attempt in $(seq 1 60); do
  if /usr/local/bin/k3s kubectl get nodes >/dev/null 2>&1; then
    /usr/local/bin/k3s kubectl apply -f /opt/hello-web.yaml
    /usr/local/bin/k3s kubectl rollout status deployment/hello-web --timeout=180s
    exit 0
  fi
  sleep 5
done

echo "k3s did not become ready; inspect /var/log/cloud-init-output.log" >&2
exit 1
