#!/bin/bash

RED="\x1b[31m"
RESET="\x1b[0m"

if [[ $@ == "" ]]; then
  printf "${RED}c::error:${RESET} no input files provided\n"
else
  for file in $@; do
    gcc -o /tmp/E-out "$file" -lm
    /tmp/E-out
    rm /tmp/E-out
  done
fi
