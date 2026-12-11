#!/usr/bin/env bash
set -euo pipefail
TEAM=$(cd "$(dirname "$0")/.." && pwd)
cd "$TEAM"
mkdir -p results/baseline
INPUT=$(realpath "${1:?Usage: bash env/run-baseline.sh /absolute/path/to/materials}")
cd "$TEAM"
(
  set -eu
  (cd "$INPUT" && sha256sum -c "$TEAM/env/materials.sha256")
  run=$(mktemp -d "$TEAM/results/baseline/$(date -u +%Y%m%dT%H%M%SZ)-XXXX")
  printf '本次记录 %s\n' "$run"
  cid=$(docker create --platform linux/amd64 --network none \
    --mount "type=bind,src=$INPUT/src.tgz,dst=/inputs/src.tgz,readonly" \
    --mount "type=bind,src=$TEAM/env/test.sh,dst=/inputs/test.sh,readonly" \
    -e SRC=/src -w /src --entrypoint bash group03-mruby-baseline:1 -c 'exec sleep infinity')
  trap 'docker rm -f "$cid" >/dev/null' EXIT
  docker start "$cid" >/dev/null
  docker inspect --format '{{.Image}}' "$cid" > "$run/image-id.txt"
  stage() {
    local name=$1 rc=0
    shift
    printf '%q ' "$@" > "$run/$name.command"
    printf '\n' >> "$run/$name.command"
    docker exec "$cid" "$@" > "$run/$name.log" 2>&1 || rc=$?
    printf '%s\n' "$rc" > "$run/$name.exit"
    tail -n 12 "$run/$name.log"
    return "$rc"
  }
  stage extract bash -ec 'tar -xzf /inputs/src.tgz -C /src && test -f /src/mruby/Rakefile'
  # Use the compiler defaults of the mruby project rather than the image flags for fuzz builds.
  project_env=(env -u CC -u CXX -u CCC -u CFLAGS -u CXXFLAGS)
  stage build "${project_env[@]}" bash -ec 'cd /src/mruby && rake'
  stage test "${project_env[@]}" bash /inputs/test.sh
)
