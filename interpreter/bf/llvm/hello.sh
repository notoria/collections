#!/bin/sh

opt -S -o optimized.ll hello.ll \
    -passes='mem2reg,instcombine<no-verify-fixpoint>'
llc -o hello.s optimized.ll
as -o hello.o hello.s
ld.lld -o hello hello.o \
    /usr/lib/musl/lib/crt1.o \
    /usr/lib/musl/lib/crti.o \
    /usr/lib/musl/lib/crtn.o \
    /usr/lib/musl/lib/libc.a
