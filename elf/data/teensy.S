;   objdump -M intel -m i386:x86-64 -b binary --start-address=0x78 -D teensy
;   nasm -f bin -o teensy teensy.S && chmod +x teensy

BITS 64

    ;org 0x2abf00000000
    ;org 0x08048000
    ;org 0x400000 ; traditional
    org 0x010000
ehdr:                   ; Elf64_Ehdr
    db 0x7F, "ELF"      ;   e_ident
    db 2                    ;   ei_class
    db 1                    ;   ei_data
    db 1                    ;   ei_version
    db 0                    ;   ei_osabi
    db 0                    ;   ei_abiversion
    times 7 db 0            ;   ei_pad
    dw 2                ;   e_type
    dw 62               ;   e_machine
    dd 1                ;   e_version
    dq _start           ;   e_entry
    dq phdr - $$        ;   e_phoff
    dq 0                ;   e_shoff
    dd 0                ;   e_flags
    dw ehdrsz           ;   e_ehsize
    dw phdrsz           ;   e_phentsize
    dw 1                ;   e_phnum
    dw 0                ;   e_shentsize
    dw 0                ;   e_shnum
    dw 0                ;   e_shstrndx

ehdrsz equ $ - ehdr

phdr:                   ; Elf64_Phdr
    dd 1                ;   p_type
    dd 5                ;   p_flags
    dq 0                ;   p_offset
    dq $$               ;   p_vaddr
    dq $$               ;   p_paddr
    dq filesz           ;   p_filesz
    dq filesz           ;   p_memsz
    dq 0x1000           ;   p_align

phdrsz equ $ - phdr

_start:
    mov rdi, 0x2a
    mov rax, 0x3c
    syscall

filesz equ $ - $$
