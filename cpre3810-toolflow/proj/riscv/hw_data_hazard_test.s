# hw_data_hazard_test.s
# Jamison Bice & Christopher Funk

.data
buf:
    .word 0, 0, 0, 0
ptr_buf2:
    .word 0x10010008

.text
.globl main

main:
    lui   tp, 0x10010          # tp = 0x10010000
    addi  tp, tp, 0

    # ex/mem -> ex
    addi  t0, x0, 15
    add   t1, t0, t0           # t1 = 30

    # mem/wb -> ex and combo
    addi  t2, x0, 7
    addi  t3, x0, 4
    sub   t4, t2, t0           # t4 = -8
    add   t5, t2, t3           # t5 = 11
    add   t6, t4, t5           # mem/wb rs1 + ex/mem rs2, t6 = 3

    # wb -> de bypass
    addi  s0, x0, 100
    addi  s1, x0, 200
    addi  s2, x0, 300
    add   s3, s0, t0           # s3 = 115
    add   s4, t0, s1           # s4 = 215

    # ex/mem priority over mem/wb
    addi  a0, x0, 10
    addi  a0, a0, 20
    addi  a1, a0, 5            # a1 = 35

    # x0 immunity
    addi  x0, t0, 99
    addi  a2, x0, 42           # a2 = 42
    addi  x0, t0, 88
    lw    x0, 16(tp)           # load to x0
    add   a3, x0, t6           # a3 = 3

    # store hazards
    addi  s5, tp, 4
    addi  s6, x0, 0x5A
    sw    s6, 4(s5)            # mem/wb base + ex/mem data, buf[2] = 0x5a
    sw    t1, 4(tp)
    addi  a6, x0, 1
    sw    s6, 12(tp)
    addi  a7, x0, 0x33
    addi  a6, x0, 2
    sw    a7, 4(tp)            # mem/wb store data, buf[1] = 0x33

    # load-use stalls and wb capture
    lw    s7, 8(tp)            # s7 = 0x5a
    addi  s8, s7, 6            # s8 = 96
    lw    s9, 8(tp)
    add   s10, s8, s9          # stall rs2 + capture rs1, s10 = 186
    addi  a6, x0, 14
    lw    s11, 8(tp)
    add   a4, s11, a6          # stall rs1 + capture rs2, a4 = 104

    # load-use base, load-to-store, store-to-load
    lw    s5, 16(tp)           # s5 = 0x10010008
    lw    s11, 0(s5)           # stall on base rs1, s11 = 0x5a
    sw    s11, 12(tp)          # stall on store rs2
    lw    s11, 12(tp)          # s11 = 0x5a

    # checksum -> buf[0] = 922 (0x39a)
    add   a5, t1, t4
    add   a5, a5, t5
    add   a5, a5, t6
    add   a5, a5, s3
    add   a5, a5, s4
    add   a5, a5, a1
    add   a5, a5, a2
    add   a5, a5, a3
    add   a5, a5, s8
    add   a5, a5, s10
    add   a5, a5, a4
    add   a5, a5, s11
    sw    a5, 0(tp)
    wfi
