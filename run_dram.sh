#!/bin/bash

module load cuda/11.6
nvcc dram_bandwidth.cu -o dram_bandwidth -arch=compute_80 -code=sm_80 -lcublas --ptxas-options=-v
./dram_bandwidth

# cuobjdump -sass -ptx sgemm > sgemm.ptx
# cuobjdump -elf sgemm > sgemm.elf
# nvdisasm sgemm > sgemm.elf