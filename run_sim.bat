@echo off
iverilog -g2012 -Wall -s tb_uart_tx -o uart_sim rtl/uart_tx.v tb/tb_uart_tx.v
if errorlevel 1 exit /b 1
vvp uart_sim
