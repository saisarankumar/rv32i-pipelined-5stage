.global _start
.text

_start:
    # 1. Base MMIO addresses
    li  s0, 0x80000000        # s0 = LEDs address
    li  s1, 0x80000020        # s1 = UART address

    # 2. Light up LEDs with 0x55AA (Checkerboard pattern)
    li  t0, 0x000055AA
    sw  t0, 0(s0)

    # 3. Transmit "RV32I OK!\r\n" via packed immediate words
    li   s2, 0x32335652       # "RV32"
    jal  ra, send_word
    li   s2, 0x4B4F2049       # "I OK"
    jal  ra, send_word
    li   s2, 0x000A0D21       # "!\r\n"
    jal  ra, send_word

    # 4. Compute Fibonacci(7) = 13
    li  a0, 7
    jal ra, fib

    # 5. Write Fibonacci result (13 = 0x000D) to LEDs
    sw  a0, 0(s0)

halt:
    j   halt                  # Halt execution

# -------------------------------------------------------------
# UART Word Transmitter: Unpacks 4 bytes from s2 using srli
# -------------------------------------------------------------
send_word:
    li   t5, 4                # Loop counter: 4 bytes per word
send_byte_loop:
    andi a1, s2, 0xFF         # Extract lowest byte
    beqz a1, send_word_done   # If null byte, stop early

wait_tx:
    lw   t1, 0(s1)            # Read UART status
    andi t1, t1, 1            # Check tx_busy bit
    bnez t1, wait_tx
    sw   a1, 0(s1)            # Transmit character!

    srli s2, s2, 8            # Shift next byte into lower 8 bits
    addi t5, t5, -1           # Decrement byte counter
    bnez t5, send_byte_loop
send_word_done:
    ret

# -------------------------------------------------------------
# Fibonacci Function: fib(n) in a0, returns result in a0
# -------------------------------------------------------------
fib:
    li   t2, 0                # a = 0
    li   t3, 1                # b = 1
fib_loop:
    beqz a0, fib_done
    add  t4, t2, t3           # temp = a + b
    mv   t2, t3               # a = b
    mv   t3, t4               # b = temp
    addi a0, a0, -1
    j    fib_loop
fib_done:
    mv   a0, t2
    ret