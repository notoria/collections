#!/usr/bin/env python

class Rotor:
    def __init__(self, alphabet, ring_setting, notches, position):
        self.alphabet = [c for c in alphabet]
        self.r = ring_setting
        self.n = notches
        self.p = position

    def forward(self, c):
        k = ord(c) - ord('A')
        shift = self.p - self.r
        p = (k + shift + 26) % 26
        l = ord(self.alphabet[p]) - ord('A')
        l = (l - shift + 26) % 26
        return chr(l + ord('A'))

    def backward(self, c):
        k = ord(c) - ord('A')
        shift = self.p - self.r
        p = (k - shift + 26) % 26
        # l = ord(self.alphabet[p]) - ord('A')
        l = self.alphabet.index(chr(p + ord('A')))
        l = (l + shift + 26) % 26
        return chr(l + ord('A'))


if __name__ == '__main__':
    rotor = Rotor('EKMFLGDQVZNTOWYHXUSPAIBRCJ', 1, [16], 0)
    i = 'A'
    j = rotor.forward(i)
    print(i, j)
    k = rotor.backward(j)
    print(j, k)
