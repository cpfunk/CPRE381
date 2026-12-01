# dh_07_load_use_mem.s
# Jamison Bice & Christopher Funk

.data
ptr:
    .word 0x10010004
val:
    .word 0x0000005A
copy:
    .word 0
out:
    .word 0

.text
.globl main

main:
    lui   tp, 0x10010          # tp = 0x10010000
    lw    t0, 0(tp)            # t0 = 0x10010004
    lw    t1, 0(t0)            # load-use stall on base rs1, t1 = 0x5a
    sw    t1, 8(tp)            # load-use stall on store data rs2
    lw    t2, 8(tp)            # store -> load same addr, t2 = 0x5a
    addi  t3, t2, 10           # t3 = 100
    sw    t3, 12(tp)           # out = 100
    wfi
