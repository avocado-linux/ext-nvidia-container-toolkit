# avocado-ext-nvidia-container-toolkit

NVIDIA Container Toolkit **1.19.1** for running discrete NVIDIA GPU workloads in
Docker containers on x86-64, using the **Container Device Interface (CDI)**.

Supported target: `intel-x86-64-v3`.

## How it works (CDI, not the legacy runtime)

Because Avocado's Docker is **moby 25** (CDI-capable), this extension uses CDI —
the modern, `libnvidia-container`-free path:

1. Ships `nvidia-ctk` + `nvidia-cdi-hook` (extracted from NVIDIA's prebuilt
   `nvidia-container-toolkit-base` amd64 package, sha256-pinned).
2. Enables CDI in the Docker daemon via `/etc/docker/daemon.json`
   (`{"features":{"cdi":true}}` — CDI is opt-in on moby 25, default on 27+).
3. `nvidia-cdi-generate.service` runs at boot and writes
   `/var/run/cdi/nvidia.yaml` (`nvidia-ctk cdi generate --mode=nvml`). The spec
   is host-specific (driver lib paths, `/dev/nvidia*`) so it is regenerated
   every boot, never baked into the image.

Then containers get the GPU with:

```bash
docker run --rm --device nvidia.com/gpu=all docker.io/nvidia/cuda:<tag> nvidia-smi
```

`--device nvidia.com/gpu=all` (CDI) — **not** `--gpus all`, which would require
the legacy `nvidia-container-runtime`. No `libnvidia-container` or
`nvidia-container-runtime` is installed.

## Dependencies

- **Base image NVIDIA driver** — `nvidia.ko`, `libcuda`, `libnvidia-ml`,
  `nvidia-modprobe`, `/dev/nvidia*` (the `packagegroup-avocado-nvidia-gpu` set on
  the Avocado Intel x86-64 build).
- **Docker** — `avocado-ext-docker` (moby 25+). This extension owns
  `/etc/docker/daemon.json`; do not pair it with another extension that also
  ships that file.

## Verify

```console
$ systemctl status nvidia-cdi-generate.service      # active (exited)
$ nvidia-ctk cdi list                               # nvidia.com/gpu=all, =0, ...
$ docker run --rm --device nvidia.com/gpu=all docker.io/nvidia/cuda:12.6.3-base-ubuntu24.04 nvidia-smi
```

## Rollout

Local-first extension. Promoting to a published extension requires creating its
repo, enabling the reusable CI workflow, and provisioning publish secrets/OIDC.
