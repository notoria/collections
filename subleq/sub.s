.global _start

.text

_start:
    sub     $0x7ff000, %rsp
    jmp     begin

begin:
    ;subq    %rdi, %rdi              # we want return code 0
    ;cmpq    $0, %rdi
    ;jle     next

    subq    %rdi, %rdi                # we want return code 0
    subq    (%rsp), %rdi              # we want return code 0
    subq    %rdi, (%rsp)              # we want return code 0
    cmpq    $0, (%rsp)
    jle     next

next:
    subq    $-7, %rdi
    cmpq    $0, %rdi
    jle     exit7

exit1:
    mov     $60, %rax               # system call 60 is exit
    subq    %rdi, %rdi              # we want return code 0
    subq    $-1, %rdi
    syscall                         # invoke operating system to exit

exit7:
    # exit(0)
    mov     $60, %rax               # system call 60 is exit
    syscall                         # invoke operating system to exit
