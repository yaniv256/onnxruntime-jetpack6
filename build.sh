#!/bin/bash
# Cross-compile ONNX Runtime 1.31.1 (CUDA + TensorRT EPs) for Jetson Orin, JetPack 6.1 / L4T r36.4
# (CUDA 12.6.68, cuDNN 9.3.0, TensorRT 10.3.0, sm_87, aarch64, glibc 2.35) on an x86_64 host, in Docker.
# Owner rule: built on WSL, not GitHub Actions; never on the Jetson.
#
#   ./build.sh image     build the cross image (ubuntu:22.04 + aarch64 gcc 11 + x86 nvcc 12.6.68 + JetPack r36.4 arm64 debs)
#   ./build.sh source    clone ORT at the pinned v1.31.1 commit (+ submodules)
#   ./build.sh start     launch the detached build container "ort-jetson-xbuild" (log: build.log)
#   ./build.sh status    progress / memory / disk
#   ./build.sh package   package + verify with the CI's scripts/build-ort-jetson.sh "package" step -> out/*.tgz + .sha256
#   ./build.sh verify    file/readelf checks on the packaged libraries
#   ./build.sh clean     delete intermediates (keeps ccache/, out/, logs)
#   ./build.sh inner     (runs inside the container)
#
# Flags and patches come from heycode origin/ci/ort-jetson-cuda126:scripts/build-ort-jetson.sh (copied here as
# build-ort-jetson.sh). Its "build" step is invoked with DRY_RUN=1, which applies the cudnn-frontend CUDA 12.6 stub
# patch for real and only prints the native build commands; the real build.py call below uses the same flags plus
# the cross toolchain file.
#
# Why not nvcr.io/nvidia/jetpack-linux-aarch64-crosscompile-x86:6.1: 30.4 GB compressed (~60+ GB unpacked) does not
# fit this host's disk budget. The image here uses the same NVIDIA packages (repo.download.nvidia.com r36.4 arm64 debs
# and the x86_64 cuda 12.6.68 nvcc) — see docker/Dockerfile.
set -euo pipefail
W=$(cd "$(dirname "$0")" && pwd)
IMAGE=ort-jetson-cross:jp61
NAME=ort-jetson-xbuild
ORT_VERSION=1.31.1
ORT_COMMIT=6af1a932e2286d5c58166085d24c68783033edee
JOBS=${JOBS:-6}             # shared host: 6 x nvcc (2-3 GB each) under the 16g cap
LOG=${LOG:-build.log}       # build log name under $W (inner appends); 2026-12-17 telemetry-off rebuild: build-telemetry-off.log
MEM=${MEM:-16g}             # container hard memory cap (no extra swap)
ASSET=onnxruntime-linux-aarch64-cuda-jp6-$ORT_VERSION.tgz

case "${1:?command}" in
image)
    docker build -t "$IMAGE" "$W/docker" 2>&1 | tee "$W/image.log" | tail -3
    ;;
source)
    rm -rf "$W/ort"
    git clone -q --filter=blob:none --no-checkout https://github.com/microsoft/onnxruntime.git "$W/ort"
    tag=$(git -C "$W/ort" ls-remote origin "refs/tags/v$ORT_VERSION" | awk '{print $1}')
    [ "$tag" = "$ORT_COMMIT" ] || { echo "v$ORT_VERSION is $tag, pinned $ORT_COMMIT" >&2; exit 1; }
    git -C "$W/ort" checkout -q "$ORT_COMMIT"
    git -C "$W/ort" submodule update -q --init --recursive --depth 1
    [ "$(cat "$W/ort/VERSION_NUMBER")" = "$ORT_VERSION" ]
    echo "ORT $ORT_VERSION at $(git -C "$W/ort" rev-parse HEAD)"
    ;;
start)
    docker image inspect "$IMAGE" >/dev/null 2>&1 || "$0" image
    [ -f "$W/ort/VERSION_NUMBER" ] || "$0" source
    mkdir -p "$W/ccache"
    docker rm -f "$NAME" >/dev/null 2>&1 || true
    docker run -d --name "$NAME" --user "$(id -u):$(id -g)" -e HOME=/tmp -e JOBS="$JOBS" -e LOG="$LOG" \
        --memory "$MEM" --memory-swap "$MEM" --cpus "$JOBS" \
        -v "$W:/w" "$IMAGE" bash /w/build.sh inner
    ;;
inner)
    exec > >(tee -a "/w/$LOG") 2>&1
    echo "=== start $(date -Is) jobs=$JOBS"
    start=$(date +%s)
    export CCACHE_DIR=/w/ccache CCACHE_MAXSIZE=5G CCACHE_COMPRESS=1 PATH=/usr/local/cuda-12.6/bin:$PATH
    export CUDAHOSTCXX=aarch64-linux-gnu-g++ CC=aarch64-linux-gnu-gcc CXX=aarch64-linux-gnu-g++
    ( while sleep 60; do echo "$(date +%s) $(cat /sys/fs/cgroup/memory.current) $(cat /sys/fs/cgroup/memory.peak)"; done ) >> /w/mem.log &
    # CI patches (cudnn-frontend CUDA<12.8 stub); DRY_RUN prints, but does not run, the native apt/pip/build commands.
    DRY_RUN=1 bash /w/build-ort-jetson.sh build /w/ort /w/ccache
    grep -q 'CUDART_VERSION) && CUDART_VERSION < 12080' /w/ort/cmake/patches/cudnn_frontend/cudnn_frontend_cuda126_stubs.patch
    # ORT source patches for CUDA 12.6 that the CI recipe lacks (it was OOM-killed before reaching these TUs):
    #   ort-cuda126-cccl25-bitcast.patch  atomic/common.cuh uses cuda::std::bit_cast; CUDA 12.6 ships CCCL 2.5.0
    #                                     which has none. Same-width integral static_cast is bit-identical (C++20).
    #   ort-cuda126-fp4-gemv-maxm.patch   matmul_block_scaled_fp4.cu uses kFp4ScalarGemvMaxM outside the
    #                                     CUDA_VERSION >= 12080 block that defines it.
    for p in /w/ort-cuda126-*.patch; do
        if git -C /w/ort apply --check "$p" 2>/dev/null; then git -C /w/ort apply "$p"; echo "applied $p"
        else git -C /w/ort apply --reverse --check "$p"; echo "already applied $p"; fi   # else fail
    done
    ccache --zero-stats
    args=(--build_dir /w/ort/build/Linux --config Release
        --build_shared_lib --nvcc_threads 1 --skip_tests --skip_submodule_sync
        --use_cuda --cuda_home /usr/local/cuda-12.6 --cudnn_home /opt/cudnn
        --use_tensorrt --tensorrt_home /opt/trt
        --cmake_generator Ninja --allow_running_as_root --compile_no_warning_as_error
        --no_telemetry
        --cmake_extra_defines CMAKE_TOOLCHAIN_FILE=/w/docker/aarch64-jetson.cmake CMAKE_CUDA_ARCHITECTURES=87
            onnxruntime_BUILD_UNIT_TESTS=OFF onnxruntime_USE_FP4_QMOE=OFF
            onnxruntime_USE_TELEMETRY=OFF onnxruntime_TELEMETRY_BACKEND=AUTO
            CUDA_cuda_driver_LIBRARY=/usr/local/cuda-12.6/targets/aarch64-linux/lib/stubs/libcuda.so
            CUDA_CUDA_LIBRARY=/usr/local/cuda-12.6/targets/aarch64-linux/lib/stubs
            CMAKE_C_COMPILER_LAUNCHER=ccache CMAKE_CXX_COMPILER_LAUNCHER=ccache CMAKE_CUDA_COMPILER_LAUNCHER=ccache)
    python3 /w/ort/tools/ci_build/build.py --update --parallel "$JOBS" "${args[@]}"
    # Privacy (2026-12-17): 1DS telemetry must be compiled out, not merely disabled at runtime.
    # build.py >= 1.31 defaults use_telemetry=True and always emits TELEMETRY_BACKEND=1DS; --no_telemetry plus the
    # later -D overrides above win. Fail before compiling if the cache still says otherwise.
    cache=/w/ort/build/Linux/Release/CMakeCache.txt
    grep -E '^onnxruntime_(USE_TELEMETRY|TELEMETRY_BACKEND|USE_WINDOWS_TELEMETRY)[:=]' "$cache"
    grep -qx 'onnxruntime_USE_TELEMETRY:BOOL=OFF' "$cache" || { echo "telemetry not OFF in CMakeCache" >&2; exit 1; }
    ! grep -qE '^onnxruntime_TELEMETRY_BACKEND:STRING=1DS$' "$cache" || { echo "1DS backend in CMakeCache" >&2; exit 1; }
    # Keep going past failed TUs (-k 0) so one pass surfaces every compile error; ninja + ccache keep the progress.
    # Memory: 16g cap and JOBS<=6 (nvcc/cicc on CUTLASS/flash-attention TUs take 2-3 GB each).
    echo "=== build pass jobs=$JOBS $(date -Is)"
    rc=0; cmake --build /w/ort/build/Linux/Release -- -k 0 -j "$JOBS" || rc=$?
    ccache --show-stats || true
    echo "=== end $(date -Is) rc=$rc wall=$(( $(date +%s) - start ))s peak_mem_bytes=$(cat /sys/fs/cgroup/memory.peak)"
    exit $rc
    ;;
status)
    docker ps -a --filter name="^$NAME\$" --format '{{.Names}} {{.Status}}'
    docker stats --no-stream --format '{{.MemUsage}} {{.CPUPerc}}' "$NAME" 2>/dev/null || true
    grep -E '^\[[0-9]+/[0-9]+\]' "$W/build.log" | tail -1 | cut -c1-200
    grep -E '^=== |error:|FAILED' "$W/build.log" | tail -5 | cut -c1-300
    tail -1 "$W/mem.log" 2>/dev/null
    df -h / | tail -1; free -g | sed -n 2p
    ;;
package)
    mkdir -p "$W/out"
    docker run --rm --user "$(id -u):$(id -g)" -e HOME=/tmp -e PATH=/usr/local/cuda-12.6/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin \
        -v "$W:/w" "$IMAGE" bash /w/build-ort-jetson.sh package /w/ort /w/out
    (cd "$W/out" && sha256sum "$ASSET" > "$ASSET.sha256" && cat "$ASSET.sha256")
    ;;
verify)
    rm -rf "$W/out/verify"; mkdir -p "$W/out/verify"
    tar -xzf "$W/out/$ASSET" -C "$W/out/verify"
    docker run --rm --user "$(id -u):$(id -g)" -v "$W/out/verify:/v" "$IMAGE" bash -c '
        set -e; cd /v/*; sha256sum -c SHA256SUMS; cd lib; ls -l
        for f in *.so*; do echo "== $f"; file -b "$f" | cut -c1-120
          aarch64-linux-gnu-readelf -d "$f" | grep -E "SONAME|NEEDED|RPATH|RUNPATH" | sed "s/^ *//"; done
        echo "== host x86 path / x86-64 references:"; for f in *.so*; do strings -a "$f" | grep -E "^/(usr/local/cuda-12.6/targets/x86_64|usr/lib/x86_64-linux-gnu|w/|home/)" | sort -u | head -5 | sed "s|^|$f: |"; done
        echo "== sm archs in CUDA provider:"; /usr/local/cuda-12.6/bin/cuobjdump --list-elf libonnxruntime_providers_cuda.so | grep -o "sm_[0-9]*" | sort | uniq -c
        echo "== API version:"; strings -a libonnxruntime.so.1.31.1 | grep -m3 -E "^1\.31\.1$|VERS_1.31.1"
        echo "== max GLIBC symbol version:"; for f in *.so*; do aarch64-linux-gnu-objdump -T "$f" | grep -o "GLIBC_[0-9.]*" | sort -uV | tail -1 | sed "s|^|$f: |"; done
        echo "== RUNPATH/RPATH per library:"; for f in *.so*; do echo "$f: $(aarch64-linux-gnu-readelf -d "$f" | grep -oE "R(UN)?PATH.*" || echo none)"; done
        echo "== /opt/l4t strings (expect none):"; for f in *.so*; do echo "$f: $(strings -a "$f" | grep -c /opt/l4t)"; done
        echo "== telemetry strings (expect 0 each):"; for f in *.so*; do for s in events.data.microsoft.com OneCollector TelemetrySystem telemetry_1ds; do echo "$f $s: $(strings -a "$f" | grep -c "$s")"; done; done'
    rm -rf "$W/out/verify"
    ;;
clean)
    docker rm -f "$NAME" >/dev/null 2>&1 || true
    rm -rf "$W/ort"
    du -sh "$W"/* 2>/dev/null
    ;;
*) echo "unknown command $1" >&2; exit 2 ;;
esac
