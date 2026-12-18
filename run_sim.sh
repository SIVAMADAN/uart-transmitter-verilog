#!/usr/bin/env bash
set -e
iverilog -g2012 -Wall -s tb_uart_tx -o uart_sim rtl/uart_tx.v tb/tb_uart_tx.v
vvp uart_sim
