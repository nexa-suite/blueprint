# Structurizr source support

`01-shared/architecture/c4/structurizr/` is the versioned canonical DSL and
generated-workspace location. It contains no Docker runtime definition.

Run the pinned image from the Blueprint root. It receives a disposable copy
of the DSL and listens on loopback.

```bash
(
  set -eu
  workspace_volume="$(docker volume create)"
  trap 'docker volume rm "$workspace_volume" >/dev/null' EXIT
  docker run --rm \
    --mount "type=bind,source=$PWD/01-shared/architecture/c4/structurizr,target=/source,readonly" \
    --mount "type=volume,source=$workspace_volume,target=/workspace" \
    alpine:3.22 sh -ec 'cp -R /source/. /workspace/ && chown -R 65532 /workspace'
  docker run --rm -p 127.0.0.1:9090:8080 \
    --mount "type=volume,source=$workspace_volume,target=/usr/local/structurizr" \
    structurizr/structurizr:2026.06.28 local
)
```

Open http://localhost:9090. Restart the container after editing the DSL.
Validation and exports use the canonical sources through Blueprint tooling.
