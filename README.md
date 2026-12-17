# ONNX Runtime 1.31.1 for Jetson Orin (JetPack 6)

This repo has a prebuilt **ONNX Runtime 1.31.1** for NVIDIA Jetson Orin on **JetPack 6.1 / L4T r36.4**:

- Hardware and toolchain: aarch64, sm_87, CUDA 12.6, cuDNN 9.3, TensorRT 10.3.
- Execution providers: the **CUDA** and **TensorRT** providers, plus the CPU provider.

There was no public build of a recent ONNX Runtime with GPU support for JetPack 6. The Jetson AI Lab wheels stop at 1.24, and PyPI's aarch64 wheels target CUDA 13 without sm_87. This build exposes the 1.31 C API (ORT_API_VERSION 31).

## Download

See [Releases](../../releases). `onnxruntime-linux-aarch64-cuda-jp6-1.31.1.tgz`:

| file | size | sha256 |
|---|---|---|
| archive | 82001949 | `2f58003a393f89efafcb398a5d7b6b0c421e57cccb70cd3ae1e8a3ea62af5816` |
| lib/libonnxruntime.so.1.31.1 | 30645696 | `2249ee9357e4df6e6a6f2fe29dfcb424ae54e44fa46ddd400eec00900d44033b` |
| lib/libonnxruntime_providers_shared.so | 8168 | `50b0b8745aa32215b54ec0b0b51e064227376d96d88f2454d4c74a5abccdaed6` |
| lib/libonnxruntime_providers_cuda.so | 136241264 | `f6ec389666bd0ac4c7ef71876a7b7be4396b22fe3b932a5ad0641fe699f69122` |
| lib/libonnxruntime_providers_tensorrt.so | 1168008 | `cbfc79465a7d5e88929b87705d8937afcc6a102c8e8186a2585bf89b2f6a71ca` |

The archive also contains ONNX Runtime's `LICENSE`, `ThirdPartyNotices.txt`, `VERSION_NUMBER` and `SHA256SUMS`.

**Telemetry is compiled out** (`onnxruntime_USE_TELEMETRY=OFF`): no Microsoft 1DS telemetry code or collector endpoint is in any library. The first upload (archive sha256 `ef05b3e3…ac451e8`) had 1DS compiled in and is withdrawn; see `PROVENANCE.md`.

**No NVIDIA libraries are bundled.** The providers link against the CUDA, cuBLAS, cuDNN and TensorRT already installed by JetPack 6 (`libcudart.so.12`, `libcublas(Lt).so.12`, `libcudnn.so.9`, `libnvinfer.so.10`, `libnvonnxparser.so.10`). `libonnxruntime.so` has `RUNPATH $ORIGIN`, so keep the four libraries in one directory. The highest GLIBC symbol version required is 2.34.

Status: built and checked statically (ELF aarch64, NEEDED lists, 307 sm_87 cubins, no host library paths; see `verify.txt`). **The first on-device run is still pending.** This README will be updated with the result.

## How it was built

It was cross-compiled on an x86_64 Linux host in Docker. Nothing was compiled on a Jetson.

- `docker/Dockerfile` builds an Ubuntu 22.04 image containing:
  - an aarch64 GCC 11.4 / glibc 2.35 cross toolchain;
  - the x86_64 `nvcc` 12.6.68;
  - the JetPack r36.4 arm64 `.deb`s from `repo.download.nvidia.com`, unpacked into a sysroot. Their sha256 values are in `jetpack-debs.sha256`.
- `docker/aarch64-jetson.cmake` is the CMake toolchain file.
- `build.sh` runs the steps: `image`, `source` (clones ONNX Runtime at tag v1.31.1, commit `6af1a932e2286d5c58166085d24c68783033edee`), `start`, `package` and `verify`.
- `build-ort-jetson.sh` holds the build flags, the cudnn-frontend CUDA 12.6 handling, and the packaging step.
- `PROVENANCE.md` is the full record: commits, image IDs, deb hashes, exact `build.py`/CMake flags, patch texts and hashes, and verification output.

## Patches against ONNX Runtime v1.31.1 (CUDA 12.6 compatibility)

ONNX Runtime 1.31 assumes some CUDA 12.8 features. JetPack 6 ships CUDA 12.6 with CCCL 2.5.0. Three small source patches are needed:

1. `ort-cuda126-cccl25-bitcast.patch`: CCCL 2.5 has no `cuda::std::bit_cast`. In `core/providers/cuda/atomic/common.cuh` it is replaced with a `static_cast` between integral types of the same width, which produces identical bits.
2. `ort-cuda126-fp4-gemv-maxm.patch`: `kFp4ScalarGemvMaxM` is used outside its CUDA ≥ 12.8 guard. This patch defines it in the `#else` branch.
3. `ort-cuda126-moe-e8m0.patch`: the FP8 × MXFP4 MoE kernel uses `__nv_fp8_e8m0`, which needs CUDA 12.8. It is now compiled only when `ENABLE_FP4` is set. Otherwise it throws a clear error.

In addition, the cudnn-frontend experimental engines that call the CUDA 12.8-only `cudaLibrary*` API are stubbed out. ONNX Runtime 1.31.1 never requests that heuristic mode (see PROVENANCE.md). FP4 QMoE is off.

These patches only affect FP4/MoE kernels and integer atomics. All other operators, including the contrib ops, are unchanged.

## License

ONNX Runtime is © Microsoft and MIT-licensed; its `LICENSE` and `ThirdPartyNotices.txt` ship inside the archive. The scripts and patches in this repo are released under the MIT license (`LICENSE`). NVIDIA software is not redistributed here; the Dockerfile downloads it from NVIDIA's repository at build time, subject to NVIDIA's terms.
