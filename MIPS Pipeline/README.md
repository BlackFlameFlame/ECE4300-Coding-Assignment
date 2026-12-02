# ECE 4300 – MIPS Full Pipeline and Forwarding Optimization

## Design Scope and Assumptions

This project integrates the five stages of a 32-bit MIPS pipelined processor using Verilog HDL and Xilinx Vivado. The pipeline consists of Instruction Fetch (IF), Instruction Decode (ID), Execute (EX), Memory Access (MEM), and Write-Back (WB). Each stage communicates through pipeline registers to allow multiple instructions to execute simultaneously.

The original MIPS pipeline uses NOP instructions to avoid data hazards between dependent instructions. An optimized version introduces a Forwarding Unit that detects register dependencies and forwards data from the EX/MEM or MEM/WB stages directly to the Execute stage.

Both implementations use a 10 ns clock period and are verified through Vivado Behavioral Simulation.

## Requirements

| Requirement | Description | Verification Method |
|---|---|---|
| Five-Stage Pipeline | Integrate Fetch, Decode, Execute, Memory, and Write-Back. | Full-pipeline simulation |
| Instruction Memory | Load instructions from `instr.mem`. | Verify instruction outputs |
| Data Memory | Initialize memory using `data.mem`. | Verify LW operations |
| Register File | Read and write the correct register values. | Monitor registers `$0`–`$3` |
| Control Signals | Generate appropriate signals for LW, SW, R-Type, and BEQ instructions. | Inspect pipeline control signals |
| Pipeline Registers | Transfer instruction data and control signals between stages. | Verify clocked outputs |
| Forwarding Unit | Detect register dependencies between pipeline stages. | Monitor `ForwardA` and `ForwardB` |
| Forwarding MUXes | Select forwarded operands when dependencies are detected. | Monitor forwarded register operands |
| Final Register Values | Produce the expected results after instruction execution. | Compare register-file values |

## Implementation

### Source Code

| File | Description |
|---|---|
| [mips_pipeline.v](https://github.com/BlackFlameFlame/ECE4300-Coding-Assignment/blob/main/MIPS%20Pipeline/mips_pipeline.v) | Connects the original five-stage MIPS pipeline. |
| [mips_pipeline_tb.v](https://github.com/BlackFlameFlame/ECE4300-Coding-Assignment/blob/main/MIPS%20Pipeline/mips_pipeline_tb.v) | Tests the original MIPS processor. |
| [fetch.v](https://github.com/BlackFlameFlame/ECE4300-Coding-Assignment/blob/main/MIPS%20Pipeline/fetch.v) | Implements Instruction Fetch. |
| [decode.v](https://github.com/BlackFlameFlame/ECE4300-Coding-Assignment/blob/main/MIPS%20Pipeline/decode.v) | Implements Instruction Decode. |
| [execute.v](https://github.com/BlackFlameFlame/ECE4300-Coding-Assignment/blob/main/MIPS%20Pipeline/execute.v) | Implements arithmetic, logical operations, and branch calculations. |
| [mem_stage.v](https://github.com/BlackFlameFlame/ECE4300-Coding-Assignment/blob/main/MIPS%20Pipeline/mem_stage.v) | Connects Memory Access and Write-Back. |
| [control.v](https://github.com/BlackFlameFlame/ECE4300-Coding-Assignment/blob/main/MIPS%20Pipeline/control.v) | Generates instruction control signals. |
| [regfile.v](https://github.com/BlackFlameFlame/ECE4300-Coding-Assignment/blob/main/MIPS%20Pipeline/regfile.v) | Implements the 32-register file. |
| [idExLatch.v](https://github.com/BlackFlameFlame/ECE4300-Coding-Assignment/blob/main/MIPS%20Pipeline/idExLatch.v) | Stores decoded instruction data and control signals. |
| [ex_mem.v](https://github.com/BlackFlameFlame/ECE4300-Coding-Assignment/blob/main/MIPS%20Pipeline/ex_mem.v) | Stores Execute-stage outputs. |
| [mem_wb.v](https://github.com/BlackFlameFlame/ECE4300-Coding-Assignment/blob/main/MIPS%20Pipeline/mem_wb.v) | Stores Memory-stage outputs. |
| [instrMem.v](https://github.com/BlackFlameFlame/ECE4300-Coding-Assignment/blob/main/MIPS%20Pipeline/instrMem.v) | Loads instructions from instruction memory. |
| [data_memory.v](https://github.com/BlackFlameFlame/ECE4300-Coding-Assignment/blob/main/MIPS%20Pipeline/data_memory.v) | Reads and writes data memory. |
| [instr.mem](https://github.com/BlackFlameFlame/ECE4300-Coding-Assignment/blob/main/MIPS%20Pipeline/instr.mem) | Stores the instruction sequence. |
| [data.mem](https://github.com/BlackFlameFlame/ECE4300-Coding-Assignment/blob/main/MIPS%20Pipeline/data.mem) | Stores initial data memory values. |
| [forwarding.v](https://github.com/BlackFlameFlame/ECE4300-Coding-Assignment/blob/main/MIPS%20Pipeline/forwarding.v) | Detects register dependencies and generates forwarding control signals. |
| [mips_pipeline_forwarding.v](https://github.com/BlackFlameFlame/ECE4300-Coding-Assignment/blob/main/MIPS%20Pipeline/mips_pipeline_forwarding.v) | Integrates the Forwarding Unit and operand multiplexers. |
| [mips_pipeline_forwarding_tb.v](https://github.com/BlackFlameFlame/ECE4300-Coding-Assignment/blob/main/MIPS%20Pipeline/mips_pipeline_forwarding_tb.v) | Tests the forwarding-enabled MIPS pipeline. |

### Implementation Notes

**Original MIPS Pipeline**

The original processor connects all five pipeline stages using the top module `mips_pipeline.v`. Instruction memory provides instructions to Fetch, while Decode generates the control signals required for Execute, Memory, and Write-Back.

The original test program first loads values into registers `$1`, `$2`, and `$3`. R-type ADD instructions then update register `$1`. NOP instructions are placed between dependent operations to prevent data hazards.

**MIPS Pipeline With Forwarding**

The forwarding implementation adds `forwarding.v` and `mips_pipeline_forwarding.v`. The existing `decode.v` and `idExLatch.v` modules were modified to transfer instruction bits `[25:21]`, identifying the `rs` register needed for forwarding comparisons.

The Forwarding Unit generates `ForwardA` and `ForwardB`, which control two multiplexers connected to the register-data inputs of the Execute stage.

This lets dependent ALU instructions use recently calculated results without waiting for the normal register Write-Back.

## Verification

### Verification Strategy

The original and forwarding pipelines were tested using Xilinx Vivado Behavioral Simulation with a 10 ns clock period.

The original simulation verified instruction execution, pipeline control signals, ALU results, memory outputs, and register updates.

The forwarding simulation additionally monitored `ForwardA`, `ForwardB`, and the forwarded register operands to confirm that dependencies were detected and the forwarding paths were selected.

### Testbench and Waveform
![Mips Pipeline](https://github.com/BlackFlameFlame/ECE4300-Coding-Assignment/blob/main/MIPS%20Pipeline/images/mips_pipeline_waveform.png)
![Mips Pipeline](https://github.com/BlackFlameFlame/ECE4300-Coding-Assignment/blob/main/MIPS%20Pipeline/images/mips_pipeline_0-140ns.png)
![Mips Pipeline](https://github.com/BlackFlameFlame/ECE4300-Coding-Assignment/blob/main/MIPS%20Pipeline/images/mips_pipeline_140-250ns.png)
The MIPS Pipeline testbench source is available [*here*](https://github.com/BlackFlameFlame/ECE4300-Coding-Assignment/blob/main/MIPS%20Pipeline/mips_pipeline_tb.v)

![Mips Pipeline Forwarding](https://github.com/BlackFlameFlame/ECE4300-Coding-Assignment/blob/4248a257e10dfaf3f6e27a8882ac4237f1d23781/MIPS%20Pipeline/images/mips_pipeline_forwording_2.png)
The MIPS Pipeline testbench source is available [*here*](https://github.com/BlackFlameFlame/ECE4300-Coding-Assignment/blob/main/MIPS%20Pipeline/mips_pipeline_forwarding_tb.v)
