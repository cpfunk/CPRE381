# dh_03_wb_de_bypass.s
# Jamison Bice & Christopher Funk

.data
out:
    .word 0, 0

.text
.globl main

main:
    lui   tp, 0x10010          # tp = 0x10010000
    addi  t0, x0, 100
    addi  t1, x0, 200
    addi  t2, x0, 5
    add   s0, t0, x0           # wb -> de bypass rs1, s0 = 100
    add   s1, x0, t1           # wb -> de bypass rs2, s1 = 200
    sw    s0, 0(tp)            # out[0] = 100
    sw    s1, 4(tp)            # out[1] = 200
    wfi
