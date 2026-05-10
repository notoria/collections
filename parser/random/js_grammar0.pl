start --> value, $ .

% Json array and number.
value --> t(number).
value --> array.
array --> t(open), t(close).
array --> t(open), elements, t(close).
elements --> value.
elements --> elements, t(comma), value.
