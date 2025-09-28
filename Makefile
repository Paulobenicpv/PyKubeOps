REGISTRY ?= ${ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com
IMAGE    ?= $(REGISTRY)/k8s-python-starter
TAG      ?= $(shell git rev-parse --short HEAD 2>/dev/null || echo dev)

.PHONY: build push dev hml prod test fmt lint k8s-verify

build:
	docker build -t $(IMAGE):$(TAG) .

push: build
	docker push $(IMAGE):$(TAG)

test:
	python -m pip install -r app/requirements.txt pytest
	pytest -q

dev:
	kubectl apply -k deploy/overlays/dev

hml:
	kubectl apply -k deploy/overlays/hml

prod:
	kubectl apply -k deploy/overlays/prod

k8s-verify:
	kubectl kustomize deploy/base | kubeval --strict --ignore-missing-schemas
