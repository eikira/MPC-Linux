#!/usr/bin/env bash
# Prints the program version (single source of truth: APP_VERSION in src/mpc_linux.py)
cd "$(dirname "$0")/.." && grep -oP 'APP_VERSION = "\K[^"]+' src/mpc_linux.py
