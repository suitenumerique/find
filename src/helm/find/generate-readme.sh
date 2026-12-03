#!/usr/bin/env bash

cd "$(dirname -- "${BASH_SOURCE[0]}")" || exit

if ! docker image ls | grep -q readme-generator-for-helm; then
	git clone https://github.com/bitnami/readme-generator-for-helm.git /tmp/readme-generator-for-helm
	docker build -t readme-generator-for-helm:latest /tmp/readme-generator-for-helm
fi
docker run --rm -it -v ./values.yaml:/app/values.yaml -v ./README.md:/app/README.md readme-generator-for-helm:latest readme-generator -v values.yaml -r README.md
