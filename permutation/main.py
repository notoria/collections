#!/usr/bin/env python

import math


def unrank(n, sequence0):
    sequence = list()
    size0 = len(sequence0)
    while size0 > 0:
        size = math.factorial(size0 - 1)
        index = n // size
        # print('size0:', size0, 'n:', n, 'index:', index, 'size:', size)
        sequence.append(sequence0.pop(index))
        n %= size
        size0 = len(sequence0)
    return sequence


if __name__ == '__main__':
    sequence = list('abc')
    for i in range(math.factorial(len(sequence))):
        print(i, unrank(i, list(sequence)))
