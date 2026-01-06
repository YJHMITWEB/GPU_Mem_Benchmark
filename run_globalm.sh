#!/bin/bash

module load cuda/11.6
nvcc globalm_align.cu -o globalm_align -arch=compute_80 -code=sm_80 -lcublas --ptxas-options=-v
./globalm_align

# cuobjdump -sass -ptx sgemm > sgemm.ptx
# cuobjdump -elf sgemm > sgemm.elf
# nvdisasm sgemm > sgemm.elf