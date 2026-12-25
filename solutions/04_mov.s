# ----------------------------------------------------------------------
# Exercise 04: Moving Data
# ----------------------------------------------------------------------
#
# movq copies a value. The source comes first, then the destination:
#
#     movq SOURCE, DESTINATION
#
# The source can be a number or a register:
#
#     movq $5, %rbx      %rbx becomes 5
#     movq %rbx, %rcx    %rcx becomes 5 too, and %rbx keeps its value
#
# The old value of the destination is erased.
#
# TASK
#
# The value 25 is in %rax, but exit reads its code from %rdi.
# Add one line that copies %rax to the right register.
# The other lines stay as they are. The exit code must be 25.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    movq $25, %rax              # keep this line

    movq %rax, %rdi             # the source first, then the destination

    movq $SYS_exit, %rax        # this erases the 25 in %rax
    syscall
