% Source/Inspiration: https://github.com/RalfJung/minirust/blob/master/lang/syntax.md


% _ = function(Locals, Args, Ret, BBs, StartBB).

% _ = [bb(Id, [Statement|Statements], Terminator)|BBs].

% Statements = [Place=Value].

% Places = [local(Id), *(V0)].

% Values = [V0+V1, V0-V1, V0*V1, V0/V1, &(Mode, Place), constant(V0)].
% Alternatives: `constant(V0)`=`#(V0)`.

% Modes = [shared, unique]

% Terminators = [goto(BbId), if(Condition, ThenBB, ElseBB), unreachable, call(Name, Args, Ret, NextBB), abort, resume, return].
