# dh_01_ex_mem_fwd.s
# Jamison Bice & Christopher Funk

.data
out:
    .word 0

.text
.globl main

main:
    lui   tp, 0x10010          # tp = 0x10010000
    addi  t0, x0, 12
    addi  t1, t0, 8            # ex/mem -> ex rs1, t1 = 20
    add   t2, t0, t1           # ex/mem -> ex rs2, t2 = 32
    add   t3, t2, t2           # ex/mem -> ex rs1 & rs2, t3 = 64
    sw    t3, 0(tp)            # ex/mem -> ex store data, out = 64
    wfi
