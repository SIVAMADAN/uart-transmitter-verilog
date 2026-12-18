# UART Transmitter Design using Verilog

A parameterized UART transmitter that converts 8-bit parallel data into an asynchronous serial bit stream.

## Specifications

| Parameter | Value |
|---|---|
| Clock frequency | 50 MHz |
| Clock period | 20 ns |
| Baud rate | 9600 baud (nominal) |
| Clock cycles per bit | 5208 |
| Data format | 8 data bits, no parity, 1 stop bit (8-N-1) |
| Bit order | Least-significant bit first |
| Reset | Active-high, synchronous |

The integer divider uses 5208 clock cycles per bit. This produces approximately 9597.54 baud from a 50 MHz clock (a small divider quantization difference from exactly 9600 baud).

## Project structure

```text
uart-transmitter-verilog/
├── rtl/
│   └── uart_tx.v
├── tb/
│   └── tb_uart_tx.v
├── run_sim.bat
├── run_sim.sh
├── uart_tx.vcd
└── README.md
```

## Interface

- `clk`: 50 MHz input clock.
- `rst`: Active-high synchronous reset.
- `tx_start`: One-cycle request to begin transmission; accepted while idle.
- `tx_data[7:0]`: Parallel byte to transmit.
- `tx`: UART serial output; idle and stop level is high.
- `tx_busy`: High while a frame is being transmitted.
- `tx_done`: One-clock-cycle pulse when the stop-bit interval completes.

## UART frame

Each frame contains one low start bit, eight data bits sent LSB first, and one high stop bit. There is no parity bit.

## Run simulation

### Windows

Install Icarus Verilog and ensure `iverilog` and `vvp` are available in PATH. Run:

```bat
run_sim.bat
```

### MSYS2 UCRT64 / Linux / macOS

```bash
chmod +x run_sim.sh
./run_sim.sh
```

Or compile and run manually:

```bash
iverilog -g2012 -Wall -s tb_uart_tx -o uart_sim rtl/uart_tx.v tb/tb_uart_tx.v
vvp uart_sim
```

## View waveform

The testbench writes `uart_tx.vcd`. Open it with GTKWave:

```bash
gtkwave uart_tx.vcd
```

Useful signals: `clk`, `rst`, `tx_start`, `tx_data`, `tx`, `tx_busy`, and `tx_done`.

## Testbench coverage

The self-checking testbench samples the start bit, all eight data bits, and the stop bit at their expected centers. It transmits three test bytes: `0xA5`, `0x3C`, and `0x00`, and checks that `tx_busy` deasserts after each frame.

## Verification Status

- Successfully compiled using Icarus Verilog.
- All self-checking testbench checks passed.
- Verified transmission of test bytes `0xA5`, `0x3C`, and `0x00`.
- Start bit, all 8 data bits, and stop bit checked.
- `tx_busy` and `tx_done` behavior checked.
- VCD waveform generated successfully.
- Waveform opened and inspected using GTKWave.

**Simulation Result: PASS**
