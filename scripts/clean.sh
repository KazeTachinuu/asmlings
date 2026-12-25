#!/bin/bash
# Usage: clean.sh <folder>
# Delete the folder where an exercise wrote its files, whatever their names
[[ $1 == ./.asmlings_tmp_*.d ]] && rm -rf -- "$1"
