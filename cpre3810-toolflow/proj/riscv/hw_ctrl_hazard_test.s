# hw_ctrl_hazard_test.s
# Jamison Bice & Christopher Funk

.data
test_val:
    .word 42
result_out:
    .word 0
trap_mem:
    .word 0
jump_ptr:
    .word 0

.text
.globl main

main:
    lui   tp, 0x10010          # tp = 0x10010000
    addi  s0, x0, 0
    addi  t0, x0, 10
    addi  t1, x0, 10
    addi  t2, x0, -5

    # beq + flush reg/mem write
    beq   t0, t2, exit         # not taken
    beq   t0, t1, beq_pass     # taken
    addi  s0, s0, 1000         # flushed
    sw    t0, 8(tp)            # flushed
beq_pass:
    addi  s0, s0, 1            # s0 = 1

    # bne + flush ctrl instructions
    addi  t3, x0, 20
    bne   t0, t1, exit         # not taken
    bne   t0, t3, bne_pass     # taken
    jal   x0, exit             # flushed
    beq   t0, t1, exit         # flushed
bne_pass:
    addi  s0, s0, 2            # s0 = 3

    # blt
    blt   t0, t2, exit         # not taken
    blt   t2, t0, blt_pass     # taken
    addi  s0, s0, 1000         # flushed
    addi  s0, s0, 1000         # flushed
blt_pass:
    addi  s0, s0, 4            # s0 = 7

    # bge
    bge   t2, t0, exit         # not taken
    bge   t0, t2, bge_pass     # taken
    addi  s0, s0, 1000         # flushed
    addi  s0, s0, 1000         # flushed
bge_pass:
    addi  s0, s0, 8            # s0 = 15

    # bltu
    bltu  t2, t0, exit         # not taken
    bltu  t0, t2, bltu_pass    # taken
    addi  s0, s0, 1000         # flushed
    addi  s0, s0, 1000         # flushed
bltu_pass:
    addi  s0, s0, 16           # s0 = 31

    # bgeu
    bgeu  t0, t2, exit         # not taken
    bgeu  t2, t0, bgeu_pass    # taken
    addi  s0, s0, 1000         # flushed
    addi  s0, s0, 1000         # flushed
bgeu_pass:
    addi  s0, s0, 32           # s0 = 63

    # load-use stall into beq + wb capture
    addi  t5, x0, 42
    lw    t6, 0(tp)
    beq   t6, t5, lu_br_pass   # stall 1 cycle then take
    addi  s0, s0, 1000         # flushed
    sw    t0, 8(tp)            # flushed
lu_br_pass:
    addi  s0, s0, 64           # s0 = 127

    # jal
    jal   x0, jal_pass
    addi  s0, s0, 1000         # flushed
    sw    t0, 8(tp)            # flushed
jal_pass:
    addi  s0, s0, 128          # s0 = 255

    # jalr with ex/mem fwd
    auipc t4, 0
    addi  t4, t4, 20
    jalr  x0, t4, 0            # jump to jalr_fwd_pass
    addi  s0, s0, 1000         # flushed
    sw    t0, 8(tp)            # flushed
jalr_fwd_pass:
    addi  s0, s0, 256          # s0 = 511

    # jalr with load-use stall
    auipc t4, 0
    addi  t4, t4, 28
    sw    t4, 12(tp)
    lw    t6, 12(tp)
    jalr  x0, t6, 0            # stall 1 cycle then jump
    addi  s0, s0, 1000         # flushed
    sw    t0, 8(tp)            # flushed
jalr_lu_pass:
    addi  s0, s0, 512          # s0 = 1023

    # call & return
    jal   ra, sub_test
after_sub:
    addi  s0, s0, 1024         # flushed on call, runs on return -> 3071 (0xbff)
    sw    s0, 4(tp)            # result_out = 3071
    jal   x0, exit
    addi  s0, s0, 1000         # flushed
    sw    t0, 8(tp)            # flushed

sub_test:
    addi  s0, s0, 1024         # s0 = 2047
    jalr  x0, ra, 0            # return
    addi  s0, s0, 1000         # flushed
    sw    t0, 8(tp)            # flushed

exit:
    wfi
