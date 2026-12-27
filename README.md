# Asynchronous FIFO Design using Verilog HDL

## Project Overview

Designed and verified an Asynchronous FIFO (First-In First-Out) using Verilog HDL.

An asynchronous FIFO is used to transfer data between two different clock domains. It allows data to be written using an independent write clock and read using an independent read clock.

## Design Specifications

- Data Width: 8 bits
- FIFO Depth: 8
- Address Width: 3 bits
- Pointer Width: 4 bits
- Write Clock: Independent clock
- Read Clock: Independent clock
- Simulation Tool: Xilinx Vivado 2024.2

## Key Features

- Independent read and write clock domains.
- Binary and Gray-code pointer implementation.
- Clock-domain synchronization.
- Full and empty flag generation.
- Almost-full and almost-empty flag generation.
- Reset synchronization.
- Data storage and retrieval.

## Design Architecture

The FIFO consists of:

1. Write Pointer Logic
2. Read Pointer Logic
3. FIFO Memory
4. Gray Code Conversion
5. Clock Domain Synchronization
6. Full and Empty Flag Generation

## Verification

The design was verified using a Verilog testbench.

Test scenarios include:

- FIFO reset operation.
- Normal write and read operations.
- FIFO full condition.
- FIFO empty condition.
- Almost-full and almost-empty conditions.
- Independent write and read clock operation.
- Reset recovery.

## Tools Used

- Verilog HDL
- Xilinx Vivado 2024.2
- XSim Simulator

## Repository Structure

- RTL: Verilog design modules.
- Testbench: Verification testbench.
- Simulation_Results: Simulation waveforms and outputs.
- Documentation: Design architecture.

## Author

Harsha Vardhan Reddy Challa

Electronics and Communication Engineering

GitHub: Hvr-challa
