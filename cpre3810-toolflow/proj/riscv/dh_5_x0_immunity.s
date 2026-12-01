# dh_05_x0_immunity.s
# Jamison Bice & Christopher Funk

.data
val:
    .word 0x000000AA
out:
    .word 0

.text
.globl main

main:
    lui   tp, 0x10010          # tp = 0x10010000
    addi  t0, x0, 55
    addi  x0, t0, 99           # try ex/mem write to x0
    addi  t1, x0, 10           # t1 = 10
    addi  x0, t0, 88           # try mem/wb write to x0
    addi  t2, x0, 20
    add   t3, t2, x0           # t3 = 20
    lw    x0, 0(tp)            # load to x0 shouldn't stall or fwd
    addi  t4, x0, 30           # t4 = 30
    add   t5, t1, t3
    add   t5, t5, t4           # t5 = 60
    sw    t5, 4(tp)            # out = 60
    wfi
