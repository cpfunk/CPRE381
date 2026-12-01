# ch_01_beq.s
# Jamison Bice & Christopher Funk

.data
out:
    .word 0
trap_mem:
    .word 0

.text
.globl main

main:
    lui   tp, 0x10010          # tp = 0x10010000
    addi  s0, x0, 0
    addi  t0, x0, 10
    addi  t1, x0, 10
    addi  t2, x0, -5
    beq   t0, t2, done         # not taken
    addi  s0, s0, 1
    beq   t0, t1, pass         # taken
    addi  s0, s0, 1000         # flushed
    sw    t0, 4(tp)            # flushed
pass:
    addi  s0, s0, 2            # s0 = 3
done:
    sw    s0, 0(tp)
    wfi
