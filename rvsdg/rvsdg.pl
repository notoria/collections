% (Arguments, Nodes, Edges, Results)

% *x = 4;
rvsdg(
    [a(0,x),a(1,s)],
    [n(store),n(const(4))],
    [e(const(4),[],[2]),e(store,[0,1,2],[3]],
    [r(3)]
).

% *x += 4; *y += 5;
rvsdg(
    % name("f"), % Name
    [a(0,y),a(1,x),a(2,s)], % Arguments
    [n(load),n(store),n(const(4)),n(const(5)),n(+)], % Nodes
    [
        e(load,[1,2],[3,4]),e(const(4),[],[5]), %
        e(+,[3,5],[6]),e(store,[1,6,4],[7]), % x
        e(load,[0,7],[8,9]),e(const(5),[],[10]), %
        e(+,[8,10],[11]),e(store([0,11,9],[12]) % y
    ], % Edges
    [r(12)] % Results
).

% if `+` wasn't a primitive.
% rvsdg(
%     +,
%     [a(0),a(1)],
%     [etc,...],
%     [etc,...],
%     [r(2)]
% ).

rvsdg([a(0)],[n(const(1))],[e(const(1),[],[1])],[r(1)]). % 0
rvsdg([a(0)],[n(id)],[e(id,[0],[1])],[r(1)]). % 1
rvsdg([a(0)],[n(const(1))],[e(const(1),[],[1])],[r(1)]). % 2
rvsdg(
    [a(0,x)],
    [n(map),n(gamma([0-0,1-1,2-2])),n(const(1),n(const(2))],
    [e(map,[0],[1]),e(gamma([0-0,1-1,2-2]),[0,1],[2])],
    [r(2)]
).

rvsdg(
    [a(0),a(1)],
    [n(const(1)),n(const(5)),n(+),n(<),n(*)],
    [
        e(const(1),[],[2]),e(+,[0,2],[3]),
        e(const(5),[],[4]),e(<,[3,4],[5]),
        e(*,[0,1],[6])
    ],
    [a(5),a(3),a(6)]
). % 3
rvsdg(
    [],
    [n(const(1)),n(theta(3))],
    [e(const(1),[],[0]),e(theta(3),[0,0],[1,2])],
    [r(1),r(2)]
).
