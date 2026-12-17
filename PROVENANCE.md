# PROVENANCE — onnxruntime-linux-aarch64-cuda-jp6-1.31.1.tgz (WSL cross-compile)

Built 2026-12-16/17 (CST) on WSL2 x86_64 in Docker; no GitHub Actions, nothing run on the Jetson.
Recipe: `~/work/ort-xbuild/build.sh` (`image` / `source` / `start` / `package` / `verify` / `clean`).

## Artifact

```
ef05b3e3cc9953b44536adbdcef4f1f7fa9ca05e2f0ef57519e14ad73ac451e8  onnxruntime-linux-aarch64-cuda-jp6-1.31.1.tgz
```
Path: `~/work/ort-xbuild/out/onnxruntime-linux-aarch64-cuda-jp6-1.31.1.tgz` (layout and deterministic tar from the CI's
`scripts/build-ort-jetson.sh package`, run unchanged except the pipefail fix below).

Full build log: `~/work/ort-xbuild/build.log` (kept; all six container runs appended, see "Run history").
```
c36d2f89c2e0ed03af3f8635d2b6d3a3fc8483b1d00ea7b6b5d0380c216efa74  build.log
```

## Source

- ONNX Runtime tag `v1.31.1` = commit `6af1a932e2286d5c58166085d24c68783033edee` (tag resolved with `git ls-remote`
  and compared before checkout; `VERSION_NUMBER` = 1.31.1; submodules `--recursive --depth 1`).
- cudnn-frontend: ORT's own pin, `cmake/deps.txt:61` = `v1.27.0.zip;1e4c9a464d3437e388ab0163f3be068dba783c08`.
- CCCL: no FetchContent; the CUDA 12.6 toolkit's CCCL 2.5.0 (`CCCL_VERSION 2005000`) in both the aarch64 target and the
  x86_64 host include dirs.
- CI reference: heycode `origin/ci/ort-jetson-cuda126` @ `bfcd101c2de7ec6af45787cc288e901ac9a3f5d5`
  (`scripts/build-ort-jetson.sh` copied to `build-ort-jetson.sh`; original sha256
  `29cf5f84638f3f0a44a93dc7cf6e06cee02007d4a3c24246ea9613f2670d662d`, local copy after the 1-line fix
  `9cec23903de0457d1016420b6b1235980de09f5561d77314d87e9bbfe802a835`).

## Images

- Build image `ort-jetson-cross:jp61`: `sha256:8e1e8512c8106aff4252092243795ee4bf901134164e45fe23bf25229c807e79`
  (built 2026-12-14 from `docker/Dockerfile`, sha256 `18cc4cc6bea8e07d259c7b728c531eb576136dd46d8d51f5109cdb4263baad7e`).
  Base: `ubuntu:22.04` (not retained locally by tag; base rootfs layer diff-id
  `sha256:af272fa34b9eaf77b9456d49daa4d157829b4e27b91a79d1fe5602a1556635ad`, label `org.opencontainers.image.version=22.04`).
- **No nvcr.io image was used.** `nvcr.io/nvidia/jetpack-linux-aarch64-crosscompile-x86:6.1` is 30.4 GB compressed
  (27 layers, measured from the registry manifest) and would not fit the 15 GB-free floor on this disk, and
  `nvcr.io/nvidia/l4t-jetpack:r36.4.0` was not needed: the image instead unpacks (`dpkg -x`) the same JetPack r36.4
  arm64 .debs from `repo.download.nvidia.com/jetson/common` (r36.4 pool) into `/opt/l4t` and the CUDA aarch64 target dir.
  For reference, the CI pins `nvcr.io/nvidia/l4t-jetpack@sha256:34ccf0f3b63c6da9eee45f2e79de9bf7fdf3beda9abfd72bbf285ae9d40bb673`.
- JetPack .deb SHA256s from the repo's `dists/r36.4/main/binary-arm64/Packages` index (`jetpack-debs.sha256`). Caveat:
  the Dockerfile downloads with `curl -f` over HTTPS but did not itself check these hashes at image-build time.

```
0518e4f42f59d8fcc9081c331cce28b87494f2d66ae3d88a6bec35aa4fdb89d1  pool/main/c/cuda-cccl/cuda-cccl-12-6_12.6.37-1_arm64.deb
54456ed3372670d6a6d7e19d5971ec234800fe620dfb822aa751bc7d80f2a516  pool/main/c/cuda-cudart/cuda-cudart-12-6_12.6.68-1_arm64.deb
2ddcaeec93f2c508533f52bea7ad3f339d223d8724537e4695cf14a034b65193  pool/main/c/cuda-cudart/cuda-cudart-dev-12-6_12.6.68-1_arm64.deb
0c453507da39a28ca214723c8980c5a4832d8ea3e8f28dfd8ac83a1b2055dda1  pool/main/c/cuda-cudart/cuda-driver-dev-12-6_12.6.68-1_arm64.deb
b95d26f0e63f113e6e2f5b8578841644de549293679d65c70e112164d2080311  pool/main/c/cuda-nvcc/cuda-crt-12-6_12.6.68-1_arm64.deb
89dbfa6e7f791221f9886de6a32871be825d0001f6c4ac5a8c12229fda39c598  pool/main/c/cuda-nvcc/cuda-nvcc-12-6_12.6.68-1_arm64.deb
a0a1596466507b8fb5fa0bfad848ec7c601c927d5f51db72a78135979e5c5423  pool/main/c/cuda-nvrtc/cuda-nvrtc-dev-12-6_12.6.68-1_arm64.deb
99e06f439b736f8f1a44b7f11326e4eacd8fc1c78258a9ab8b9c2aed7612ca5f  pool/main/c/cuda-nvtx/cuda-nvtx-12-6_12.6.68-1_arm64.deb
0f3a869f4b9f5c20912acfb043c911f210304a554de27c71346638ac73c96377  pool/main/c/cudnn/libcudnn9-cuda-12_9.3.0.75-1_arm64.deb
749c910beca1b32216a0dbb2705aac261c3180437eb69922cb70932c2315ceff  pool/main/c/cudnn/libcudnn9-dev-cuda-12_9.3.0.75-1_arm64.deb
3ff5d9c20e8cf1b8fd36841271846f2d2de23aaca9bf2e9213d5dac8e6488693  pool/main/libc/libcublas/libcublas-12-6_12.6.1.4-1_arm64.deb
8125eeb5502d569a19f8bf8c54fd455c2a4a722f3c571e02bfe8c6bdd3d6e800  pool/main/libc/libcublas/libcublas-dev-12-6_12.6.1.4-1_arm64.deb
68c95fdae59bde441a6ea9fc7d94eebb064f50e41fc51c4aeb4175cf098705e7  pool/main/libc/libcufft/libcufft-12-6_11.2.6.59-1_arm64.deb
e4322f0712961be4b4bba58015e28dde0c30224cad27561cc73d4756463531f4  pool/main/libc/libcufft/libcufft-dev-12-6_11.2.6.59-1_arm64.deb
7b8e1c2ce01db9539e92439859b3fb72ca95ff9da4424c9b8cd711934e7c7265  pool/main/libc/libcurand/libcurand-12-6_10.3.7.68-1_arm64.deb
cee52e65f17de85e798130a7a201e3eb8cc127586f636aac6f145db91a00fb9d  pool/main/libc/libcurand/libcurand-dev-12-6_10.3.7.68-1_arm64.deb
b24b0c9d09fda80b2b9d4fdee6f02deb513e3f876f94e4119caa538a68964e15  pool/main/t/tensorrt/libnvinfer-dev_10.3.0.30-1+cuda12.5_arm64.deb
40a4fa566218f71176144a0eafa5aef8cf0af7ee9211b20487f1970d5344bbb8  pool/main/t/tensorrt/libnvinfer-headers-dev_10.3.0.30-1+cuda12.5_arm64.deb
ce43de06fdcaa65bb11378df10973bf726aa1c83f0ee53709d53b5b8c5a2d09f  pool/main/t/tensorrt/libnvinfer-headers-plugin-dev_10.3.0.30-1+cuda12.5_arm64.deb
d61e98f8f477143a5a211bc01b3f240875700af591cc117b77af44f18433a941  pool/main/t/tensorrt/libnvinfer-plugin-dev_10.3.0.30-1+cuda12.5_arm64.deb
709a8b3111e4d5966abaa806de3282c59586e175f3db9898f3f2a3bf93a5886b  pool/main/t/tensorrt/libnvinfer-plugin10_10.3.0.30-1+cuda12.5_arm64.deb
fabaad3ac8a50cf25da83a25938844808be4a3a43c2e76ea0b70b9cd2c6234bc  pool/main/t/tensorrt/libnvinfer10_10.3.0.30-1+cuda12.5_arm64.deb
8a6675f3d444dead0e0430fb4e7e6b546af9d9a72414ee8964b18edf1fb28756  pool/main/t/tensorrt/libnvonnxparsers-dev_10.3.0.30-1+cuda12.5_arm64.deb
042e21f28a271934d3c497504b41533e25f044893474e7567e3042e803384950  pool/main/t/tensorrt/libnvonnxparsers10_10.3.0.30-1+cuda12.5_arm64.deb
```

## Toolchain and sysroot versions (as found in the image)

- Host compiler: x86_64 nvcc `Cuda compilation tools, release 12.6, V12.6.68` (`cuda-nvcc-12-6 12.6.68-1`,
  `cuda-nvvm-12-6 12.6.68-1`, `cuda-crt-12-6 12.6.68-1`, `cuda-cuobjdump-12-6 12.6.68-1`, host `cuda-cccl-12-6 12.6.77-1`)
  from NVIDIA's ubuntu2204/x86_64 repo.
- Target C/C++: `aarch64-linux-gnu-g++ (Ubuntu 11.4.0-1ubuntu1~22.04.4) 11.4.0`; glibc `libc6-dev-arm64-cross 2.35-0ubuntu1cross3`
  (Ubuntu 22.04 = JetPack 6 rootfs glibc 2.35).
- CUDA target: `CUDA_VERSION 12060`, `CUDART_VERSION 12060`, `libcudart.so.12.6.68`; cuBLAS 12.6.1.4; CCCL 2.5.0 (cuda-cccl 12.6.37).
- cuDNN: `CUDNN_MAJOR 9 / MINOR 3 / PATCHLEVEL 0` (`libcudnn.so.9.3.0`, deb 9.3.0.75).
- TensorRT: `10.3.0` build 30 (`libnvinfer.so.10.3.0`, debs 10.3.0.30-1+cuda12.5).
- cmake 3.31.6, ninja 1.11.1 (pip, same pins as the CI script).

## Host

```
Linux Tempest 6.6.123.2-microsoft-standard-WSL2 #1 SMP PREEMPT_DYNAMIC Sun Aug 30 04:07:06 UTC 2026 x86_64 x86_64 x86_64 GNU/Linux
docker client 29.1.3 server 29.1.3 api 1.52
```
32 cores, 39 GiB RAM shared with other agents. Container: `--memory 16g --memory-swap 16g --cpus 6`, `-j 6`, `--nvcc_threads 1`.

## Exact build flags

build.py (inside the container; identical to the CI's call except: cross toolchain file, JetPack paths under
`/opt/l4t` / `/usr/local/cuda-12.6`, the two `CUDA_*` stub-library defines, `--parallel 6`; and the actual compile
pass is `cmake --build /w/ort/build/Linux/Release -- -k 0 -j 6` after `build.py --update`):

```
python3 tools/ci_build/build.py --update --parallel 6 --build_dir /w/ort/build/Linux --config Release \
  --build_shared_lib --nvcc_threads 1 --skip_tests --skip_submodule_sync \
  --use_cuda --cuda_home /usr/local/cuda-12.6 --cudnn_home /opt/cudnn \
  --use_tensorrt --tensorrt_home /opt/trt \
  --cmake_generator Ninja --allow_running_as_root --compile_no_warning_as_error \
  --cmake_extra_defines CMAKE_TOOLCHAIN_FILE=/w/docker/aarch64-jetson.cmake CMAKE_CUDA_ARCHITECTURES=87 \
    onnxruntime_BUILD_UNIT_TESTS=OFF onnxruntime_USE_FP4_QMOE=OFF \
    CUDA_cuda_driver_LIBRARY=/usr/local/cuda-12.6/targets/aarch64-linux/lib/stubs/libcuda.so \
    CUDA_CUDA_LIBRARY=/usr/local/cuda-12.6/targets/aarch64-linux/lib/stubs \
    CMAKE_C_COMPILER_LAUNCHER=ccache CMAKE_CXX_COMPILER_LAUNCHER=ccache CMAKE_CUDA_COMPILER_LAUNCHER=ccache
```

Resulting cmake invocation (verbatim from build.log, last configure):

```
/usr/local/bin/cmake /w/ort/cmake --compile-no-warning-as-error -Donnxruntime_USE_TELEMETRY=ON -Donnxruntime_TELEMETRY_BACKEND=1DS -Donnxruntime_USE_WINDOWS_TELEMETRY=OFF -Donnxruntime_ENABLE_EXTERNAL_CUSTOM_OP_SCHEMAS=OFF -Donnxruntime_RUN_ONNX_TESTS=OFF -Donnxruntime_GENERATE_TEST_REPORTS=ON -DPython_EXECUTABLE=/usr/bin/python3 -Donnxruntime_USE_VCPKG=OFF -Donnxruntime_USE_MIMALLOC=OFF -Donnxruntime_ENABLE_PYTHON=OFF -Donnxruntime_BUILD_CSHARP=OFF -Donnxruntime_BUILD_JAVA=OFF -Donnxruntime_BUILD_NODEJS=OFF -Donnxruntime_BUILD_OBJC=OFF -Donnxruntime_BUILD_SHARED_LIB=ON -Donnxruntime_BUILD_APPLE_FRAMEWORK=OFF -Donnxruntime_USE_DNNL=OFF -Donnxruntime_USE_NNAPI_BUILTIN=OFF -Donnxruntime_USE_VSINPU=OFF -Donnxruntime_USE_RKNPU=OFF -Donnxruntime_ENABLE_MICROSOFT_INTERNAL=OFF -Donnxruntime_USE_VITISAI=OFF -Donnxruntime_USE_TENSORRT=ON -Donnxruntime_USE_NV=OFF -Donnxruntime_USE_TENSORRT_BUILTIN_PARSER=ON -Donnxruntime_USE_TENSORRT_INTERFACE=OFF -Donnxruntime_USE_CUDA_INTERFACE=OFF -Donnxruntime_USE_NV_INTERFACE=OFF -Donnxruntime_USE_OPENVINO_INTERFACE=OFF -Donnxruntime_USE_VITISAI_INTERFACE=OFF -Donnxruntime_USE_QNN_INTERFACE=OFF -Donnxruntime_USE_MIGRAPHX_INTERFACE=OFF -Donnxruntime_USE_MIGRAPHX=OFF -Donnxruntime_DISABLE_CONTRIB_OPS=OFF -Donnxruntime_DISABLE_ML_OPS=OFF -Donnxruntime_DISABLE_GENERATION_OPS=OFF -Donnxruntime_DISABLE_RTTI=OFF -Donnxruntime_DISABLE_EXCEPTIONS=OFF -Donnxruntime_MINIMAL_BUILD=OFF -Donnxruntime_EXTENDED_MINIMAL_BUILD=OFF -Donnxruntime_MINIMAL_BUILD_CUSTOM_OPS=OFF -Donnxruntime_REDUCED_OPS_BUILD=OFF -Donnxruntime_CLIENT_PACKAGE_BUILD=OFF -Donnxruntime_ENABLE_SESSION_THREADPOOL_CALLBACKS=OFF -Donnxruntime_BUILD_MS_EXPERIMENTAL_OPS=OFF -Donnxruntime_ENABLE_LTO=OFF -Donnxruntime_USE_ACL=OFF -Donnxruntime_USE_JSEP=OFF -Donnxruntime_USE_WEBGPU=OFF -Donnxruntime_USE_EP_API_ADAPTERS=OFF -Donnxruntime_WEBGPU_STATIC_PLUGIN=OFF -Donnxruntime_USE_EXTERNAL_DAWN=OFF -DDAWN_USE_AGILITY_SDK=OFF -Donnxruntime_ENABLE_NVTX_PROFILE=OFF -Donnxruntime_ENABLE_TRAINING=OFF -Donnxruntime_ENABLE_TRAINING_OPS=OFF -Donnxruntime_ENABLE_TRAINING_APIS=OFF -Donnxruntime_ENABLE_CPU_FP16_OPS=OFF -Donnxruntime_USE_NCCL=OFF -Donnxruntime_BUILD_BENCHMARKS=OFF -Donnxruntime_GCOV_COVERAGE=OFF -Donnxruntime_ENABLE_MEMORY_PROFILE=OFF -Donnxruntime_ENABLE_CUDA_LINE_NUMBER_INFO=OFF -Donnxruntime_USE_CUDA_NHWC_OPS=ON -Donnxruntime_BUILD_WEBASSEMBLY_STATIC_LIB=OFF -Donnxruntime_ENABLE_WEBASSEMBLY_EXCEPTION_CATCHING=ON -Donnxruntime_ENABLE_WEBASSEMBLY_API_EXCEPTION_CATCHING=OFF -Donnxruntime_ENABLE_WEBASSEMBLY_EXCEPTION_THROWING=ON -Donnxruntime_WEBASSEMBLY_RUN_TESTS_IN_BROWSER=OFF -Donnxruntime_ENABLE_WEBASSEMBLY_JSPI=OFF -Donnxruntime_ENABLE_WEBASSEMBLY_THREADS=OFF -Donnxruntime_ENABLE_WEBASSEMBLY_DEBUG_INFO=OFF -Donnxruntime_ENABLE_WEBASSEMBLY_PROFILING=OFF -Donnxruntime_ENABLE_LAZY_TENSOR=OFF -Donnxruntime_ENABLE_CUDA_PROFILING=OFF -Donnxruntime_USE_XNNPACK=OFF -Donnxruntime_USE_WEBNN=OFF -Donnxruntime_USE_CANN=OFF -Donnxruntime_DISABLE_FLOAT8_TYPES=OFF -Donnxruntime_DISABLE_FLOAT4_TYPES=OFF -Donnxruntime_DISABLE_SPARSE_TENSORS=OFF -Donnxruntime_DISABLE_OPTIONAL_TYPE=OFF -Donnxruntime_DISABLE_STRING_TYPE=OFF -Donnxruntime_CUDA_MINIMAL=OFF -Donnxruntime_TENSORRT_HOME=/opt/trt -Donnxruntime_NVCC_THREADS=1 -Donnxruntime_FLASH_NVCC_THREADS=1 -DCMAKE_CUDA_COMPILER=/usr/local/cuda-12.6/bin/nvcc -DCUDA_CUDA_LIBRARY=/usr/local/cuda-12.6/lib64/stubs -Donnxruntime_USE_KLEIDIAI=ON -Donnxruntime_USE_SVE=ON -DCMAKE_TOOLCHAIN_FILE=/w/docker/aarch64-jetson.cmake -DCMAKE_CUDA_ARCHITECTURES=87 -Donnxruntime_BUILD_UNIT_TESTS=OFF -Donnxruntime_USE_FP4_QMOE=OFF -DCUDA_cuda_driver_LIBRARY=/usr/local/cuda-12.6/targets/aarch64-linux/lib/stubs/libcuda.so -DCUDA_CUDA_LIBRARY=/usr/local/cuda-12.6/targets/aarch64-linux/lib/stubs -DCMAKE_C_COMPILER_LAUNCHER=ccache -DCMAKE_CXX_COMPILER_LAUNCHER=ccache -DCMAKE_CUDA_COMPILER_LAUNCHER=ccache -Donnxruntime_USE_CUDA=ON -Donnxruntime_CUDA_HOME=/usr/local/cuda-12.6 -Donnxruntime_CUDNN_HOME=/opt/cudnn -G Ninja -DCMAKE_BUILD_TYPE=Release
```

Toolchain file `docker/aarch64-jetson.cmake` (sha256 `0e15ad21ed1619525633ab1ebaff746eae78f8daacbe1b3d5bdec9680641f8e8`):

```cmake
set(CMAKE_SYSTEM_NAME Linux)
set(CMAKE_SYSTEM_PROCESSOR aarch64)
set(CMAKE_C_COMPILER aarch64-linux-gnu-gcc)
set(CMAKE_CXX_COMPILER aarch64-linux-gnu-g++)
set(CMAKE_CUDA_HOST_COMPILER aarch64-linux-gnu-g++)
set(CMAKE_CUDA_COMPILER /usr/local/cuda-12.6/bin/nvcc)
set(CUDAToolkit_ROOT /usr/local/cuda-12.6)
set(CUDA_TOOLKIT_TARGET_NAME aarch64-linux)
set(CMAKE_LIBRARY_ARCHITECTURE aarch64-linux-gnu)
set(CMAKE_FIND_ROOT_PATH /usr/aarch64-linux-gnu /usr/local/cuda-12.6/targets/aarch64-linux /opt/l4t/usr /opt/trt /opt/cudnn)
set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY BOTH)
set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE BOTH)
set(CMAKE_FIND_ROOT_PATH_MODE_PACKAGE BOTH)
# The JetPack libs live in /usr/lib/aarch64-linux-gnu on the device (an implicit dir there, so a native build
# records no RUNPATH for them). Mark the cross sysroot copies implicit too, so CMake does not bake
# /opt/l4t/... into RUNPATH of the TensorRT provider.
list(APPEND CMAKE_PLATFORM_IMPLICIT_LINK_DIRECTORIES /opt/l4t/usr/lib/aarch64-linux-gnu /usr/local/cuda-12.6/targets/aarch64-linux/lib)
```

Cross-compile mechanics: CMake reports `Cross-compiling: Linux/x86_64 -> Linux/aarch64`; ORT's `CMAKE_CROSSCOMPILING`
path downloads the prebuilt host protoc (`protoc-33.6-linux-x86_64.zip`, "Use prebuilt protoc"). `onnxruntime_CROSS_COMPILING`
itself stays OFF in the cache (ORT keys off `CMAKE_CROSSCOMPILING`).

## Patches (all applied by build.sh; none touch kernels' numerics)

| file | sha256 | from |
|---|---|---|
| `cudnn_frontend_cuda126_stubs.patch` | `ddce34cab27fe9d4e2d59574b5438f5399560c58931961174520738e77a73d47` | CI recipe (written by `build-ort-jetson.sh build`, run with DRY_RUN=1 so only its patch step executes) |
| `ort-cudnn_frontend-cmake.diff` (adds the above to cudnn_frontend PATCH_COMMAND) | `0a92cd1c797057484477799aa97373c99dda8e037a0ee15be4920fa52b726ed2` | CI recipe |
| `ort-cuda126-cccl25-bitcast.patch` | `7f65072ba7d519ca8f308e7c86b47f8ccd43b4c616ebaea5e9c479e7bf8826ba` | new (this build) |
| `ort-cuda126-fp4-gemv-maxm.patch` | `c5765d31c4e0c5a7d34ad4dcde12e83213d3f36ad736e73c2816c0abd1b2d068` | new (this build) |
| `ort-cuda126-moe-e8m0.patch` | `d53a6a62b31a6eb8b2e598ed92e123f6782396e9811eeb41efcfe75e3813d6b1` | new (this build) |

### 1. cudnn-frontend CUDA 12.6 stub (CI recipe) — full text

```diff
--- a/include/cudnn_frontend/experimental/attention_utils.h
+++ b/include/cudnn_frontend/experimental/attention_utils.h
@@ -199,7 +199,7 @@
 // will reject the configuration before these are called.
 // ============================================================
 
-#if !defined(NV_CUDNN_FRONTEND_USE_DYNAMIC_LOADING) && defined(CUDART_VERSION) && CUDART_VERSION < 12080
+#if defined(CUDART_VERSION) && CUDART_VERSION < 12080
 
 // Stubs that return errors — OSS engines require CUDA 12.8+.
 inline cudaError_t
```

```diff
diff --git a/cmake/external/cudnn_frontend.cmake b/cmake/external/cudnn_frontend.cmake
index 71bca97000..079827e442 100644
--- a/cmake/external/cudnn_frontend.cmake
+++ b/cmake/external/cudnn_frontend.cmake
@@ -8,7 +8,8 @@ onnxruntime_fetchcontent_declare(
   URL ${DEP_URL_cudnn_frontend}
   URL_HASH SHA1=${DEP_SHA1_cudnn_frontend}
   PATCH_COMMAND ${Patch_EXECUTABLE} --binary --ignore-whitespace -p1 < ${PROJECT_SOURCE_DIR}/patches/cudnn_frontend/cudnn_frontend_win_dynamic_loading.patch &&
-                ${Patch_EXECUTABLE} --binary --ignore-whitespace -p1 < ${PROJECT_SOURCE_DIR}/patches/cudnn_frontend/cudnn_frontend_win_arm64_compat.patch
+                ${Patch_EXECUTABLE} --binary --ignore-whitespace -p1 < ${PROJECT_SOURCE_DIR}/patches/cudnn_frontend/cudnn_frontend_win_arm64_compat.patch &&
+                ${Patch_EXECUTABLE} --binary --ignore-whitespace -p1 < ${PROJECT_SOURCE_DIR}/patches/cudnn_frontend/cudnn_frontend_cuda126_stubs.patch
   EXCLUDE_FROM_ALL
 )
```

**Error it fixes** (CI run 49704240438, `cudnn_fe_call.cc` / `cudnn_common.cc`): `'cudaLibraryLoadData' was not declared in
this scope` (likewise `cudaLibraryGetKernel`, `cudaLibraryUnload`, `cudaKernelSetAttributeForDevice`), from
`cudnn_frontend/experimental/attention_utils.h`. These runtime-API names are CUDA 12.8+; JetPack 6 is CUDA 12.6.
Upstream stubs them for `CUDART_VERSION < 12080` only when NOT dynamically loading; ORT builds the CUDA EP with
`NV_CUDNN_FRONTEND_USE_DYNAMIC_LOADING` (`cmake/onnxruntime_providers_cuda.cmake:398`) and its own
`cudnn_frontend_win_dynamic_loading.patch` turns the dlsym macro into a direct call, so the 12.8 names are referenced
directly. The patch makes the stub branch depend on `CUDART_VERSION` alone. Verified applied in the build tree:
`_deps/cudnn_frontend-src/include/cudnn_frontend/experimental/attention_utils.h:202`
`#if defined(CUDART_VERSION) && CUDART_VERSION < 12080`.

**Reachability analysis (ORT 1.31.1 source) — decision: keep the stub; shim not needed.**

- ORT files that call into cudnn_frontend (`grep -rlE 'cudnn_frontend|CudnnFe|cudnn_fe_call'` over
  `onnxruntime/core/providers/cuda` and `onnxruntime/contrib_ops/cuda`): `core/providers/cuda/{cudnn_common.cc,.h,
  cudnn_fe_call.cc, shared_inc/cudnn_fe_call.h, cudnn_loader.cc}`, `nn/conv.cc`, `nn/conv.h`, `nn/conv_8.h`,
  `nn/conv_transpose.cc`, `nn/conv_transpose.h`, `llm/attention.cc/.h`, and contrib `bert/cudnn_fmha/cudnn_flash_attention.cc`,
  `bert/group_query_attention.cc`, `bert/group_query_attention_impl.cu`, `bert/multihead_attention.cc`, `bert/attention_data.h`.
- The stubbed functions (`cuda_library_load_data/get_kernel/unload`, `cuda_kernel_set_attribute_for_device`) are called
  only from cudnn-frontend's experimental OSS NVRTC engines (`experimental/oss_engine_interface.h`,
  `sm90_sdpa_prefill_engine.h`, `sm100_sdpa_prefill_engine.h`, `sm100_rms_norm_silu_engine.h`).
- Those engines are instantiated only in `Graph::register_oss_engine_()` / `register_oss_rms_norm_silu_engine_()`
  (`graph_interface.h:426`, `:534`), which `Graph::create_execution_plans()` calls only when the requested heuristic
  modes contain `HeurMode_t::OPENSOURCE` (`graph_interface.h:2885-2913`). `check_support()` consults OSS engines only
  "if registered" (`:2178-2197`).
- ORT 1.31.1 never passes `HeurMode_t::OPENSOURCE`: `grep -rn OPENSOURCE onnxruntime/ include/` → no matches. The
  modes used are `A`, `B`, `FALLBACK` (`nn/conv.cc:416-430`, `nn/conv_transpose.cc:484-496`) and `{fe::HeurMode_t::A}`
  for cuDNN SDPA (`cudnn_flash_attention.cc:384`, `:751`).
- Therefore the stubs are dead code in this build: no ORT op can reach them on any GPU, and on sm_87 the SDPA OSS
  engine would additionally be the sm90 variant. Cloister's driver-API shim (cuLibraryLoadData/GetKernel/Unload exist
  in CUDA 12.6 cuda.h) would be correct but would only add a libcuda driver-API dependency to unreachable code, so the
  stub is kept.
- Fallback/behaviour: none changes. Conv/ConvTranspose use cuDNN's backend engines through heuristic modes A/B/FALLBACK
  (unchanged). cuDNN flash attention (MHA/GQA/Attention) is opt-in on sm_8x: auto-enable requires `sm >= 90`
  (`multihead_attention.cc:316-322`, `group_query_attention.cc:765`), otherwise `ORT_ENABLE_CUDNN_FLASH_ATTENTION=1`
  or the sdpa_kernel option; when used it goes through cuDNN backend engines (mode A), not OSS engines. Default
  sm_87 attention routes to ORT's own flash / memory-efficient / unfused CUDA kernels. **No numerics change, no CPU
  routing change** attributable to the stub (it is never executed).

### 2. CCCL 2.5 has no `cuda::std::bit_cast` (new) — full text

```diff
diff --git a/onnxruntime/core/providers/cuda/atomic/common.cuh b/onnxruntime/core/providers/cuda/atomic/common.cuh
index 9d01a12110..fc636c66a4 100644
--- a/onnxruntime/core/providers/cuda/atomic/common.cuh
+++ b/onnxruntime/core/providers/cuda/atomic/common.cuh
@@ -411,7 +411,7 @@ struct AddFunc {
       const auto result = static_cast<UnsignedT>(
           static_cast<ArithmeticT>(static_cast<UnsignedT>(a)) +
           static_cast<ArithmeticT>(static_cast<UnsignedT>(b)));
-      return ::cuda::std::bit_cast<T>(result);
+      return static_cast<T>(result);  // CUDA 12.6 (CCCL 2.5) has no cuda::std::bit_cast; same-width integral conversion is modular in C++20
     }
 
     return a + b;
@@ -428,7 +428,7 @@ struct MulFunc {
       const auto result = static_cast<UnsignedT>(
           static_cast<ArithmeticT>(static_cast<UnsignedT>(a)) *
           static_cast<ArithmeticT>(static_cast<UnsignedT>(b)));
-      return ::cuda::std::bit_cast<T>(result);
+      return static_cast<T>(result);  // CUDA 12.6 (CCCL 2.5) has no cuda::std::bit_cast; same-width integral conversion is modular in C++20
     }
 
     return a * b;
```

Error: `onnxruntime/core/providers/cuda/atomic/common.cuh(414)/(431): error: namespace "cuda::std" has no member "bit_cast"`
(TU `core/providers/cuda/reduction/reduction_functions.cu`). Findings:
(1) include resolution is not the cause: nvcc sees `-isystem .../targets/aarch64-linux/include` then
`.../targets/x86_64-linux/include`; both carry CCCL 2.5.0 (`CCCL_VERSION 2005000`), ORT does not FetchContent CCCL
(`cmake/onnxruntime_cuda_cccl.cmake` only acts for CUDA >= 13), and `grep -rn bit_cast` over the 12.6 `cuda/`, `cub/`,
`thrust/` headers finds only the `__builtin_bit_cast` macro in `__config` and the `__cccl_lib_bit_cast` line in
`version` — no `cuda::std::bit_cast` declaration exists in CCCL 2.5.
(2) not a language-mode problem: the TU is already compiled with `-std=c++20`.
(3) the CI's native build uses the same CUDA 12.6 CCCL, so it would fail identically on this TU whenever it got there;
whether it reached it before the OOM at 1128/2745 cannot be told without its log.
Fix: the call sites are inside `if constexpr (is_integral_v<T> && !is_same_v<T,bool>)` and convert an unsigned
integer of the same width to `T`; in C++20 that conversion is defined modulo 2^N, i.e. bit-identical to `bit_cast`.
Swapping in a newer CCCL was rejected as broader (it would replace CUB/Thrust for every CUDA TU).

### 3. `kFp4ScalarGemvMaxM` outside its CUDA >= 12.8 guard (new) — full text

```diff
diff --git a/onnxruntime/contrib_ops/cuda/math/matmul_block_scaled_fp4.cu b/onnxruntime/contrib_ops/cuda/math/matmul_block_scaled_fp4.cu
index dfb75d7a51..4b26e85582 100644
--- a/onnxruntime/contrib_ops/cuda/math/matmul_block_scaled_fp4.cu
+++ b/onnxruntime/contrib_ops/cuda/math/matmul_block_scaled_fp4.cu
@@ -926,6 +926,8 @@ int MatMulBlockQuantizedFp4WeightGemvMaxM(int k, const cudaDeviceProp& device_pr
 #else
   ORT_UNUSED_PARAMETER(k);
   ORT_UNUSED_PARAMETER(device_prop);
+  // CUDA < 12.8: the namespace-scope constant above is inside the CUDA_VERSION >= 12080 block.
+  constexpr int kFp4ScalarGemvMaxM = 8;
 #endif
   return kFp4ScalarGemvMaxM;
 }
```

Error: `contrib_ops/cuda/math/matmul_block_scaled_fp4.cu(930): error: identifier "kFp4ScalarGemvMaxM" is undefined`.
The constant is defined at line 83 inside `#if CUDA_VERSION >= 12080`; line 930 uses it after the `#else`. Gated by
CUDA version, not by `onnxruntime_USE_FP4_QMOE`, and no CMake option excludes the file (`cmake/onnxruntime_cuda_source_filters.cmake`
only drops `matmul_block_scaled_fp4_sm120.cu`); excluding the .cu would break linking of the op, whose CUDA<12.8
branches already return "requires CUDA 12.8" errors. The patch defines the same value (8) in the `#else` branch only.
The FP4 op (`MatMulBlockQuantizedFp4Weight`) still returns its "requires CUDA 12.8" status on this build; none of our
models use it.

### 4. MXFP4 e8m0 scale type in MoE (new) — full text

```diff
diff --git a/onnxruntime/contrib_ops/cuda/llm/moe_gemm/moe_kernels.cu b/onnxruntime/contrib_ops/cuda/llm/moe_gemm/moe_kernels.cu
index 98b0f6b56c..1bfdfd5b99 100644
--- a/onnxruntime/contrib_ops/cuda/llm/moe_gemm/moe_kernels.cu
+++ b/onnxruntime/contrib_ops/cuda/llm/moe_gemm/moe_kernels.cu
@@ -3150,10 +3150,13 @@ CutlassMoeFCRunner<T, WeightType, OutputType, InputType, ScaleBiasType, Enable>:
                   "WFP4AFP8 expects the scaling factors to be aliased for gemm1 & gemm2");
 
       TmaWarpSpecializedGroupedGemmInput::MXFPXElementSF weight_block_scale_value_int{};
-#ifdef ENABLE_FP8
+#if defined(ENABLE_FP8) && defined(ENABLE_FP4)
       __nv_fp8_e8m0 tmp;
       tmp.__x = __nv_cvt_float_to_e8m0(1.0f, __NV_SATFINITE, cudaRoundPosInf);
       std::memcpy(&weight_block_scale_value_int, &tmp, sizeof(tmp));
+#else
+      // CUDA < 12.8: no __nv_fp8_e8m0 (ENABLE_FP4 is only defined for CUDA >= 12.8); FP8 x MXFP4 is unavailable.
+      ORT_THROW("FP8 x MXFP4 MoE requires a CUDA 12.8+ build (ENABLE_FP4)");
 #endif
 
       auto act_sf_rows = std::min(expanded_num_rows, num_rows * num_experts_per_node);
```

Error: `contrib_ops/cuda/llm/moe_gemm/moe_kernels.cu(3154-3155): identifier "__nv_fp8_e8m0" / "__nv_cvt_float_to_e8m0" is undefined`
(CUDA 12.8 types). The block is the FP8-activation × MXFP4-weight MoE path. `ENABLE_FP4` is defined iff
`CMAKE_CUDA_COMPILER_VERSION >= 12.8` (`cmake/CMakeLists.txt:1654-1655`), so the guard is equivalent to
`CUDA_VERSION >= 12080`; in this build the branch throws instead of silently memsetting a zero scale. QMoE with MXFP4
weights is unusable here anyway (FP4 MoE GEMMs excluded by `onnxruntime_USE_FP4_QMOE=OFF`). Contrib ops are otherwise
untouched (MultiHeadAttention, GroupQueryAttention, SkipLayerNorm, MatMulNBits, etc. all built).
Remaining CUDA-12.8-only identifiers in the tree (`grep -rnE '__nv_fp8_e8m0|cvt_[a-z_]*e8m0|__nv_cvt_float_to_e2m1|cudaLibrary(LoadData|GetKernel|Unload)'`):
only `contrib_ops/cuda/llm/kernels/quantization.cuh:219,286,370`, all inside `#if defined(__CUDA_ARCH__) && (__CUDA_ARCH__ >= 1000)`
(sm_100 device code, never compiled for sm_87). With `ninja -k 0` this was the only failing TU of the full build.

### 5. CI packaging script: pipefail + `grep -q` (packaging only)

```diff
112c112
<         cuobjdump --list-elf "$stage/lib/libonnxruntime_providers_cuda.so" | grep -q sm_87 || { echo "no sm_87 in CUDA provider" >&2; exit 1; }
---
>         cuobjdump --list-elf "$stage/lib/libonnxruntime_providers_cuda.so" | grep sm_87 >/dev/null || { echo "no sm_87 in CUDA provider" >&2; exit 1; }
```
Under `set -o pipefail`, `grep -q` exits at the first match, `cuobjdump` takes SIGPIPE (141) and the check reported
"no sm_87 in CUDA provider" although `cuobjdump --list-elf` lists 307 `sm_87` cubins. The CI script has the same latent bug.

### 6. Toolchain RUNPATH fix (build config)

The first link baked `RUNPATH [/opt/l4t/usr/lib/aarch64-linux-gnu:]` (a cross-sysroot path) into
`libonnxruntime_providers_tensorrt.so`. The toolchain file now marks the sysroot lib dirs as implicit (as
`/usr/lib/aarch64-linux-gnu` is on a native build); the provider was relinked and now has no RUNPATH.

## Run history / elapsed / memory

| run (UTC) | jobs | result |
|---|---|---|
| 23:26–~23:40 | 12 | pinned at the 16 GiB cgroup cap at 896/2462 (cc1plus ~2.2 GB each, thrashing); stopped by Elena |
| 23:41–23:46 | 6 | compile error: bit_cast (patch 2) |
| 23:49–23:57 | 6 | compile error: kFp4ScalarGemvMaxM (patch 3) |
| 00:00–00:26 | 6, `-k 0` | everything compiled except moe_kernels.cu (patch 4) |
| 00:31–00:32 | 6 | success (rc=0) |
| 00:37 | 6 | relink after RUNPATH toolchain fix (rc=0) |

Container wall time total ≈ 55 min (plus ~1 min clone). Memory: at `-j 12` the container hit its 16 GiB cap
(`memory.peak` 17179824128 B); at `-j 6` cgroup `memory.peak` ≤ 13.2 GiB (includes page cache), highest sampled
`memory.current` 10.25 GiB. Disk: build tree 2.5 GB, ccache 299 MB.

## Model op inventory (parsed locally with `onnx_ops.py`, graph only, no downloads)

```
## onnx-community/wespeaker-voxceleb-resnet34-LM@6a61a1833ff2583aabeba044f5c8221f00b67ceb/model_quantized.onnx  (324 nodes)
Addx54, Castx38, Concatx1, ConvIntegerx36, Divx1, DynamicQuantizeLinearx34, Flattenx2, Gatherx1, MatMulIntegerx1, Mulx76, ReduceMeanx3, ReduceProdx1, Relux33, Reshapex36, Shapex1, Sqrtx1, Subx3, Transposex1, Unsqueezex1
## k2-fsa/sherpa-onnx@asr-models-parakeet_tdt_transducer_110m-en-36000-int8/decoder.int8.onnx  (9 nodes)
Castx1, Constantx1, DequantizeLinearx1, Gatherx1, Identityx1, Squeezex1, Transposex2, com.microsoft::DynamicQuantizeLSTMx1
## k2-fsa/sherpa-onnx@asr-models-parakeet_tdt_transducer_110m-en-36000-int8/encoder.int8.onnx  (4726 nodes)
Addx322, Andx2, Castx323, Concatx175, Constantx1344, ConstantOfShapex54, ConvIntegerx56, Divx20, DynamicQuantizeLinearx160, Equalx18, Expandx19, Gatherx143, LayerNormalizationx85, Lessx5, MatMulx51, MatMulIntegerx154, Mulx549, Notx2, Padx34, Rangex5, Relux3, Reshapex262, Shapex179, Sigmoidx68, Slicex88, Softmaxx17, Splitx17, Squeezex17, Subx5, Tilex1, Transposex174, Unsqueezex305, Wherex69
## k2-fsa/sherpa-onnx@asr-models-parakeet_tdt_transducer_110m-en-36000-int8/joiner.int8.onnx  (26 nodes)
Addx4, Castx3, Constantx2, DynamicQuantizeLinearx3, MatMulIntegerx3, Mulx6, Relux1, Transposex2, Unsqueezex2
## k2-fsa/sherpa-onnx@asr-models-parakeet_tdt_transducer_110m-en-36000-int8/nemo80.onnx  (38 nodes)
Addx2, Castx1, Concatx1, Divx4, Lessx2, Logx1, MatMulx1, Mulx1, Padx1, Rangex2, ReduceSumx1, ReduceSumSquarex2, STFTx1, Shapex2, Slicex3, Sqrtx1, Squeezex2, Subx3, Transposex1, Unsqueezex2, Wherex4
## ResembleAI/chatterbox-turbo-ONNX@d21799bd0354adb85e348b8a0442a8405110a2cf/conditional_decoder_q4.onnx  (6065 nodes)
Absx1, Addx1007, Castx6, Clipx2, Concatx331, ConstantOfShapex16, Convx177, ConvTransposex5, Cosx1, CumSumx1, Divx147, Elux5, Equalx132, Erfx112, Expx1, Expandx168, Floorx1, Gatherx387, Gemmx1, Greaterx2, GreaterOrEqualx4, LayerNormalizationx305, LeakyRelux5, MatMulx11, Mulx585, Notx4, Padx3, Powx72, RandomNormalLikex3, RandomUniformLikex1, Rangex39, ReduceL2x1, ReduceMaxx2, ReduceSumx1, Reshapex242, Resizex2, STFTx1, ScatterNDx13, Shapex337, Sigmoidx10, Sinx75, Slicex70, Softplusx58, Squeezex17, Subx8, Tanhx59, Tilex2, Transposex203, Unsqueezex418, Wherex142, com.microsoft::GatherBlockQuantizedx1, com.microsoft::MatMulNBitsx746, com.microsoft::MultiHeadAttentionx122
## ResembleAI/chatterbox-turbo-ONNX@d21799bd0354adb85e348b8a0442a8405110a2cf/embed_tokens_q4.onnx  (7 nodes)
Concatx1, Equalx1, Slicex2, Wherex1, com.microsoft::GatherBlockQuantizedx2
## ResembleAI/chatterbox-turbo-ONNX@d21799bd0354adb85e348b8a0442a8405110a2cf/embed_tokens_q4f16.onnx  (8 nodes)
Castx1, Concatx1, Equalx1, Slicex2, Wherex1, com.microsoft::GatherBlockQuantizedx2
## ResembleAI/chatterbox-turbo-ONNX@d21799bd0354adb85e348b8a0442a8405110a2cf/language_model_q4.onnx  (445 nodes)
Addx194, Castx2, Constantx2, Gatherx1, Gelux24, LayerNormalizationx49, ReduceSumx1, Shapex1, Subx1, com.microsoft::GatherBlockQuantizedx1, com.microsoft::GroupQueryAttentionx24, com.microsoft::MatMulNBitsx145
## ResembleAI/chatterbox-turbo-ONNX@d21799bd0354adb85e348b8a0442a8405110a2cf/language_model_q4f16.onnx  (447 nodes)
Addx194, Castx4, Constantx2, Gatherx1, Gelux24, LayerNormalizationx49, ReduceSumx1, Shapex1, Subx1, com.microsoft::GatherBlockQuantizedx1, com.microsoft::GroupQueryAttentionx24, com.microsoft::MatMulNBitsx145
## ResembleAI/chatterbox-turbo-ONNX@d21799bd0354adb85e348b8a0442a8405110a2cf/speech_encoder_q4.onnx  (3143 nodes)
Addx208, AveragePoolx52, BatchNormalizationx55, Castx41, Ceilx2, Clipx3, Concatx301, ConstantOfShapex4, Convx243, Divx36, Equalx71, Expandx71, Gatherx338, Gelux16, Gemmx2, LayerNormalizationx25, Lessx6, Logx4, MatMulx4, Maxx3, Mulx139, Negx24, NonZerox2, Padx7, Powx8, Rangex6, ReduceMaxx8, ReduceMeanx57, ReduceProdx1, ReduceSumx3, Relux171, Reshapex153, Roundx2, STFTx4, Shapex237, Sigmoidx52, Slicex148, Sqrtx3, Squeezex6, Subx16, Tanhx2, Transposex38, Unsqueezex413, Wherex73, com.microsoft::GatherBlockQuantizedx1, com.microsoft::MatMulNBitsx72, com.microsoft::MultiHeadAttentionx12
```
None of these use FP4/MXFP4 ops, QMoE, or anything routed to cudnn-frontend OSS engines. Conv/ConvTranspose
(chatterbox speech encoder / conditional decoder) use cuDNN via cudnn-frontend heuristic modes; MultiHeadAttention
(chatterbox) and GroupQueryAttention (chatterbox LM) use ORT's flash / memory-efficient / unfused kernels on sm_87
by default. wespeaker and parakeet int8 graphs use ConvInteger/MatMulInteger/DynamicQuantizeLinear (and parakeet's
decoder uses `com.microsoft::DynamicQuantizeLSTM`) — which of these the CUDA EP covers vs. falls back to CPU is
standard ORT behaviour, unaffected by these patches: **to verify on-box** (session EP assignment log).

## Verification (`./build.sh verify`, run inside the image on the extracted tgz)

```
lib/libonnxruntime.so.1.31.1: OK
lib/libonnxruntime_providers_cuda.so: OK
lib/libonnxruntime_providers_shared.so: OK
lib/libonnxruntime_providers_tensorrt.so: OK
total 167740
-rwxr-xr-x 1 1007 1009  34334200 Jan  1  2000 libonnxruntime.so.1.31.1
-rwxr-xr-x 1 1007 1009 136241264 Jan  1  2000 libonnxruntime_providers_cuda.so
-rwxr-xr-x 1 1007 1009      8168 Jan  1  2000 libonnxruntime_providers_shared.so
-rwxr-xr-x 1 1007 1009   1168008 Jan  1  2000 libonnxruntime_providers_tensorrt.so
== libonnxruntime.so.1.31.1
ELF 64-bit LSB shared object, ARM aarch64, version 1 (SYSV), dynamically linked, BuildID[sha1]=3dd0670f9bb5afbe6ed9c3852
0x0000000000000001 (NEEDED)             Shared library: [libstdc++.so.6]
0x0000000000000001 (NEEDED)             Shared library: [libm.so.6]
0x0000000000000001 (NEEDED)             Shared library: [libgcc_s.so.1]
0x0000000000000001 (NEEDED)             Shared library: [libc.so.6]
0x0000000000000001 (NEEDED)             Shared library: [ld-linux-aarch64.so.1]
0x000000000000000e (SONAME)             Library soname: [libonnxruntime.so.1]
0x000000000000001d (RUNPATH)            Library runpath: [$ORIGIN]
== libonnxruntime_providers_cuda.so
ELF 64-bit LSB shared object, ARM aarch64, version 1 (SYSV), dynamically linked, BuildID[sha1]=3cffabe1527ba551442e30fff
0x0000000000000001 (NEEDED)             Shared library: [libcublasLt.so.12]
0x0000000000000001 (NEEDED)             Shared library: [libcublas.so.12]
0x0000000000000001 (NEEDED)             Shared library: [libcudart.so.12]
0x0000000000000001 (NEEDED)             Shared library: [libcuda.so.1]
0x0000000000000001 (NEEDED)             Shared library: [libstdc++.so.6]
0x0000000000000001 (NEEDED)             Shared library: [libm.so.6]
0x0000000000000001 (NEEDED)             Shared library: [libgcc_s.so.1]
0x0000000000000001 (NEEDED)             Shared library: [libc.so.6]
0x0000000000000001 (NEEDED)             Shared library: [ld-linux-aarch64.so.1]
== libonnxruntime_providers_shared.so
ELF 64-bit LSB shared object, ARM aarch64, version 1 (SYSV), dynamically linked, BuildID[sha1]=17f7eedcd8ecc2ddcbe8ecc51
0x000000000000000e (SONAME)             Library soname: [libonnxruntime_providers_shared.so]
== libonnxruntime_providers_tensorrt.so
ELF 64-bit LSB shared object, ARM aarch64, version 1 (SYSV), dynamically linked, BuildID[sha1]=e24492fadddf5b436a48d6918
0x0000000000000001 (NEEDED)             Shared library: [libcublas.so.12]
0x0000000000000001 (NEEDED)             Shared library: [libnvinfer.so.10]
0x0000000000000001 (NEEDED)             Shared library: [libnvonnxparser.so.10]
0x0000000000000001 (NEEDED)             Shared library: [libcudart.so.12]
0x0000000000000001 (NEEDED)             Shared library: [libcudnn.so.9]
0x0000000000000001 (NEEDED)             Shared library: [libstdc++.so.6]
0x0000000000000001 (NEEDED)             Shared library: [libm.so.6]
0x0000000000000001 (NEEDED)             Shared library: [libgcc_s.so.1]
0x0000000000000001 (NEEDED)             Shared library: [libc.so.6]
0x0000000000000001 (NEEDED)             Shared library: [ld-linux-aarch64.so.1]
== host x86 path / x86-64 references:
libonnxruntime.so.1.31.1: /w/ort/build/Linux/Release/_deps/abseil_cpp-src/absl/base/internal/low_level_alloc.cc
libonnxruntime.so.1.31.1: /w/ort/build/Linux/Release/_deps/abseil_cpp-src/absl/base/internal/spinlock.h
libonnxruntime.so.1.31.1: /w/ort/build/Linux/Release/_deps/abseil_cpp-src/absl/container/internal/raw_hash_set.cc
libonnxruntime.so.1.31.1: /w/ort/build/Linux/Release/_deps/abseil_cpp-src/absl/debugging/internal/address_is_readable.cc
libonnxruntime.so.1.31.1: /w/ort/build/Linux/Release/_deps/abseil_cpp-src/absl/debugging/internal/elf_mem_image.cc
libonnxruntime_providers_cuda.so: /home/scratch.jdemouth_sw/devtech/stable_diffusion/fmha-flash-attention/./src
libonnxruntime_providers_cuda.so: /home/scratch.jdemouth_sw/devtech/stable_diffusion/fmha-flash-attention/./src/fmha
libonnxruntime_providers_cuda.so: /home/scratch.jdemouth_sw/devtech/stable_diffusion/fmha-flash-attention/generated
libonnxruntime_providers_cuda.so: /home/scratch.jdemouth_sw/devtech/stable_diffusion/fmha_v2/./src
libonnxruntime_providers_cuda.so: /home/scratch.jdemouth_sw/devtech/stable_diffusion/fmha_v2/./src/fmha
libonnxruntime_providers_tensorrt.so: /w/ort/build/Linux/Release/_deps/abseil_cpp-src/absl/base/internal/low_level_alloc.cc
libonnxruntime_providers_tensorrt.so: /w/ort/build/Linux/Release/_deps/abseil_cpp-src/absl/base/internal/spinlock.h
libonnxruntime_providers_tensorrt.so: /w/ort/build/Linux/Release/_deps/abseil_cpp-src/absl/debugging/internal/address_is_readable.cc
libonnxruntime_providers_tensorrt.so: /w/ort/build/Linux/Release/_deps/abseil_cpp-src/absl/debugging/internal/elf_mem_image.cc
libonnxruntime_providers_tensorrt.so: /w/ort/build/Linux/Release/_deps/abseil_cpp-src/absl/debugging/internal/vdso_support.cc
== sm archs in CUDA provider:
    307 sm_87
== API version:
VERS_1.31.1
1.31.1
VERS_1.31.1
== max GLIBC symbol version:
libonnxruntime.so.1.31.1: GLIBC_2.34
libonnxruntime_providers_cuda.so: GLIBC_2.34
libonnxruntime_providers_tensorrt.so: GLIBC_2.34
```

Notes: there are no host x86 paths (`/usr/local/cuda-12.6/targets/x86_64*`, `/usr/lib/x86_64-linux-gnu`). The `/w/ort/...`
strings are `__FILE__` names of abseil sources (the CI build mounts the same `/w/ort` path); `/home/scratch.jdemouth_sw/...`
are strings inside NVIDIA's prebuilt fmha cubins that ship in the ORT source tree. Neither is a load path. `libcudnn.so.9`
is NEEDED by the TensorRT provider; the CUDA provider loads cuDNN at runtime (`NV_CUDNN_FRONTEND_USE_DYNAMIC_LOADING`; the
string `libcudnn.so.9` is present in it). `libcuda.so.1` comes from the L4T driver on the device. Max GLIBC symbol
version 2.34 (≤ 2.35 on JetPack 6).


## 2026-12-16 (CST) / 2026-12-17 (UTC) — rebuild with telemetry compiled OUT

**Reason.** Privacy: the owner wants no data leaving the device. The artifact above
(`ef05b3e3…451e8`) had ORT's 1DS telemetry linked in — `strings` on `libonnxruntime.so.1.31.1` found
`https://mobile.events.data.microsoft.com/OneCollector/1.0`, `Microsoft::Applications::Events::TelemetrySystem` and
`telemetry_1ds.cc`. Cause: ORT 1.31's `build.py` defaults `use_telemetry=True` (see `use_telemetry=True` in the
Namespace dumps in `build.log`) and emits `-Donnxruntime_USE_TELEMETRY=ON -Donnxruntime_TELEMETRY_BACKEND=1DS`.
Our engine's `with_telemetry(false)` only disables it at runtime; the owner wants the code absent.

**Change (`build.sh`, now sha256 `b62a0be447490aa86f9e5153ce92f415710ea70c610cf8f5fc78fe5038718ace`).**
- build.py: added `--no_telemetry` (`tools/ci_build/build_args.py:891-896`, sets `use_telemetry=False`). The deprecated
  `--use_telemetry` flag (`:897-901`, which forces it ON) is not passed.
- `--cmake_extra_defines` gained `onnxruntime_USE_TELEMETRY=OFF onnxruntime_TELEMETRY_BACKEND=AUTO`. build.py always
  emits `TELEMETRY_BACKEND=1DS` (`build.py:472-475`) even with `--no_telemetry`; the extra defines come later on the
  cmake line and win. With `USE_TELEMETRY=OFF`, `onnxruntime_USE_1DS_TELEMETRY` stays OFF (`cmake/CMakeLists.txt:198-204`).
- `inner` now fails before compiling unless `CMakeCache.txt` has `onnxruntime_USE_TELEMETRY:BOOL=OFF` and no
  `onnxruntime_TELEMETRY_BACKEND:STRING=1DS`.
- `LOG` variable (default `build.log`) so this run logs to `build-telemetry-off.log`. The old `build.log` is left as is,
  so its sha256 above still matches.
- `verify` adds per-library RUNPATH, `/opt/l4t` string counts and telemetry string counts.
- Unchanged: the CI script with the pipefail fix (`build-ort-jetson.sh` sha256 `9cec2390…a835`), the toolchain file with
  the implicit-sysroot RUNPATH handling (`docker/aarch64-jetson.cmake` sha256 `0e15ad21…f8e8`), patches 1-4, image
  `sha256:8e1e8512…7e79`, JOBS=6, `--memory 16g --memory-swap 16g --cpus 6`.
- Driver: `run-telemetry-off.sh` (sha256 `3670f9d6cad5d50265a19a7f3fc3ac160babf521f3759ea6df1aea33ec63caa7`) runs
  `build.sh start`, waits on the container, then always removes it.

**Source.** `ort/` had been removed by `build.sh clean`, so it was cloned again with `build.sh source`. The tag check
passed: `ORT 1.31.1 at 6af1a932e2286d5c58166085d24c68783033edee`. The build tree is new; only ccache was reused.

**Configure (from `build-telemetry-off.log`).** build.py Namespace: `use_telemetry=False`. Telemetry defines on the cmake
line, in order: `-Donnxruntime_USE_TELEMETRY=OFF -Donnxruntime_TELEMETRY_BACKEND=1DS … -Donnxruntime_USE_TELEMETRY=OFF
-Donnxruntime_TELEMETRY_BACKEND=AUTO`. Resulting `CMakeCache.txt`:
```
onnxruntime_TELEMETRY_BACKEND:STRING=AUTO
onnxruntime_USE_TELEMETRY:BOOL=OFF
onnxruntime_USE_WINDOWS_TELEMETRY:BOOL=OFF
ONNXRUNTIME_TELEMETRY_TENANT_TOKEN:STRING=
```
`_deps/` has no `matsdk*` or curl subproject. Ninja has 2074 edges; the telemetry-on tree also built
`_deps/matsdk_curl-build/…/libcurl.a`, the 1DS SDK's own copy of libcurl.

**Run.** Container start 2026-12-17T04:45:08Z, end 04:47:34Z, rc=0. In-container wall time 146 s; host wall time 148 s.
cgroup `memory.peak` = 3646455808 B (3.40 GiB, page cache included) against the 16 GiB cap. ccache:
1790 / 1793 compile hits (99.83 %; 601 direct, 1189 preprocessed), 3 misses. Cache size 0.21 / 5.00 GB.

**Packaging.** `./build.sh package`, the same as for the earlier artifact (CI `package` step with the pipefail fix).
Log: `package-telemetry-off.log`. The earlier artifact was renamed, not deleted, and its .sha256 was rewritten to match
the new name. `sha256sum -c` passes:
```
ef05b3e3cc9953b44536adbdcef4f1f7fa9ca05e2f0ef57519e14ad73ac451e8  onnxruntime-linux-aarch64-cuda-jp6-1.31.1.telemetry-on.tgz
```

**New artifact** (`out/onnxruntime-linux-aarch64-cuda-jp6-1.31.1.tgz`, 82001949 bytes, recorded in `out/…tgz.sha256`):
```
2f58003a393f89efafcb398a5d7b6b0c421e57cccb70cd3ae1e8a3ea62af5816  onnxruntime-linux-aarch64-cuda-jp6-1.31.1.tgz
```
Build log:
```
61bf7e9629d96ea9fa64a4daa7e5e3772e4dae1f2a058a7677bf0e9dd59cb71c  build-telemetry-off.log
```
`libonnxruntime.so.1.31.1` shrank from 34334200 to 30645696 bytes (BuildID `20e4754a…`). `libonnxruntime_providers_cuda.so`,
`_tensorrt.so` and `_shared.so` have the same sizes and BuildIDs as before (`3cffabe1…`, `e24492fa…`, `17f7eedc…`).

**Verification** (`./build.sh verify` in the image on the extracted new tgz; full output in `verify-telemetry-off.txt`,
sha256 `956a0d759d085beca63f4f9359f44c9b19af64ad3dce11b6a4fa20ceb16fadbc`). SHA256SUMS: all 4 libs OK. NEEDED/SONAME are
identical to the earlier verification. Tail:
```
== sm archs in CUDA provider:
    307 sm_87
== API version:
VERS_1.31.1
1.31.1
VERS_1.31.1
== max GLIBC symbol version:
libonnxruntime.so.1.31.1: GLIBC_2.34
libonnxruntime_providers_cuda.so: GLIBC_2.34
libonnxruntime_providers_tensorrt.so: GLIBC_2.34
== RUNPATH/RPATH per library:
libonnxruntime.so.1.31.1: RUNPATH)            Library runpath: [$ORIGIN]
libonnxruntime_providers_cuda.so: none
libonnxruntime_providers_shared.so: none
libonnxruntime_providers_tensorrt.so: none
== /opt/l4t strings (expect none):
libonnxruntime.so.1.31.1: 0
libonnxruntime_providers_cuda.so: 0
libonnxruntime_providers_shared.so: 0
libonnxruntime_providers_tensorrt.so: 0
== telemetry strings (expect 0 each):
libonnxruntime.so.1.31.1 events.data.microsoft.com: 0
libonnxruntime.so.1.31.1 OneCollector: 0
libonnxruntime.so.1.31.1 TelemetrySystem: 0
libonnxruntime.so.1.31.1 telemetry_1ds: 0
libonnxruntime_providers_cuda.so events.data.microsoft.com: 0
libonnxruntime_providers_cuda.so OneCollector: 0
libonnxruntime_providers_cuda.so TelemetrySystem: 0
libonnxruntime_providers_cuda.so telemetry_1ds: 0
libonnxruntime_providers_shared.so events.data.microsoft.com: 0
libonnxruntime_providers_shared.so OneCollector: 0
libonnxruntime_providers_shared.so TelemetrySystem: 0
libonnxruntime_providers_shared.so telemetry_1ds: 0
libonnxruntime_providers_tensorrt.so events.data.microsoft.com: 0
libonnxruntime_providers_tensorrt.so OneCollector: 0
libonnxruntime_providers_tensorrt.so TelemetrySystem: 0
libonnxruntime_providers_tensorrt.so telemetry_1ds: 0
```
Positive control: the same `strings -a | grep -c` run on the old library from the `.telemetry-on.tgz` gives
`events.data.microsoft.com: 2`, `OneCollector: 2`, `TelemetrySystem: 120`, `telemetry_1ds: 3`, `libcurl: 5`. The new
library gives 0 for each, and `libcurl` is 0 in every library. The remaining `https://` strings (11 / 4 / 0 / 1) are
operator-schema and documentation URLs (numpy, wikipedia, arxiv, docs.nvidia.com, RE2 wiki). They are not endpoints.

No GitHub Actions run, nothing run on the Jetson, nothing pushed or uploaded. After the run, `docker ps` lists no
`ort-jetson-*` container; the only running containers are the unrelated `yaniv256/gpu-worker` ones.

### Note (2026-12-17, from Cloister's on-device verification of 2f58003a…)

`libonnxruntime_providers_cuda.so` contains 51 copies of one host path:
`/home/scratch.svc_compute_arch/release/cuda_toolkit/r11.8/x86_64/.../targets/x86_64-linux/include`.
This is NVIDIA's build-farm path, embedded in prebuilt kernels from the CUDA 11.8 era. It is not this build host's path and not a load path. It belongs to the same class as the fmha cubin strings. It is listed here so that later reviews don't chase it again.
