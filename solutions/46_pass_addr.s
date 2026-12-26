# ----------------------------------------------------------------------
# Exercise 46: Passing an Address
# ----------------------------------------------------------------------
#
# A function returns one value in %rax. For a second one,
# you give it an address, and it writes there.
# In C, this is the & in split(200, &left).
#
#     leaq -8(%rbp), %rax     the address of a local
#     movq -8(%rbp), %rax     its value
#
# You do not need %rbp here. Lower %rsp to reserve 8 bytes:
# their place is (%rsp). Raise %rsp when you are done.
#
# TASK
#
# Call split(minutes, address) for 200 minutes.
# It returns the hours, and writes the minutes left at the address.
# Exit with hours + minutes left: 3 + 20 is 23.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    subq $8, %rsp               # room for the minutes left
    movq $200, %rdi
    leaq (%rsp), %rsi           # the address of that room
    call split

    movq (%rsp), %rdi           # the minutes left
    addq %rax, %rdi             # plus the hours
    addq $8, %rsp               # give the room back

    movq $SYS_exit, %rax        # exit reads its code from %rdi
    syscall

# Returns the hours, writes the minutes left at the address in %rsi
split:
    movq %rdi, %rax
    movq $0, %rdx
    movq $60, %rcx
    divq %rcx                   # quotient in %rax, remainder in %rdx
    movq %rdx, (%rsi)
    ret
