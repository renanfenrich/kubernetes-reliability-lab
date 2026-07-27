SHELL := /usr/bin/env bash
.DEFAULT_GOAL := help

CLUSTER_NAME := reliability-lab
KIND_CONTEXT := kind-$(CLUSTER_NAME)
IMAGE := local/reliability-api:0.1.0
GO_IMAGE := public.ecr.aws/docker/library/golang:1.26.5-alpine3.23
INGRESS_CHART_VERSION := 4.15.1
METRICS_SERVER_CHART_VERSION := 3.13.1
OBSERVABILITY_CHART_VERSION := 87.19.2
TRIVY_IMAGE := ghcr.io/aquasecurity/trivy:0.67.2
SYFT_IMAGE := ghcr.io/anchore/syft:v1.38.0

.PHONY: help prerequisites cluster-create cluster-delete build lint test security-scan sbom \
	helm-lint manifest-validate addons-install install observability-install \
	scenario-run scenario-cleanup smoke-test validate

help:
	@echo "prerequisites cluster-create cluster-delete build lint test security-scan sbom"
	@echo "helm-lint manifest-validate install observability-install scenario-run scenario-cleanup smoke-test validate"

prerequisites:
	@./scripts/check-prerequisites.sh

cluster-create: prerequisites
	@if kind get clusters | grep -qx "$(CLUSTER_NAME)"; then \
		echo "kind cluster $(CLUSTER_NAME) already exists"; \
	else \
		kind create cluster --name "$(CLUSTER_NAME)" --config cluster/kind-config.yaml; \
	fi
	@kubectl config use-context "$(KIND_CONTEXT)" >/dev/null

cluster-delete:
	@if kind get clusters | grep -qx "$(CLUSTER_NAME)"; then \
		kind delete cluster --name "$(CLUSTER_NAME)"; \
	else \
		echo "kind cluster $(CLUSTER_NAME) does not exist"; \
	fi

build:
	docker build --tag "$(IMAGE)" .

lint:
	docker run --rm --volume "$(CURDIR):/src" --workdir /src "$(GO_IMAGE)" \
		sh -c 'test -z "$$(gofmt -l .)" && go vet ./...'
	bash -n scripts/*.sh

test:
	docker run --rm --volume "$(CURDIR):/src" --workdir /src "$(GO_IMAGE)" go test ./...

helm-lint:
	helm lint charts/reliability-lab

manifest-validate:
	helm template reliability-lab charts/reliability-lab --namespace reliability-lab | \
		kubeconform -strict -summary
	@for values in scenarios/*/values.yaml; do \
		echo "validating $$values"; \
		helm template reliability-lab charts/reliability-lab --namespace reliability-lab \
			--values charts/reliability-lab/values.yaml --values "$$values" | \
			kubeconform -strict -summary; \
	done
	kubeconform -strict -summary -ignore-missing-schemas observability/manifests
	@helm repo add prometheus-community https://prometheus-community.github.io/helm-charts --force-update >/dev/null
	helm template observability prometheus-community/kube-prometheus-stack \
		--version "$(OBSERVABILITY_CHART_VERSION)" --namespace observability \
		--values observability/values.yaml | \
		kubeconform -strict -summary -ignore-missing-schemas

security-scan: build
	@mkdir -p build/trivy-cache
	docker run --rm --volume "$(CURDIR):/work" --volume "$(CURDIR)/build/trivy-cache:/root/.cache/trivy" "$(TRIVY_IMAGE)" \
		fs --scanners vuln,secret,misconfig --helm-kube-version 1.34.0 \
		--ignorefile /work/.trivyignore.yaml --skip-dirs /work/build --exit-code 1 /work
	docker run --rm --volume /var/run/docker.sock:/var/run/docker.sock --volume "$(CURDIR)/build/trivy-cache:/root/.cache/trivy" "$(TRIVY_IMAGE)" \
		image --severity HIGH,CRITICAL --ignore-unfixed --exit-code 1 "$(IMAGE)"

sbom: build
	@mkdir -p build
	docker run --rm --volume /var/run/docker.sock:/var/run/docker.sock "$(SYFT_IMAGE)" \
		"$(IMAGE)" -o spdx-json > build/sbom.spdx.json

addons-install:
	@./scripts/ensure-local-context.sh
	helm repo add ingress-nginx https://kubernetes.github.io/ingress-nginx --force-update
	helm repo add metrics-server https://kubernetes-sigs.github.io/metrics-server/ --force-update
	helm upgrade --install ingress-nginx ingress-nginx/ingress-nginx \
		--version "$(INGRESS_CHART_VERSION)" --namespace ingress-nginx --create-namespace \
		--values cluster/addons/ingress-values.yaml --wait --timeout 5m
	helm upgrade --install metrics-server metrics-server/metrics-server \
		--version "$(METRICS_SERVER_CHART_VERSION)" --namespace kube-system \
		--values cluster/addons/metrics-server-values.yaml --wait --timeout 3m

install: build
	@./scripts/ensure-local-context.sh
	kind load docker-image "$(IMAGE)" --name "$(CLUSTER_NAME)"
	@$(MAKE) addons-install
	helm upgrade --install reliability-lab charts/reliability-lab \
		--namespace reliability-lab --create-namespace --wait --timeout 3m

observability-install:
	@./scripts/ensure-local-context.sh
	@./scripts/check-observability-prerequisites.sh
	helm repo add prometheus-community https://prometheus-community.github.io/helm-charts --force-update
	helm upgrade --install observability prometheus-community/kube-prometheus-stack \
		--version "$(OBSERVABILITY_CHART_VERSION)" --namespace observability --create-namespace \
		--values observability/values.yaml --wait --timeout 10m
	kubectl apply --filename observability/manifests

scenario-run:
	@./scripts/scenario.sh run "$(SCENARIO)"

scenario-cleanup:
	@./scripts/scenario.sh cleanup "$(SCENARIO)"

smoke-test:
	@./scripts/smoke-test.sh

validate: lint test helm-lint manifest-validate
