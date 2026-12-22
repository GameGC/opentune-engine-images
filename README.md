Prebuilt CUDA images for OpenTune GGUF engines.

- `ghost-infer.Dockerfile` — ghost-infer v0.6.0 (`b7d9df84c3779aa157ec7d984ff0162d401fafc6`)
- `inference-rs.Dockerfile` — inference.rs commit `a5aa946283755653596acb0b14f4b2a71243dc2a`
- `frink.Dockerfile` — frink v0.80.0 (`0efa9a530661eb4b53c597ea07726e970e254987`)

The workflow builds and pushes `ghcr.io/gamegc/ghost-infer-gpu`, `ghcr.io/gamegc/inference-rs-gpu` and `ghcr.io/gamegc/frink-gpu`.
