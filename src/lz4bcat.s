    .attribute arch, "rv32ic"
    .p2align 1
.decompress_asm:
    # Returns decompressed size. No checks on invalid input. Undefined behavior if output buffer overflows.
    # a0: compressed
    # a1: compressed_len
    # a2: output
    # a3: output_len (ignored)
    add a6, a0, a1  # compressed_end
    mv a7, a2
.loop:
    lbu a5, 0(a0)  # token
    srl a4, a5, 4  # literal_len
    and a5, a5, 0xf  # match_len
    addi a0, a0, 1
    beqz a4, .check_end
.read_literal_len:
    addi a1, a4, -15
    bnez a1, .copy_literal
.read_literal_len_loop:
    lbu a1, 0(a0)
    addi a0, a0, 1
    add a4, a4, a1
    xori a1, a1, 0xff
    beqz a1, .read_literal_len_loop
.copy_literal:
    add a4, a4, a0  # literal_end
.copy_literal_loop:
    lbu a1, 0(a0)
    addi a0, a0, 1
    sb a1, 0(a2)
    addi a2, a2, 1
    blt a0, a4, .copy_literal_loop
.check_end:
    bge a0, a6, .loop_end
.read_offset:
    lhu a4, 0(a0)  # offset
    addi a0, a0, 2
    sub a4, a2, a4  # match_pos
.read_match_len:
    xori a1, a5, 0xf
    addi a5, a5, 4
    bnez a1, .copy_match
.read_match_len_loop:
    lbu a1, 0(a0)
    addi a0, a0, 1
    add a5, a5, a1
    xori a1, a1, 0xff
    beqz a1, .read_match_len_loop
.copy_match:
    add a5, a5, a4  # match_end
.copy_match_loop:
    lbu a1, 0(a4)
    addi a4, a4, 1
    sb a1, 0(a2)
    addi a2, a2, 1
    blt a4, a5, .copy_match_loop
    j .loop
.loop_end:
    sub a0, a2, a7  # decompressed_len
    ret

