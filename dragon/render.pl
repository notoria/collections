:- use_module(library(dcgs)).

size(3).

header -->
    "gsave\n",
    "newpath\n",
    "350 200 moveto\n".

render(Ds) -->
    header,
    ds(Ds),
    "stroke\n",
    "grestore\n".

ds([]) --> [].
ds([D|Ds]) --> d(D), ds(Ds).

d(r) -->
    "-90 rotate\n",
    { size(N), number_chars(N, Cs) },
    seq(Cs), " 0 rlineto\n".
d(l) -->
    "90 rotate\n",
    { size(N), number_chars(N, Cs) },
    seq(Cs), " 0 rlineto\n".
