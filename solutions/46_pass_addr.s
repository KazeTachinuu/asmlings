# ----------------------------------------------------------------------
# Exercise 46: Passing an Address
# ----------------------------------------------------------------------
#
# A function returns one value in %rax. How can it give you two?
#
# You reserve room in memory, and you give its address.
# The function writes its second result there.
# In C, this is the & in split(200, &left).
#
# leaq and movq work with a place on the stack too:
#
#     leaq -8(%rbp), %rax     the address of the first local
#     movq -8(%rbp), %rax     the value of the first local
#
# You do not need %rbp here. Lower %rsp to reserve 8 bytes:
# their place is then (%rsp). Raise %rsp when you are done.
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
