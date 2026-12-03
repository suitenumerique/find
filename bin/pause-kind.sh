#!/bin/sh
set -o errexit

echo "Pausing docker containers running k8s cluster managed with kind"

# Container names are split into one argument each.
# shellcheck disable=SC2046
docker pause $(docker ps --filter 'name=kind-*' --filter status=running --format "{{.Names}}")
