struct(pub,"Data",[T],[field(pub,"data",T)]).
enum(pub,"Data",[T],[variant(pub,"data",T),variant(crate,"vec",'Vec'(T))]).
struct("S",[T],[field(pub,T)]).

fn(pub,"main",[],[
    let(@(val,cst,"a")),
    call_macro(["println"],["hello world!"])
]).
