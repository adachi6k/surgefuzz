#!/bin/sh
set -eu

pass_dir=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cd "$work"

if ! yosys -Q -T -m "$pass_dir/annotation.so" -m "$pass_dir/surgefuzz.so" -p "
    read_verilog -sv \"$pass_dir/tests/sshr.sv\"
    hierarchy -top sshr
    proc
    select sshr
    select -assert-count 1 t:\$sshr
    setattr -set SURGE_FREQ 1 w:observed
    parse_annotation --output_annotation_type_filepath annotation.env
    surgefuzz_cov_inst -max_bit 32 -w instrument.csv -node_csv nodes.csv -edge_csv edges.csv
" > yosys.log 2>&1; then
    cat yosys.log >&2
    exit 1
fi

# A one-bit output can depend on any data bit and any shift-amount bit.
grep -Eq '^dependent_[0-9]+,8,\\data_q,' instrument.csv
grep -Eq '^dependent_[0-9]+,3,\\amount_q,' instrument.csv
