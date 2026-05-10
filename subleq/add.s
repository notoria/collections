global _start
section .text

_start:
    sub     rsp, 0x20
    jmp     begin

begin:
    sub     rdi, rdi
    sub     rdi, [rsp]
    sub     [rsp], rdi
    sub     rdi, rdi
    sub     rdi, -1
    cmp     qword [rsp], 0
    jle     next
    jmp     exit7

next:
    sub     rdi, rdi
    sub     rdi, 7
    cmp     rdi, 0
    jle     exit7

exit7:
    mov     rax, 60
    sub     rdi, rdi
    sub     rdi, -7
    syscall
