#!/usr/bin/env bash
set -euo pipefail
TEAM=$(cd "$(dirname "$0")/.." && pwd)
cd "$TEAM"
mkdir -p results/baseline
BASE=$(sed -n 's/^base_image=//p' env/versions.txt)
(
  set -eo pipefail
  docker pull --platform linux/amd64 "$BASE"
  docker image inspect "$BASE" --format '{{.Os}}/{{.Architecture}} {{json .RepoDigests}}' > env/base-image.txt
  docker build --platform linux/amd64 --build-arg BASE="$BASE" \
    -t group03-mruby-baseline:1 env/image 2>&1 | tee results/baseline/image-build.log
  docker image inspect group03-mruby-baseline:1 --format '{{.Id}}' > env/baseline-image-id.txt
  docker run --rm --network none --platform linux/amd64 --entrypoint bash \
    group03-mruby-baseline:1 -ec 'cat /etc/os-release; uname -m; gcc --version; ruby -v; rake --version; bison --version; dpkg-query -W build-essential ruby rake bison git' \
    > env/container-tools.txt
)
