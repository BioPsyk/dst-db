#!/usr/bin/env bash

set -euo pipefail

script_dir="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
project_dir=$(dirname "$script_dir")

cd "${project_dir}"

version=$(cat "./VERSION")

echo ">> Publishing docker image ${version}"

echo "-- Building"
nix build .#dockerImage

echo "-- Loading image"
docker load < ./result

image_id=$(docker images -q "biopsyk/dst-db:${version}")
git_branch=$(git rev-parse --abbrev-ref HEAD)

if [ "${git_branch}" != "master" ]; then
  version="${version}-${git_branch}"
fi

echo "-- Pushing ${version}"

docker image tag "${image_id}" "biopsyk/dst-db:${version}"
docker image push "biopsyk/dst-db:${version}"

if [ "${git_branch}" == "master" ]; then
  echo "-- Pushing latest"
  docker image tag "biopsyk/dst-db:${version}" "biopsyk/dst-db:latest"
  docker image push "biopsyk/dst-db:latest"
fi
