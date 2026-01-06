#include <cuda_runtime.h>
#include "cuda_runtime.h"
#include "device_launch_parameters.h"

#include <cstdio>
#include <cstdint>

const int BENCH_ITER = 1;

const int BLOCK = 128;

//  nvcc -std=c++11 globalm_align.cu -std=c++11 -o globalm_align
__global__ void offsetCopy(int *odata, int* idata, int offset)
{
    int xid = blockIdx.x * blockDim.x + threadIdx.x + offset;
    odata[xid] = idata[xid];
}

__global__ void strideCopy(float *odata, float* idata, int stride)
{
    int xid = (blockIdx.x*blockDim.x + threadIdx.x)*stride;
    odata[xid] = idata[xid];
}

void benchmark(size_t size_in_byte) {
    printf("%luMB (r+w)\n", size_in_byte / (1 << 20));

    double size_gb = (double)size_in_byte / (1 << 30);

    size_t n = size_in_byte / sizeof(float);
    int stride = 8;
    n *= stride;
    size_t grid = 1024;
    printf("%d, %d\n", n, grid);

    float *ws, *ws1;
    cudaMalloc(&ws, n*sizeof(float));
    cudaMalloc(&ws1, n*sizeof(float));

    cudaEvent_t start, stop;
    cudaEventCreate(&start);
    cudaEventCreate(&stop);
    float time_ms = 0.f;

    // warmup
    strideCopy<<<grid, BLOCK>>>(ws, ws1, stride);

    // copy
    cudaEventRecord(start);
    for (int i = BENCH_ITER - 1; i >= 0; --i) {
        strideCopy<<<grid, BLOCK>>>(
            ws,
            ws1, 
            stride);
    }
    cudaEventRecord(stop);
    cudaEventSynchronize(stop);

    cudaEventElapsedTime(&time_ms, start, stop);
    printf("copy %fGB/s\n", size_gb / stride * BENCH_ITER / ((double)time_ms / 1000));

    printf("---------------------------\n");

    cudaEventDestroy(start);
    cudaEventDestroy(stop);

    cudaFree(ws);
}

int main() {
    size_t size = (1lu << 20) * 4;

    // 4MB~16GB
    while (size <= (1lu << 29)) {
        benchmark(size);
        size *= 2;
    }
    

    return 0;
}