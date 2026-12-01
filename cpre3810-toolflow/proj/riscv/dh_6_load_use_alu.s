# dh_06_load_use_alu.s
# Jamison Bice & Christopher Funk

.data
vals:
    .word 40, 22
out:
    .word 0, 0

.text
.globl main

main:
    lui   tp, 0x10010          # tp = 0x10010000
    lw    t0, 0(tp)            # t0 = 40
    addi  t1, t0, 5            # load-use stall rs1, t1 = 45
    lw    t2, 4(tp)            # t2 = 22
    add   t3, t1, t2           # load-use stall rs2 + wb capture rs1, t3 = 67
    sw    t1, 8(tp)            # out[0] = 45
    sw    t3, 12(tp)           # out[1] = 67
    wfi
