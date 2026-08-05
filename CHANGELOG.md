# Changelog

All notable changes to avocado-ext-nvidia-container-toolkit are documented in
this file. The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.19.1]

### Added
- Initial release: NVIDIA Container Toolkit 1.19.1 for GPU-in-docker on
  `intel-x86-64-v3` via the Container Device Interface (CDI).
- Ships `nvidia-ctk` + `nvidia-cdi-hook` (sha256-pinned from NVIDIA's prebuilt
  amd64 package), enables CDI in `daemon.json`, and generates the CDI spec at
  boot (`nvidia-cdi-generate.service`).
- CDI mode only — no `libnvidia-container` / `nvidia-container-runtime`.
