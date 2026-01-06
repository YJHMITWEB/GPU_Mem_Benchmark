#!/bin/bash

module load cuda/11.6
nvcc l2cache_bandwidth.cu -o l2cache_bandwidth -arch=compute_80 -code=sm_80 -lcublas --ptxas-options=-v
./l2cache_bandwidth

# cuobjdump -sass -ptx sgemm > sgemm.ptx
# cuobjdump -elf sgemm > sgemm.elf
# nvdisasm sgemm > sgemm.elf