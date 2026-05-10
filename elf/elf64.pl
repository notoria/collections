:- library("dcg").
:- library("list").
:- library("pio").
:- library("reif").
:- flag(occurs_check, false).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Tools
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

identity(E) --> [E].

foldl(_G__3, [], S, S) --> [].
foldl(G__3, [E|Es], S0, S) --> call(G__3, E, S0, S1), foldl(G__3, Es, S1, S).

map(_G__1, []) --> [].
map(G__1, [E|Es]) --> call(G__1, E), map(G__1, Es).

map(_G__2, [], []) --> [].
map(G__2, [E0|Es0], [E|Es]) --> call(G__2, E0, E), map(G__2, Es0, Es).

split(C, Cs0, [C1|Cs1], Cs) :-
    '@split'(C, Cs0, [C1|Cs1], Cs).

'@split'(_, [], [], []).
'@split'(C, Cs0, [C1|Cs1], Cs) :-
    if_(C=C1,
        '@split_then'(C, Cs0, [C1|Cs1], Cs),
        '@split_else'(C, Cs0, [C1|Cs1], Cs)
    ).

'@split_then'(C, [], [C|Cs], Cs).

'@split_else'(C, [C0|Cs0], [C0|Cs1], Cs) :-
    '@split'(C, Cs0, Cs1, Cs).

'@p256'(E, S0, S) :-
    '$integer_and'(0xff, S0, E),
    '$integer_shr'(8, S0, S).

'@g256'(E, S0, S) :-
    '$integer_shl'(8, S0, S1),
    '$integer_ior'(E, S1, S).

put(Bn, N) -->
    { list_length(Bs, Bn), list_foldl('@p256', Bs, N, 0) },
    map(identity, Bs).

get(Bn, N) -->
    { list_length(Bs0, Bn) },
    map(identity, Bs0),
    { list_reversed(Bs0, Bs), list_foldl('@g256', Bs, 0, N) }.


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    ELF Header
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

e_ident(Class, Data, Version, OSABI, ABIVersion) -->
    [0x7f,0'E,0'L,0'F,Class,Data,Version,OSABI,ABIVersion],
    put(7, 0).

e_type(T) -->
    { variable(T) }, !,
    get(2, T).
e_type(T) -->
    put(2, T).

e_machine(M) -->
    { variable(M) }, !,
    get(2, M).
e_machine(M) -->
    put(2, M).

e_version(V) -->
    { variable(V) }, !,
    get(4, V).
e_version(V) -->
    put(4, V).

e_entry(E) -->
    { variable(E) }, !,
    get(8, E).
e_entry(E) -->
    put(8, E).

e_phoff(O) -->
    { variable(O) }, !,
    get(8, O).
e_phoff(O) -->
    put(8, O).

e_shoff(O) -->
    { variable(O) }, !,
    get(8, O).
e_shoff(O) -->
    put(8, O).

e_flags(Flags) -->
    { variable(Flags) }, !,
    get(4, Flags).
e_flags(Flags) -->
    put(4, Flags).

e_ehsize(S) -->
    { variable(S) }, !,
    get(2, S).
e_ehsize(S) -->
    put(2, S).

e_phentsize(S) -->
    { variable(S) }, !,
    get(2, S).
e_phentsize(S) -->
    put(2, S).

e_phnum(N) -->
    { variable(N) }, !,
    get(2, N).
e_phnum(N) -->
    put(2, N).

e_shentsize(S) -->
    { variable(S) }, !,
    get(2, S).
e_shentsize(S) -->
    put(2, S).

e_shnum(N) -->
    { variable(N) }, !,
    get(2, N).
e_shnum(N) -->
    put(2, N).

e_shstrndx(D) -->
    { variable(D) }, !,
    get(2, D).
e_shstrndx(D) -->
    put(2, D).

ehdr(
    eh(
        ident(EI_C,EI_D,EI_V,EI_OSABI,EI_ABIV),
        type(Type),
        machine(Machine),
        version(Version),
        entry(Entry),
        phoff(PhOff),
        shoff(ShOff),
        flags(Flags),
        ehsize(EhSize),
        phentsize(PhEntSize),
        phnum(PhNum),
        shentsize(ShEntSize),
        shnum(ShNum),
        shstrndx(ShStrNdx)
    )
) -->
    e_ident(EI_C, EI_D, EI_V, EI_OSABI, EI_ABIV),
    e_type(Type),
    e_machine(Machine),
    e_version(Version),
    e_entry(Entry),
    e_phoff(PhOff),
    e_shoff(ShOff),
    e_flags(Flags),
    e_ehsize(EhSize),
    e_phentsize(PhEntSize),
    e_phnum(PhNum),
    e_shentsize(ShEntSize),
    e_shnum(ShNum),
    e_shstrndx(ShStrNdx).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Program Header
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

p_type(T) -->
    { variable(T) }, !,
    get(4, T).
p_type(T) -->
    put(4, T).

p_flags(F) -->
    { variable(F) }, !,
    get(4, F).
p_flags(F) -->
    put(4, F).

p_offset(O) -->
    { variable(O) }, !,
    get(8, O).
p_offset(O) -->
    put(8, O).

p_vaddr(A) -->
    { variable(A) }, !,
    get(8, A).
p_vaddr(A) -->
    put(8, A).

p_paddr(A) -->
    { variable(A) }, !,
    get(8, A).
p_paddr(A) -->
    put(8, A).

p_filesz(S) -->
    { variable(S) }, !,
    get(8, S).
p_filesz(S) -->
    put(8, S).

p_memsz(S) -->
    { variable(S) }, !,
    get(8, S).
p_memsz(S) -->
    put(8, S).

p_align(A) -->
    { variable(A) }, !,
    get(8, A).
p_align(A) -->
    put(8, A).

phdr(
    ph(
        type(T),
        flags(F),
        offset(O),
        vaddr(VA),
        paddr(PA),
        filesz(FSize),
        memsz(MSize),
        align(Align)
    )
) -->
    p_type(T),
    p_flags(F),
    p_offset(O),
    p_vaddr(VA),
    p_paddr(PA),
    p_filesz(FSize),
    p_memsz(MSize),
    p_align(Align).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Section Header
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

sh_name(O) -->
    { variable(O) }, !,
    get(4, O).
sh_name(O) -->
    put(4, O).

sh_type(T) -->
    { variable(T) }, !,
    get(4, T).
sh_type(T) -->
    put(4, T).

sh_flags(F) -->
    { variable(F) }, !,
    get(8, F).
sh_flags(F) -->
    put(8, F).

sh_addr(A) -->
    { variable(A) }, !,
    get(8, A).
sh_addr(A) -->
    put(8, A).

sh_offset(O) -->
    { variable(O) }, !,
    get(8, O).
sh_offset(O) -->
    put(8, O).

sh_size(S) -->
    { variable(S) }, !,
    get(8, S).
sh_size(S) -->
    put(8, S).

sh_link(I) -->
    { variable(I) }, !,
    get(4, I).
sh_link(I) -->
    put(4, I).

sh_info(I) -->
    { variable(I) }, !,
    get(4, I).
sh_info(I) -->
    put(4, I).

sh_addralign(A) -->
    { variable(A) }, !,
    get(8, A).
sh_addralign(A) -->
    put(8, A).

sh_entsize(S) -->
    { variable(S) }, !,
    get(8, S).
sh_entsize(S) -->
    put(8, S).

shdr(
    sh(
        sh_name(Name),
        sh_type(Type),
        sh_flags(Flags),
        sh_addr(Addr),
        sh_offset(Offset),
        sh_size(Size),
        sh_link(Link),
        sh_info(Info),
        sh_addralign(AddrAlign),
        sh_entsize(EntSize)
    )
) -->
    sh_name(Name),
    sh_type(Type),
    sh_flags(Flags),
    sh_addr(Addr),
    sh_offset(Offset),
    sh_size(Size),
    sh_link(Link),
    sh_info(Info),
    sh_addralign(AddrAlign),
    sh_entsize(EntSize).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    ELF64
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

% elf64(Bs,Eh,Phs,Shs)
elf64_from_bytes(Bs, [Eh,Phs,Shs]) :-
    phrase(ehdr(Eh), Bs, _),
    % program header
    term_arg0(0x5, Eh, phoff(PhOff)),
    term_arg0(0xa, Eh, phnum(PhNum)),
    list_length(Phs, PhNum),
    list_skip(PhOff, Bs, Bs0),
    phrase(map(phdr, Phs), Bs0, _),
    % section header
    term_arg0(0x6, Eh, shoff(ShOff)),
    term_arg0(0xc, Eh, shnum(ShNum)),
    list_length(Shs, ShNum),
    list_skip(ShOff, Bs, Bs1),
    phrase(map(shdr, Shs), Bs1, _).
    %% section names
    %if_(Shs = [],
    %    Names = [],
    %    (   term_arg0(0xd, Eh, shstrndx(ShStrNdx)),
    %        list_skip(ShStrNdx, Shs, [Sh|_]),
    %        term_arg0(0x4, Sh, sh_offset(Offset)),
    %        term_arg0(0x5, Sh, sh_size(Size)),
    %        list_length(Names0, Size),
    %        list_skip(Offset, Bs, Bs2),
    %        phrase(map(identity, Names0), Bs2, _),
    %        list_equisized(Names0, Names1),
    %        list_map(char_code, Names1, Names0),
    %        once(phrase(map(split('\0\'), Names), Names1))
    %    )
    %).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Test
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

:- library("format").
:- op(950, fx, *). *(_). goal_expansion(*_, true).

size :-
    Eh = eh(
        ident(0,0,0,0,0),
        type(0),
        machine(0),
        version(0),
        entry(0),
        phoff(0),
        shoff(0),
        flags(0),
        ehsize(0),
        phentsize(0),
        phnum(0),
        shentsize(0),
        shnum(0),
        shstrndx(0)
    ),
    phrase(ehdr(Eh), Bs0),
    list_length(Bs0, 0x40),
    Ph = ph(
        type(0),
        flags(0),
        offset(0),
        vaddr(0),
        paddr(0),
        filesz(0),
        memsz(0),
        align(0)
    ),
    phrase(phdr(Ph), Bs1),
    list_length(Bs1, 0x38),
    Sh = sh(
        sh_name(0),
        sh_type(0),
        sh_flags(0),
        sh_addr(0),
        sh_offset(0),
        sh_size(0),
        sh_link(0),
        sh_info(0),
        sh_addralign(0),
        sh_entsize(0)
    ),
    phrase(shdr(Sh), Bs2),
    list_length(Bs2, 0x40),
    portray_clause(user_output, ok),
    false.

tiny :-
    list_foldl('$integer_add', [0x40,0x38,0x400000], 0, Entry),
    Eh = eh(
        ident(2,1,1,0,0),
        type(2),
        machine(62),
        version(1),
        entry(Entry),
        phoff(64),
        shoff(0),
        flags(0),
        ehsize(64),
        phentsize(56),
        phnum(1),
        shentsize(0),
        shnum(0),
        shstrndx(0)
    ),
    VA = 0x400000,
    PA = 0x400000,
    Ph = ph(
        type(1),
        flags(5),
        offset(0),
        vaddr(VA),
        paddr(PA),
        filesz(SZ),
        memsz(SZ),
        align(4096)
    ),
    Is = [
        0xbf,0x2a,0x00,0x00,0x00,   % mov edi, 0x2a
        0xb8,0x3c,0x00,0x00,0x00,   % mov eax, 0x3c
        0x0f,0x05                   % syscall
    ],
    list_length(Is, In),
    list_foldl('$integer_add', [0x40,0x38,In], 0, SZ),
    phrase((ehdr(Eh), phdr(Ph), map(identity, Is)), Bs),
    once(phrase_to_file(map(identity, Bs), [type(binary)], "data/teensy64")),
    false.
% objdump -M intel -m i386:x86-64 -b binary --start-address=0x78 -D teensy64

loop :-
    list_foldl('$integer_add', [0x40,0x38,0x400000], 0, Entry),
    Eh = eh(
        ident(2,1,1,0,0),
        type(2),
        machine(62),
        version(1),
        entry(Entry),
        phoff(64),
        shoff(0),
        flags(0),
        ehsize(64),
        phentsize(56),
        phnum(1),
        shentsize(0),
        shnum(0),
        shstrndx(0)
    ),
    VA = 0x400000,
    PA = 0x400000,
    Ph = ph(
        type(1),
        flags(5),
        offset(0),
        vaddr(VA),
        paddr(PA),
        filesz(SZ),
        memsz(SZ),
        align(4096)
    ),
    Is = [0xeb,0xfe], % jmp -1
    list_length(Is, In),
    list_foldl('$integer_add', [0x40,0x38,In], 0, SZ),
    phrase((ehdr(Eh), phdr(Ph), map(identity, Is)), Bs),
    once(phrase_to_file(map(identity, Bs), [type(binary)], "data/loop")),
    false.
% objdump -M intel -m i386:x86-64 -b binary --start-address=0x78 -D loop

elf64 :-
    list_foldl('$integer_add', [0x40,0x38,0x400000], 0, Entry),
    Eh = eh(
        ident(2,1,1,0,0),
        type(2),
        machine(62),
        version(1),
        entry(Entry),
        phoff(64),
        shoff(0),
        flags(0),
        ehsize(64),
        phentsize(56),
        phnum(1),
        shentsize(0),
        shnum(0),
        shstrndx(0)
    ),
    VA = 0x400000,
    PA = 0x400000,
    Ph = ph(
        type(1),    % PT_LOAD
        flags(5),   % PF_R | PF_X
        offset(0),
        vaddr(VA),
        paddr(PA),
        filesz(SZ),
        memsz(SZ),
        align(4096)
    ),
    Sh0 = sh(
        sh_name(0),     % SHT_NULL
        sh_type(0),
        sh_flags(0),
        sh_addr(0),
        sh_offset(0),
        sh_size(0),
        sh_link(0),
        sh_info(0),
        sh_addralign(0),
        sh_entsize(0)
    ),
    Sh1 = sh(
        sh_name(1),
        sh_type(1),     % SHT_PROGBITS
        sh_flags(6),    % SHF_ALLOC | SHF_EXECINSTR
        sh_addr(Entry),
        sh_offset(_),
        sh_size(_),
        sh_link(0),
        sh_info(0),
        sh_addralign(0x10),
        sh_entsize(0)
    ),
    % [mov(@edi,#0x2a),mov(@eax,#0x3c),syscall]
    Is = [
        0xbf,0x2a,0x00,0x00,0x00,   % mov edi, 0x2a
        0xb8,0x3c,0x00,0x00,0x00,   % mov eax, 0x3c
        0x0f,0x05                   % syscall
    ],
    list_length(Is, In),
    list_foldl('$integer_add', [0x40,0x38,In], 0, SZ),
    phrase((ehdr(Eh), phdr(Ph), map(identity, Is)), Bs),
    once(phrase_to_file(map(identity, Bs), [type(binary)], "data/example")),
    false.

test :-
    false,
    once(phrase_from_file(map(identity, Bs), [type(binary)], "data/tiny64")),
    elf64_from_bytes(Bs, [Eh,Phs,Shs|_]),
    portray_clause(user_error, Eh),
    portray_clause(user_error, Phs),
    portray_clause(user_error, Shs),
    % portray_clause(user_error, Bs0),
    false.
test :-
    *false,
    once(phrase_from_file(map(identity, Bs), [type(binary)], "data/exit0")),
    elf64_from_bytes(Bs, [Eh,Phs,Shs|_]),
    portray_clause(user_error, Eh),
    portray_clause(user_error, Phs),
    portray_clause(user_error, Shs),
    % portray_clause(user_error, Names),
    false.
test :-
    false,
    once(phrase_from_file(map(identity, Bs), [type(binary)], "data/a.out")),
    elf64_from_bytes(Bs, [Eh,Phs,Shs|_]),
    phrase(
        (   ehdr(Eh),
            {   term_arg0(10, Eh, phnum(PhNum)),
                list_length(Phs, PhNum)
            },
            map(phdr, Phs)
        ),
        Bs,
        Bs0
    ),
    portray_clause(user_error, Eh),
    portray_clause(user_error, Phs),
    portray_clause(user_error, Shs),
    % portray_clause(user_error, Names),
    list_length(Bs1, 8),
    list_append(Bs1, _, Bs0),
    portray_clause(user_error, Bs1),
    false.
