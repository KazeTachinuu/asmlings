#!/bin/bash
# List exercises in order (the shell sorts them)
shopt -s nullglob
printf '%s\n' exercises/*.s
