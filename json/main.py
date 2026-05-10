# -*- coding: utf-8 -*-

import json
import time

if __name__ == '__main__':
    for i in range(1, 16):
        file_name = '../challenge-roadef-2020/A_set/A_set/A_{:02}.json'\
            .format(i)
        s = time.time()
        j = json.loads(open(file_name, 'r').read())
        e = time.time()
        print("{:02}: {}".format(i, e - s))
        f = open('test_{:02}.json'.format(i), 'w')
        f.write(json.dumps(j, separators=(',', ':')))
        f.close()
