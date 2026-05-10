#!/bin/sh

pacman -Qqn | xargs -I{} pactree -a {} | grep -E ' provide' | grep -E -o -e '-.*' | sed 's/^-//g'

# pacman -Qqn | xargs -I{} expac -Q '%N' {}
