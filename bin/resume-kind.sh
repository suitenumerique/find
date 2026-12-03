#!/bin/sh
set -o errexit

echo "Resuming docker containers running k8s cluster managed with kind"

# Container names are split into one argument each.
# shellcheck disable=SC2046
docker unpause $(docker ps --filter 'name=kind-*' --filter status=paused --format "{{.Names}}")
