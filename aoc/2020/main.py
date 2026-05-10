#!/usr/bin/python

def game(nth, nums):
    m = dict()
    for i, n in enumerate(nums[:-1]):
        m[n] = i + 1
    i = len(nums)
    current = nums[-1]
    # print('nth:', nth)
    while i < nth:
        # print(m)
        pos = m.get(current)
        m[current] = i
        if pos is None:
            current = 0
        else:
            current = i - pos
        i += 1
    # print(m)
    return current

if __name__ == '__main__':
    # for i in range(4, 11):
    #     print(game(i, [0, 3, 6]))
    # print(game(2020, [0, 3, 6]))
    # print(game(2020, [1, 3, 2]))
    # print(game(2020, [2, 1, 3]))
    print(game(2020, [9, 19, 1, 6, 0, 5, 4]))
    print(game(30000000, [9, 19, 1, 6, 0, 5, 4]))
