#!/bin/bash
# Build and package ONNX Runtime for Jetson Orin (JetPack 6 / L4T R36.4: CUDA 12.6, cuDNN 9, TensorRT 10.3, sm_87)
# with the CUDA and TensorRT execution providers. Run by .github/workflows/ort-jetson.yml; never on the Jetson.
#   build-ort-jetson.sh build   <ort-src> <ccache-dir>   inside nvcr.io/nvidia/l4t-jetpack (compiles; no GPU needed)
#   build-ort-jetson.sh package <ort-src> <out-dir>      lays out and tars the libraries + licences
# DRY_RUN=1 prints the build commands instead of running them (package always runs; it only copies files).
set -euo pipefail
ORT_VERSION=1.31.1
NAME="onnxruntime-linux-aarch64-cuda-jp6-$ORT_VERSION"
LIBS="libonnxruntime.so.$ORT_VERSION libonnxruntime_providers_shared.so libonnxruntime_providers_cuda.so libonnxruntime_providers_tensorrt.so"

run() { if [ "${DRY_RUN:-0}" = 1 ]; then printf '+'; printf ' %q' "$@"; echo; else "$@"; fi; }

cmd=${1:?build or package}; src=${2:?ORT source dir}
case "$cmd" in
build)
    ccache_dir=${3:?ccache dir}
    # The image must be the one the libraries are for: CUDA 12.6, cuDNN 9, TensorRT 10.3, aarch64.
    if [ "${DRY_RUN:-0}" != 1 ]; then
        [ "$(uname -m)" = aarch64 ] || { echo "not aarch64" >&2; exit 1; }
        /usr/local/cuda/bin/nvcc --version | grep -q 'release 12.6' || { echo "CUDA is not 12.6" >&2; exit 1; }
        grep -q '#define NV_TENSORRT_MAJOR 10' /usr/include/aarch64-linux-gnu/NvInferVersion.h
        grep -q '#define NV_TENSORRT_MINOR 3' /usr/include/aarch64-linux-gnu/NvInferVersion.h
        grep -rqs '#define CUDNN_MAJOR 9' /usr/include/ || { echo "cuDNN is not 9" >&2; exit 1; }
    fi
    run apt-get update
    run apt-get install -y --no-install-recommends git python3-pip python3-dev ccache build-essential
    # ORT 1.31 needs CMake >= 3.28; jammy ships 3.22.
    run python3 -m pip install --no-cache-dir 'cmake==3.31.6' 'ninja==1.11.1.4' 'numpy<2' packaging
    export CCACHE_DIR="$ccache_dir" CCACHE_MAXSIZE=5G CCACHE_COMPRESS=1
    run ccache --zero-stats
    # 4 vCPU / 16 GB runner: nvcc on the CUTLASS/flash-attention kernels can exceed 4 GB per job; run
    # 49920818782 was SIGKILLed (likely OOM) at 4 jobs, so 3 jobs x 1 nvcc thread (plus 8 GB swap in the workflow).
    # JetPack 6 ships CUDA 12.6. ORT 1.31.1's cmake/CMakeLists.txt:132 makes
    # onnxruntime_USE_FP4_QMOE a cmake_dependent_option defaulting ON under USE_CUDA,
    # and :1662 FATAL_ERRORs unless the CUDA compiler is >= 12.8 (runs 49700146753 and
    # 49702848862 died on exactly this). NOTE: DISABLE_FLOAT4_TYPES is a DIFFERENT
    # knob (float4 type support, :245/:1245) — it does not gate QMoE; the first fix
    # targeted the wrong variable. cmake_dependent_option respects a pre-set value,
    # so one -D on the real knob settles it. FP4 QMoE kernels are irrelevant to our
    # fp16/int8 voice models.
    # cudnn-frontend vs CUDA 12.6 (run 49704240438: cudnn_fe_call.cc / cudnn_common.cc,
    # "'cudaLibraryLoadData' was not declared"). ORT 1.31.1 fetches cudnn-frontend v1.27.0
    # (cmake/deps.txt). Its experimental/attention_utils.h:202 stubs the CUDA 12.8 library
    # APIs (cudaLibraryLoadData/GetKernel/Unload, cudaKernelSetAttributeForDevice) when
    # CUDART_VERSION < 12080 -- but only when NOT dynamically loading, because upstream's
    # dynamic path resolves them by name with dlsym. ORT builds the CUDA EP with
    # NV_CUDNN_FRONTEND_USE_DYNAMIC_LOADING (onnxruntime_providers_cuda.cmake:398) AND its own
    # patch cudnn_frontend_win_dynamic_loading.patch turns that dlsym macro into a direct call,
    # so on CUDA < 12.8 the direct call names a function 12.6 does not declare. Fix: make the
    # stub branch depend on CUDART_VERSION alone. The stubs return cudaErrorNotSupported; they
    # back only the sm90/sm100 NVRTC "OSS" SDPA / RMSNorm engines, which never run on sm_87.
    # Those four are the only CUDA runtime symbols in cudnn-frontend 1.27.0's shim calls
    # absent from the CUDA 12.6 headers (checked against cuda_runtime_api.h 12.6.77).
    # Chosen over pinning an older cudnn-frontend (ORT 1.31's cuDNN code targets 1.27's API)
    # and over dropping the CUDA EP's cuDNN-frontend path (no ORT option for that).
    fe_cmake="$src/cmake/external/cudnn_frontend.cmake"
    fe_patch="$src/cmake/patches/cudnn_frontend/cudnn_frontend_cuda126_stubs.patch"
    grep -q '^cudnn_frontend;https://github.com/NVIDIA/cudnn-frontend/archive/refs/tags/v1.27.0.zip;1e4c9a464d3437e388ab0163f3be068dba783c08$' \
        "$src/cmake/deps.txt" || { echo "cudnn_frontend pin moved; recheck the CUDA 12.6 patch" >&2; exit 1; }
    cat > "$fe_patch" <<'PATCH'
--- a/include/cudnn_frontend/experimental/attention_utils.h
+++ b/include/cudnn_frontend/experimental/attention_utils.h
@@ -199,7 +199,7 @@
 // will reject the configuration before these are called.
 // ============================================================
 
-#if !defined(NV_CUDNN_FRONTEND_USE_DYNAMIC_LOADING) && defined(CUDART_VERSION) && CUDART_VERSION < 12080
+#if defined(CUDART_VERSION) && CUDART_VERSION < 12080
 
 // Stubs that return errors — OSS engines require CUDA 12.8+.
 inline cudaError_t
PATCH
    if ! grep -q cudnn_frontend_cuda126_stubs.patch "$fe_cmake"; then
        python3 - "$fe_cmake" <<'PY'
import sys
p = sys.argv[1]
s = open(p).read()
old = "cudnn_frontend_win_arm64_compat.patch\n"
assert s.count(old) == 1, "cudnn_frontend.cmake PATCH_COMMAND layout changed"
s = s.replace(old, "cudnn_frontend_win_arm64_compat.patch &&\n"
              "                ${Patch_EXECUTABLE} --binary --ignore-whitespace -p1 < "
              "${PROJECT_SOURCE_DIR}/patches/cudnn_frontend/cudnn_frontend_cuda126_stubs.patch\n")
open(p, "w").write(s)
PY
    fi
    grep -n 'Patch_EXECUTABLE' "$fe_cmake"
    run python3 "$src/tools/ci_build/build.py" \
        --build_dir "$src/build/Linux" --config Release \
        --build_shared_lib --parallel 3 --nvcc_threads 1 --skip_tests --skip_submodule_sync \
        --use_cuda --cuda_home /usr/local/cuda --cudnn_home /usr/lib/aarch64-linux-gnu \
        --use_tensorrt --tensorrt_home /usr/lib/aarch64-linux-gnu \
        --cmake_generator Ninja --allow_running_as_root --compile_no_warning_as_error \
        --cmake_extra_defines CMAKE_CUDA_ARCHITECTURES=87 onnxruntime_BUILD_UNIT_TESTS=OFF \
            onnxruntime_USE_FP4_QMOE=OFF \
            CMAKE_C_COMPILER_LAUNCHER=ccache CMAKE_CXX_COMPILER_LAUNCHER=ccache CMAKE_CUDA_COMPILER_LAUNCHER=ccache
    run ccache --show-stats
    ;;
package)
    out=${3:?output dir}
    bin="$src/build/Linux/Release"
    stage="$out/stage/$NAME"
    command -v file >/dev/null || { apt-get update -qq && apt-get install -y -qq --no-install-recommends file; }
    rm -rf "$out/stage"; mkdir -p "$stage/lib"
    for lib in $LIBS; do
        [ -f "$bin/$lib" ] || { echo "missing $bin/$lib" >&2; exit 1; }
        cp "$bin/$lib" "$stage/lib/$lib"
        file "$stage/lib/$lib" | grep -q 'ELF 64-bit LSB shared object, ARM aarch64' || { echo "$lib is not aarch64 ELF" >&2; exit 1; }
    done
    if [ "${DRY_RUN:-0}" != 1 ]; then
        # sm_87 code must be in the CUDA provider (the reason this build exists).
        cuobjdump --list-elf "$stage/lib/libonnxruntime_providers_cuda.so" | grep sm_87 >/dev/null || { echo "no sm_87 in CUDA provider" >&2; exit 1; }
        # The engine needs C API 31.
        grep -a -q "$ORT_VERSION" "$stage/lib/libonnxruntime.so.$ORT_VERSION"
    fi
    cp "$src/LICENSE" "$src/ThirdPartyNotices.txt" "$stage/"
    cp "$src/VERSION_NUMBER" "$stage/"
    (cd "$stage" && sha256sum lib/* > SHA256SUMS)
    # Deterministic archive: sorted names, fixed owner and mtime.
    tar --sort=name --owner=0 --group=0 --numeric-owner --mtime='2000-01-01 00:00Z' \
        -C "$out/stage" -czf "$out/$NAME.tgz" "$NAME"
    rm -rf "$out/stage"
    tar -tzvf "$out/$NAME.tgz"
    ;;
*) echo "unknown command $cmd" >&2; exit 2 ;;
esac
