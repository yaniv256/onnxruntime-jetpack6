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
