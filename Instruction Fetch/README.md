# Lab 1 - Instruction Fetch (IF)

## Design Scope and Assumptions
In Scope: 
Implementation of the Instruction Fetch (IF) state of a 32-bit MIPS pipeline using five components:
Program Counter (PC), Multiplexer (MUX), Incrementer, Instruction Memory, and IF/ID Pipeline Latch


Out of Scope: 
Instruction decoding, execution, data memory access, register write-back, and the remaining pipeline stages

Assumption:
  - Uses 32-bit instructions and addresses
  - PC and IF/ID Latch updates on the rising edge of the clock
  - Reset is active-high and asynchronous for the PC and IF/ID Latch
  - PC increments by 4 during normal sequential execution
  - Instruction memory uses direct addressing without an offset or address shifting
  - The MUX selects either the sequential address or branch address
  - The Testbench uses a 10 ns clock period

Limitations:
  - Only the first 10 instructions are initialized
  - The simulation memory uses 40 addressable locations instead of allocating all 2^32 words
  - Uninitialized or out-of-range memory addresses return unknown values
  - Branch control and branch target addresses are supplied externally

## Requirements
| Requirement | Description | Verification Method | 
|---|---|---|
| REQ-01 | The PC shall store and update a 32-bit address on the rising clock edge | PC testbench and waveform |
| REQ-02 | The MUX shall select between the sequential or branch addresses | MUX testbench and waveform |
| REQ-03 | The Incrementer shall add 4 to the current PC address | Incrementer testbench and waveform |
| REQ-04 | Instruction Memory shall return the instruction stored at the specified address without an offset | Instruction Memory testbench and waveform |
| REQ-05 | The IF/ID Latch shall store the instruction and the next PC address on the rising edge of the clock | IF/ID Latch testbench and waveform |
| REQ-06 | The complete IF stage shall connect all five components and fetch the instruction sequentially | Fetch testbench and waveform |
| REQ-07 | The PC and IF/ID Latch shall clear their outputs when reset is asserted | Reset test cases |

## Implementation
### Source Code
| File | Description |
|---|---|
| ['mux.v'](https://github.com/BlackFlameFlame/ECE4300-Coding-Assignment/blob/568a7755109705a3497eb5972b71fb255304ad9c/Instruction%20Fetch/mux.v) | Selects between the sequential and branch addresses |
| ['PC.v'](https://github.com/BlackFlameFlame/ECE4300-Coding-Assignment/blob/568a7755109705a3497eb5972b71fb255304ad9c/Instruction%20Fetch/PC.v) | Stores and updates the current Program Counter |
| ['incrementer.v'](https://github.com/BlackFlameFlame/ECE4300-Coding-Assignment/blob/568a7755109705a3497eb5972b71fb255304ad9c/Instruction%20Fetch/incrementer.v) | Adds 4 to the current PC |
| ['instrMem.v'](https://github.com/BlackFlameFlame/ECE4300-Coding-Assignment/blob/568a7755109705a3497eb5972b71fb255304ad9c/Instruction%20Fetch/instrMem.v) | Stores and returns 32-bit instructions |
| ['ifIdLatch.v'](https://github.com/BlackFlameFlame/ECE4300-Coding-Assignment/blob/568a7755109705a3497eb5972b71fb255304ad9c/Instruction%20Fetch/ifIdLatch.v) | Stores the fetched instruction and next PC |
| ['fetch_tb.v'](https://github.com/BlackFlameFlame/ECE4300-Coding-Assignment/blob/568a7755109705a3497eb5972b71fb255304ad9c/Instruction%20Fetch/fetch_tb.v) | Testbench for verifying the complete IF stage | 

### Implementation Notes
- The PC and IF/ID Latch use nonblocking assignments to update their stored values on the rising edge of the clock.
- The MUX uses a select signal to determine whether the next PC address comes from the incrementer or Ex/MEM stage.
- The incrementer calculates the next sequential address by adding 4 to the current PC.
- Instruction Memory accesses memory directly using the specified address without shifting or applying an offset.
- The clock is generated in the testbench using forever #5 clk = ~clk;, producing a 10 ns clock period.
- The Incrementer and Instruction Memory include clock and reset inputs for compatibility with the IF stage.

## Verificaton
### Verification Strategy
The design is verified using Verilog behavioral simulation and timing diagrams. Each component is tested individually to verify its functionality before being connected into the complete Instruction Fetch Stage.

Verification covers: 
- Normal sequential instruction fetching and PC incrementing
- MUX selection between sequential and branch addresses
- Instruction Memory returning the correct values at specified addresses
- IF/ID Latch storing the instruction and next PC address
- Reset behavior of the PC and IF/ID Latch
- Operation of the complete Instruction Fetch stage

### Testbench and Waveform
![mux Waveform](https://github.com/BlackFlameFlame/ECE4300-Coding-Assignment/blob/main/Instruction%20Fetch/images/Screenshot%202026-10-14%20101855.png)

The mux Testbench source is available [*here*](https://github.com/BlackFlameFlame/ECE4300-Coding-Assignment/blob/main/Instruction%20Fetch/mux_tb.v).


![PC Waveform](https://github.com/BlackFlameFlame/ECE4300-Coding-Assignment/blob/main/Instruction%20Fetch/images/Screenshot%202026-10-14%20104036.png)

The PC Testbench source is available [*here*](https://github.com/BlackFlameFlame/ECE4300-Coding-Assignment/blob/main/Instruction%20Fetch/pc_tb.v).


![instrMem Waveform](https://github.com/BlackFlameFlame/ECE4300-Coding-Assignment/blob/main/Instruction%20Fetch/images/Screenshot%202026-10-14%20104640.png)

The instrMem Testbench source is available [*here*](https://github.com/BlackFlameFlame/ECE4300-Coding-Assignment/blob/c5bf9e01f3320f6cbb9b9c3309333a1c511d5d42/Instruction%20Fetch/instrMem_tb.v).


![incrementer Waveform](https://github.com/BlackFlameFlame/ECE4300-Coding-Assignment/blob/main/Instruction%20Fetch/images/Screenshot%202026-10-14%20104823.png)

The incrementer Testbench source is available [*here*](https://github.com/BlackFlameFlame/ECE4300-Coding-Assignment/blob/main/Instruction%20Fetch/incrementer_tb.v).


![ifIdLatch Waveform](https://github.com/BlackFlameFlame/ECE4300-Coding-Assignment/blob/main/Instruction%20Fetch/images/Screenshot%202026-10-14%20104327.png)

The ifIdLatch Testbench source is available [*here*](https://github.com/BlackFlameFlame/ECE4300-Coding-Assignment/blob/main/Instruction%20Fetch/ifIdLatch_tb.v).


![fetch Waveform](https://github.com/BlackFlameFlame/ECE4300-Coding-Assignment/blob/main/Instruction%20Fetch/images/Screenshot%202026-10-14%20102027.png)

The fetch Testbench source is available [*here*](https://github.com/BlackFlameFlame/ECE4300-Coding-Assignment/blob/main/Instruction%20Fetch/fetch_tb.v).

