#!/bin/sh

gcc -no-pie -nostdlib hello.s -o hello

gcc -no-pie -nostdlib sub.s -o sub

nasm -felf64 add.s -o add.o
ld add.o -o add
rm add.o
