# UART Transmitter in Verilog

A student project that sends one byte over a single wire.

## Frame
    idle(1) | start(0) | d0 d1 d2 d3 d4 d5 d6 d7 | stop(1)

## Design
- State machine: IDLE -> START -> DATA -> STOP
- `CLKS_PER_BIT` sets the baud rate (clock frequency / baud rate)
- The byte is saved at the start, and `start` is ignored while busy

## Testbench
Sends all 256 byte values and samples the middle of each bit. It also
changes `data` and pulses `start` during a transfer.

## How to run (Icarus Verilog)
    iverilog -o sim uart_tx.v uart_tx_tb.v
    vvp sim

## Bug-catching demo (planted bug)
`-DBUG` makes the design send 7 data bits instead of 8.

    iverilog -DBUG -o sim_bug uart_tx.v uart_tx_tb.v
    vvp sim_bug
