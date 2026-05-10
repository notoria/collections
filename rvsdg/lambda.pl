% Y = (\\1(\1(20)))(\00)
% fact n = Y f n

/* b
  0:x, 1:y, 2:s
  %3 %4 = load %2 %0
  %5 = add %4 4
  %6 = store %3 %0 %5
  %7 %8 = load %6 %1
  %9 = add %8 5
  %10 = store %7 %y %9
  %10
%*/

/*
(\(store (true 0) %1 (add (false 0) #5)))
    (load ((\(store (true 0) %0 (add (false 0) #4)))(load %2 %0)) %1)
*/

/* c
  0:x
  %1 = map %0
  %2 = gamma %1 %0 {
    0 => 1,
    1 => %0,
    2 => 2,
  }
%*/

/* d
  %0 %1 = theta 1 1 {
    %2 = add %0 1
    %3 = less %2 5
    %4 = mul %0 %1
    %3 %2 %4
  }
%*/
