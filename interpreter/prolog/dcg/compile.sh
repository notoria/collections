#!/bin/sh

RUST_LOG=warn ordines -t halt -l compile.pl -g compiler > code2.pl < clpz/clpz.pl
# RUST_LOG=warn ordines -t halt -l compile.pl -g compiler > code2.pl < /tmp/clpz.pl
RUST_LOG=warn ordines -t halt -l compile.pl -g compiler > code3.pl < clpz/generated_clauses.pl
# RUST_LOG=warn ordines -t halt -l compile.pl -g compiler > code3.pl < /tmp/generated_clauses.pl
RUST_LOG=warn ordines -t halt -l compile.pl -g iso > code0.pl < clpz/iso0.pl
RUST_LOG=warn ordines -t halt -l compile.pl -g compiler > code1.pl < clpz/iso1.pl
cat code0.pl code1.pl code2.pl code3.pl > code.pl
RUST_LOG=warn ordines -t halt -l compile.pl -g pi > pi.pl < code.pl
