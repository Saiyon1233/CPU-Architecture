# 32-bit CPU in VHDL

A complete 32-bit CPU designed in VHDL: datapath, FSM control unit, structural ALU, and split instruction and data memories, built as an Intel Quartus II project for the Cyclone IV E FPGA (EP4CE115F29C7, the DE2-115 board).

The processor runs programs stored in a 64-word system memory initialized from a `.mif` file. The control unit sequences the datapath through each instruction: fetch the instruction into the IR, route operands through the A and B registers, run the ALU, and write results back to memory or the registers. Flag registers hold the carry (C) and zero (Z) outputs of the ALU. About 2,380 lines of VHDL across 23 files.

## How it works

- **Fetch.** The program counter (PC) addresses the system memory; the fetched instruction is loaded into the instruction register (IR).
- **Execute.** The FSM control unit (`control_new.vhd`) decodes the instruction and drives the datapath control signals: register loads and clears, mux selects, ALU operation, and memory write enable.
- **Operands.** The datapath holds 32-bit A and B registers. Immediates reach the ALU through the extension units: `LZE` zero-extends the low 16 bits, `UZE` extends into the upper half, and `RED` reduces a 32-bit value to the 8-bit data-memory address.
- **Write back.** ALU results go to the data memory (256 words × 32 bits), back into the registers, or out to the 7-segment display decoder, depending on the instruction.

The top-level simulation entity (`cpu_test_sim`) wires the CPU core to the system memory and exposes the internals for testing: register A and B outputs, the C and Z flags, the IR and PC, and the address and data buses.

## ALU operations

The ALU takes a 3-bit operation code. Addition and subtraction run on a structural 32-bit ripple-carry adder built up from 1-bit full adders (4 → 8 → 16 → 32 bits), and every operation sets the zero flag, with carry-out where it applies.

| Op | Operation |
|---|---|
| 000 | A AND B |
| 001 | A OR B |
| 010 | A + B |
| 011 | Pass B |
| 100 | A shifted left 1 |
| 101 | A shifted right 1 |
| 110 | A − B |

## Memory

| Memory | Size | Notes |
|---|---|---|
| System (instruction) memory | 64 words × 32 bits | Altera RAM megafunction, initialized from `system_memory.mif` |
| Data memory | 256 words × 32 bits | VHDL RAM array, 8-bit address, write enable and output enable |

## Code map

| File | What it does |
|---|---|
| `cpu_test_sim.vhd` | Top level for simulation: CPU core + system memory, with debug outputs |
| `cpu1.vhd` | The CPU core: instantiates the control unit and the datapath |
| `control_new.vhd` | FSM control unit used by the design (an earlier draft is kept as `control.vhd`) |
| `data_path.vhd` | Datapath: registers, PC, IR, ALU, muxes, extension units, data memory |
| `alu.vhd` | ALU: logic, add/subtract, and shift operations with zero and carry flags |
| `adder32.vhd`, `adder16.vhd`, `adder8.vhd`, `adder4.vhd`, `fulladd.vhd` | Ripple-carry adder tree, from a 1-bit full adder up to 32 bits |
| `add.vhd` | Incrementer used by the program counter |
| `pc.vhd` | 32-bit program counter with load, increment, and clear |
| `register32.vhd` | 32-bit register with clear and load (used for A, B, and IR) |
| `data_mem.vhd` | 256×32 data RAM |
| `system_memory.vhd`, `system_memory.mif` | Instruction memory (Altera megafunction) and its initialization file |
| `LZE.vhd`, `UZE.vhd`, `RED.vhd` | Immediate extension and address reduction units |
| `mux2to1.vhd`, `mux4to1.vhd` | Multiplexers used across the datapath |
| `seg7.vhd` | 7-segment display decoder |
| `reset_circuit.vhd` | Reset circuit, with its own waveform test |

## Simulation

Verified in Quartus with vector waveform files:

- `cpu_test_sim.vwf` runs the full processor and shows the register, flag, PC, IR, and bus outputs cycle by cycle.
- `reset_circuit.vwf` tests the reset circuit on its own.

## Build and run

1. Open `CPU.qpf` in Intel Quartus II (13.0 SP1). The project targets the Cyclone IV E EP4CE115F29C7, with `cpu_test_sim` as the top-level entity.
2. Edit `system_memory.mif` to change the program in instruction memory.
3. Compile the project.
4. Run the waveform simulations (`cpu_test_sim.vwf`, `reset_circuit.vwf`) in the Quartus simulator to watch the processor execute.

## Tech

VHDL · Intel Quartus II · Cyclone IV E FPGA (EP4CE115F29C7) · FSM control unit · structural datapath design · ripple-carry adders · waveform simulation
