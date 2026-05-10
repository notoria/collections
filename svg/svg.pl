:- use_module(library(dcgs)).
:- use_module(xml).

xml --> "<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"no\"?>".

doctype -->
    "<!DOCTYPE svg PUBLIC \"-//W3C//DTD SVG 1.1//EN\" \"http://www.w3.org/Graphics/SVG/1.1/DTD/svg11.dtd\">".

header --> xml, "\n", doctype, "\n".

svg(W, H, Es) -->
    header,
    node(
        "svg",
        ["version"="1.1", "xmlns"-"http://www.w3.org/2000/svg", "width"-W,
        "height"-H],
        Es
    ).

circle(X, Y, R, S) -->
    tag("circle", ["cx"-X, "cy"-Y, "r"-R, "style"-S]).

rect(X, Y, W, H, S) -->
    tag("rect", ["x"-X, "y"-Y, "width"-W, "height"-H, "style"-S]).

text(X, Y, Size, S, As, Cs) -->
    node("text", ["x"-X, "y"-Y, "font-size"-Size, "style"-S|As], [text(Cs)]).

transform(Id, Transform, Es) -->
    node("g", ["id"-Id, "transform"-Transform], Es).

translate(X, Y, Es) -->
    node("g", ["transform"-T], Es).
