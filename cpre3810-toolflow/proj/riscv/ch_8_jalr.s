# ch_08_jalr.s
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
    addi  t0, x0, 7
    auipc t1, 0
    addi  t1, t1, 16
    jalr  ra, t1, 4            # jump to target
    addi  s0, s0, 1000         # flushed
    sw    t0, 4(tp)            # flushed
target:
    addi  s0, s0, 9            # s0 = 9
    sw    s0, 0(tp)
    wfi
