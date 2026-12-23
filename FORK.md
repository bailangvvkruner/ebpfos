# eBPFOS source-only fork

This repository is a source-only fork of
[`eunomia-bpf/ebpfos`](https://github.com/eunomia-bpf/ebpfos).

## What is included

- All source, docs, tests, examples, runtime, compiler tools and Lean proofs.
- The original submodules:
  - `kernel` — eBPFOS's patched Linux 7.1.8
    (`eunomia-bpf/ebpfos-linux`, branch `ebpfos/v7.1.8`).
  - `paper` — the paper source (`yunwei37/ebpfos-paper`).
- A new `linux-upstream` submodule pointing at the latest stable
  upstream Linux release (`torvalds/linux`).

The huge experiment records, archives and results from the upstream
repository (`experiments/`, `archive/`, `results/`) are intentionally
not included so the repository itself stays at a few tens of megabytes.

## Latest Linux kernel

`.github/workflows/update-linux-kernel.yml` runs daily (and can be
triggered manually) to resolve the newest stable tag of
`torvalds/linux` and advance the `linux-upstream` submodule pointer.
Only the pointer is stored here; the kernel source itself is fetched
on demand:

```sh
git clone --recurse-submodules https://github.com/bailangvvkruner/ebpfos.git
# or, in an existing clone:
git submodule update --init --depth 1 linux-upstream
git submodule update --init --depth 1 kernel
```

`scripts/update-linux-upstream.sh` prints the current latest tag and
commit and is used by the workflow.
