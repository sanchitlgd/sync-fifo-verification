# Parameterized Synchronous FIFO with SystemVerilog Verification Environment

A GitHub-quality **SystemVerilog verification environment** for a parameterized synchronous FIFO, developed as an RTL Design and Verification portfolio project.

The project demonstrates a complete **layered verification architecture** using SystemVerilog classes, mailboxes, constrained-random stimulus, a queue-based reference model, and a self-checking scoreboard while remaining compatible with **Vivado XSim**.

---

## Project Overview

This repository contains:

- Parameterized synchronous FIFO RTL
- Layered SystemVerilog verification environment
- Directed and constrained-random testing
- Self-checking scoreboard
- Queue-based reference model
- Vivado-compatible simulation

The verification environment validates FIFO functionality through both deterministic and randomized test scenarios without relying on UVM.

---

# Features

## RTL

- Parameterized data width
- Parameterized FIFO depth
- Circular buffer implementation
- Pointer-based FIFO architecture
- Registered read interface
- Full flag generation
- Empty flag generation
- Write protection when FIFO is full
- Read protection when FIFO is empty

---

## Verification

- Layered verification architecture
- Transaction-based stimulus generation
- Mailbox-based communication
- Generator
- Driver
- Monitor
- Scoreboard
- Queue-based reference FIFO model
- Directed testing
- Constrained-random testing
- Self-checking verification
- PASS / FAIL reporting

---

# Repository Structure

```text
sync_fifo_verification/
│
├── rtl/
│   └── syn_FIFO.v
│
├── tb/
│   ├── interface.sv
│   ├── transaction.sv
│   ├── generator.sv
│   ├── driver.sv
│   ├── monitor.sv
│   ├── scoreboard.sv
│   ├── environment.sv
│   ├── test.sv
│   └── Tb_top.sv
│
├── assertions/
├── docs/
│   ├── waveform.png
│   └── scoreboard_report.png
├── scripts/
│
├── README.md
├── LICENSE
└── .gitignore
```

---

# Verification Architecture

```
                +------------------+
                |    Generator     |
                +------------------+
                          |
                       Mailbox
                          |
                          v
                +------------------+
                |      Driver      |
                +------------------+
                          |
                          v
                +------------------+
                |   FIFO Interface |
                +------------------+
                          |
                          v
                +------------------+
                |    FIFO (DUT)    |
                +------------------+
                          |
                          v
                +------------------+
                |     Monitor      |
                +------------------+
                          |
                       Mailbox
                          |
                          v
                +------------------+
                |    Scoreboard    |
                +------------------+
```

## Example Waveform

The waveform below demonstrates write/read operations, pointer progression, and valid data transfer during simulation.

![Waveform](docs/waveform.png)

---

# Verification Components

## Transaction

Represents a single FIFO operation.

Each transaction contains:

- Write enable
- Read enable
- Write data
- Read data
- Full status
- Empty status
- Read valid

---

## Generator

Produces both directed and constrained-random transactions.

Directed phases include:

- Empty FIFO read attempts
- FIFO fill
- FIFO drain
- Random mixed traffic

---

## Driver

Receives transactions from the generator and drives the DUT interface synchronously with the system clock.

---

## Monitor

Passively samples DUT activity and forwards completed transactions to the scoreboard.

The monitor aligns control signals with the DUT's registered outputs to ensure accurate checking.

---

## Scoreboard

Implements a reference FIFO using a SystemVerilog queue.

The scoreboard verifies:

- FIFO ordering
- Read data correctness
- Full flag
- Empty flag
- Read valid
- Overflow attempts
- Underflow attempts

A final PASS / FAIL report is generated automatically.

---

# Verification Methodology

The verification strategy combines directed testing with constrained-random stimulus.

The test sequence consists of:

1. Underflow testing by attempting reads from an empty FIFO.
2. FIFO fill until full.
3. Additional write attempts after full.
4. FIFO drain until empty.
5. Constrained-random read/write traffic.

Every monitored transaction is compared against the reference FIFO model inside the scoreboard.

---

## Simulation Results

The verification environment is self-checking and prints a final scoreboard summary after every simulation.

![Scoreboard Report](docs/scoreboard_report.png)

---

# Running the Simulation

The project has been verified using:

- Xilinx Vivado 2017.4 (XSim)

To simulate:

1. Create a new Vivado project.
2. Add `rtl/syn_FIFO.v` as a Design Source.
3. Add all files under `tb/` as Simulation Sources.
4. Set `Tb_top` as the simulation top module.
5. Launch Behavioral Simulation.
6. Run the simulation until completion.

---

## Future Improvements

- Functional coverage
- UVM-based verification environment
- Asynchronous FIFO implementation
- Almost Full / Almost Empty flags
- Continuous Integration (CI) support

---

# Skills Demonstrated

- Verilog RTL Design
- SystemVerilog Verification
- Layered Testbench Architecture
- Transaction-Based Verification
- Mailbox Communication
- Self-Checking Scoreboard
- Directed and Constrained-Random Testing
- Vivado XSim Simulation

---

# License

This project is released under the MIT License.

---

# Author

Sanchit Sharma

RTL Design & Verification Portfolio Project