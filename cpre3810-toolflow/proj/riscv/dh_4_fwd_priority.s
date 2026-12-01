# dh_04_fwd_priority.s
# Jamison Bice & Christopher Funk

.data
out:
    .word 0, 0

.text
.globl main

main:
    lui   tp, 0x10010          # tp = 0x10010000
    addi  t0, x0, 10           # older write
    addi  t0, t0, 20           # newer write (30)
    addi  t1, t0, 5            # rs1 uses mem not wb, t1 = 35
    addi  t2, x0, 50           # older write
    addi  t2, x0, 70           # newer write
    add   t3, t1, t2           # rs2 uses mem not wb, t3 = 105
    sw    t1, 0(tp)            # out[0] = 35
    sw    t3, 4(tp)            # out[1] = 105
    wfi
