.section .text.init
.globl _start

_start:
    # 1. Initialize Stack Pointer (sp / x2) to top of 16KB memory
    li sp, 0x00003ffc

    # 2. Call C main function
    call main

    # 3. Store return value (a0 / x10) to x15 for easy viewing
    mv x15, a0

hang:
    j hang
