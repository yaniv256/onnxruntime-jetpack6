# x86_64 cross environment for Jetson Orin JetPack 6.1 (L4T R36.4). Official NVIDIA packages only:
#  host: CUDA 12.6.68 x86_64 nvcc (developer.download.nvidia.com ubuntu2204 repo) + Ubuntu 22.04 aarch64 gcc 11 (glibc 2.35 = JP6 rootfs)
#  target: the JetPack r36.4 arm64 debs (repo.download.nvidia.com/jetson/common r36.4), unpacked with dpkg -x
FROM ubuntu:22.04
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl gnupg python3 python3-pip git ccache file \
      g++-aarch64-linux-gnu gcc-aarch64-linux-gnu binutils-aarch64-linux-gnu libc6-dev-arm64-cross build-essential unzip
RUN curl -fsSL -o /tmp/k.deb https://developer.download.nvidia.com/compute/cuda/repos/ubuntu2204/x86_64/cuda-keyring_1.1-1_all.deb && dpkg -i /tmp/k.deb && \
    apt-get update && apt-get install -y --no-install-recommends \
      cuda-nvcc-12-6=12.6.68-1 cuda-nvvm-12-6=12.6.68-1 cuda-crt-12-6=12.6.68-1 cuda-cuobjdump-12-6=12.6.68-1 && rm -rf /var/lib/apt/lists/*
RUN set -e; B=https://repo.download.nvidia.com/jetson/common/pool/main; mkdir -p /tmp/d /tmp/x /opt/l4t; cd /tmp/d; \
    for f in c/cuda-cudart/cuda-cudart-12-6_12.6.68-1 c/cuda-cudart/cuda-cudart-dev-12-6_12.6.68-1 c/cuda-cudart/cuda-driver-dev-12-6_12.6.68-1 \
      c/cuda-cccl/cuda-cccl-12-6_12.6.37-1 c/cuda-nvcc/cuda-crt-12-6_12.6.68-1 c/cuda-nvcc/cuda-nvcc-12-6_12.6.68-1 c/cuda-nvtx/cuda-nvtx-12-6_12.6.68-1 c/cuda-nvrtc/cuda-nvrtc-dev-12-6_12.6.68-1 \
      libc/libcublas/libcublas-12-6_12.6.1.4-1 libc/libcublas/libcublas-dev-12-6_12.6.1.4-1 \
      libc/libcufft/libcufft-12-6_11.2.6.59-1 libc/libcufft/libcufft-dev-12-6_11.2.6.59-1 \
      libc/libcurand/libcurand-12-6_10.3.7.68-1 libc/libcurand/libcurand-dev-12-6_10.3.7.68-1; do \
      curl -fsSL -o x.deb "$B/${f}_arm64.deb"; dpkg -x x.deb /tmp/x; done; \
    cp -a /tmp/x/usr/local/cuda-12.6/targets/aarch64-linux /usr/local/cuda-12.6/targets/; rm -rf /tmp/x; \
    for f in c/cudnn/libcudnn9-cuda-12_9.3.0.75-1 c/cudnn/libcudnn9-dev-cuda-12_9.3.0.75-1 \
      t/tensorrt/libnvinfer10_10.3.0.30-1+cuda12.5 t/tensorrt/libnvinfer-dev_10.3.0.30-1+cuda12.5 \
      t/tensorrt/libnvinfer-headers-dev_10.3.0.30-1+cuda12.5 t/tensorrt/libnvinfer-headers-plugin-dev_10.3.0.30-1+cuda12.5 \
      t/tensorrt/libnvinfer-plugin10_10.3.0.30-1+cuda12.5 t/tensorrt/libnvinfer-plugin-dev_10.3.0.30-1+cuda12.5 \
      t/tensorrt/libnvonnxparsers10_10.3.0.30-1+cuda12.5 t/tensorrt/libnvonnxparsers-dev_10.3.0.30-1+cuda12.5; do \
      curl -fsSL -o x.deb "$B/${f}_arm64.deb"; dpkg -x x.deb /opt/l4t; done; rm -rf /tmp/d; \
    I=/opt/l4t/usr/include/aarch64-linux-gnu; for h in $I/cudnn*_v9.h; do ln -s $(basename $h) ${h%_v9.h}.h; done; \
    L=/opt/l4t/usr/lib/aarch64-linux-gnu; [ -e $L/libcudnn.so ] || ln -s libcudnn.so.9 $L/libcudnn.so; \
    mkdir -p /opt/trt /opt/cudnn; for d in /opt/trt /opt/cudnn; do ln -s $I $d/include; ln -s $L $d/lib; done
RUN python3 -m pip install --no-cache-dir 'cmake==3.31.6' 'ninja==1.11.1.4' 'numpy<2' packaging
