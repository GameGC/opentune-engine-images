Prebuilt container images for OpenTune inference engines.

- `ghost-infer.Dockerfile` — ghost-infer v0.6.0 (`b7d9df84c3779aa157ec7d984ff0162d401fafc6`)
- `inference-rs.Dockerfile` — inference.rs commit `b825670a094672271dd66b89f6c6215662098e93`
- `frink.Dockerfile` — frink v0.80.0 (`0efa9a530661eb4b53c597ea07726e970e254987`)
- `tinyllm.Dockerfile` — tinyllm commit `b709d5d656801bd9db30fb176cabee188e3e0a62`
- `llm-asm.Dockerfile` — llm.asm binaries from `ghcr.io/gamegc/llm-asm-gpu-test` without its bundled test model
- `pithos.Dockerfile` — Pithos v0.9.7.1 (`9c8c957dfe372f6e94dbe7b5eb40dff6deb4733a`), CPU with optional OpenCL/Vulkan

The workflow builds and pushes `ghcr.io/gamegc/ghost-infer-gpu`, `ghcr.io/gamegc/inference-rs-gpu`, `ghcr.io/gamegc/frink-gpu`, `ghcr.io/gamegc/tinyllm-gpu`, `ghcr.io/gamegc/llm-asm-gpu` and `ghcr.io/gamegc/pithos-gpu`.
