# dh_02_mem_wb_fwd.s
# Jamison Bice & Christopher Funk

.data
out:
    .word 0, 0

.text
.globl main

main:
    lui   tp, 0x10010          # tp = 0x10010000
    addi  t0, x0, 15
    addi  t1, x0, 25
    addi  t2, t0, 5            # mem/wb -> ex rs1, t2 = 20
    add   t3, t0, t1           # mem/wb -> ex rs2, t3 = 40
    addi  t4, x0, 99
    sw    t3, 0(tp)            # mem/wb -> ex store data, out[0] = 40
    sw    t2, 4(tp)            # out[1] = 20
    wfi
