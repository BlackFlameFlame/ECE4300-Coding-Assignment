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

## Architecture

### Timing or Behavioral Summary

The original MIPS processor executes instructions through five pipeline stages. Each stage processes an instruction while other instructions advance through the remaining stages.

| Stage | Operation | Description |
|---|---|---|
| IF | Instruction Fetch | Reads the instruction from memory and increments the PC. |
| ID | Instruction Decode | Generates control signals, reads registers, and sign-extends immediate values. |
| EX | Execute | Performs ALU operations, calculates branch addresses, and selects destination registers. |
| MEM | Memory Access | Performs memory reads/writes and evaluates branch conditions. |
| WB | Write-Back | Writes ALU or memory results into the register file. |

In the original pipeline, filler instructions are inserted between dependent operations to prevent incorrect register values from being used before Write-Back is complete.

The forwarding implementation adds a Forwarding Unit that compares the source registers in ID/EX against destination registers in EX/MEM and MEM/WB. When dependencies are detected, the forwarding multiplexers select the most recent eligible data instead of the original register operands.

### Forwarding Control Truth Table

| ForwardA / ForwardB | Selected Data | Description |
|---|---|---|
| `00` | ID/EX Register Data | Uses the original register operand. |
| `01` | MEM/WB Write-Back Data | Forwards data from the Write-Back stage. |
| `10` | EX/MEM ALU Result | Forwards the result from the previous Execute stage. |
| `11` | Unused | Not assigned by the Forwarding Unit. |

The EX/MEM forwarding path has priority over MEM/WB for eligible results. Load instructions are excluded from EX/MEM ALU-result forwarding because the ALU output represents a memory address rather than the loaded value.

## Implementation

### Source Code

| File | Description |
|---|---|
| `mips_pipeline.v` | Connects the original five-stage MIPS pipeline. |
| `mips_pipeline_tb.v` | Tests the original MIPS processor. |
| `fetch.v` | Implements Instruction Fetch. |
| `decode.v` | Implements Instruction Decode. |
| `execute.v` | Implements arithmetic, logical operations, and branch calculations. |
| `mem_stage.v` | Connects Memory Access and Write-Back. |
| `control.v` | Generates instruction control signals. |
| `regfile.v` | Implements the 32-register file. |
| `idExLatch.v` | Stores decoded instruction data and control signals. |
| `ex_mem.v` | Stores Execute-stage outputs. |
| `mem_wb.v` | Stores Memory-stage outputs. |
| `instrMem.v` | Loads instructions from instruction memory. |
| `data_memory.v` | Reads and writes data memory. |
| `instr.mem` | Stores the instruction sequence. |
| `data.mem` | Stores initial data memory values. |
| `forwarding.v` | Detects register dependencies and generates forwarding control signals. |
| `mips_pipeline_forwarding.v` | Integrates the Forwarding Unit and operand multiplexers. |
| `mips_pipeline_forwarding_tb.v` | Tests the forwarding-enabled MIPS pipeline. |

### Implementation Notes

**Original MIPS Pipeline**

The original processor connects all five pipeline stages using the top module `mips_pipeline.v`. Instruction memory provides instructions to Fetch, while Decode generates the control signals required for Execute, Memory, and Write-Back.

The original test program first loads values into registers `$1`, `$2`, and `$3`. R-type ADD instructions then update register `$1`. NOP instructions are placed between dependent operations to prevent data hazards.

**MIPS Pipeline With Forwarding**

The forwarding implementation adds `forwarding.v` and `mips_pipeline_forwarding.v`. The existing `decode.v` and `idExLatch.v` modules were modified to transfer instruction bits `[25:21]`, identifying the `rs` register needed for forwarding comparisons.

The Forwarding Unit generates `ForwardA` and `ForwardB`, which control two multiplexers connected to the Execute stage's register-data inputs.

This allows dependent ALU instructions to use recently calculated results without waiting for normal register Write-Back.

## Verification

### Verification Strategy

The original and forwarding pipelines were tested using Xilinx Vivado Behavioral Simulation with a 10 ns clock period.

The original simulation verified instruction execution, pipeline control signals, ALU results, memory outputs, and register updates.

The forwarding simulation additionally monitored `ForwardA`, `ForwardB`, and the forwarded register operands to confirm that dependencies were detected and the forwarding paths were selected.

### Testbench and Waveform

The original pipeline was simulated using `mips_pipeline_tb.v`. The waveform was organized into Fetch, Decode, Execute, Memory/Write-Back, and Register File sections.

The forwarding pipeline was simulated using `mips_pipeline_forwarding_tb.v`. Additional waveform signals were monitored to observe forwarding operations between pipeline stages.

The forwarding simulation showed changes in `ForwardA` and `ForwardB`, including selections of `10`, indicating EX/MEM forwarding activity.

Both simulations produced the expected final register values.

### Results

| Test Case | Expected Result | Observed Result | Status |
|---|---|---|---|
| Original Fetch | Read instructions from memory | Instructions fetched | Pass |
| Original Decode | Generate control signals | Control signals observed | Pass |
| Original Execute | Perform ALU operations | Expected arithmetic results | Pass |
| Original Write-Back | Update destination registers | Register values updated | Pass |
| Forwarding Unit | Detect register dependencies | Forwarding control activated | Pass |
| ForwardA | Select appropriate operand A | `00` and `10` observed | Pass |
| ForwardB | Select appropriate operand B | `00` and `10` observed | Pass |
| Register `$0` | `00000000` | `00000000` | Pass |
| Register `$1` | `0000000C` | `0000000C` | Pass |
| Register `$2` | `00000002` | `00000002` | Pass |
| Register `$3` | `00000003` | `00000003` | Pass |

The original and forwarding simulations produced matching register results. Register `$1` progressed through the values 1, 3, 6, and 12, while registers `$2` and `$3` retained the loaded values 2 and 3.

The forwarding waveform demonstrated that forwarding control signals were activated while preserving the expected results.

### Performance Comparison

| Feature | Original Pipeline | Forwarding Pipeline |
|---|---|---|
| Pipeline Stages | 5 | 5 |
| Clock Period | 10 ns | 10 ns |
| NOP Instructions | Used to avoid hazards | Can be reduced for ALU dependencies |
| Forwarding Unit | No | Yes |
| EX/MEM Forwarding | No | Yes |
| MEM/WB Forwarding | No | Yes |
| Final Register Results | Correct | Correct |

The forwarding implementation provides an opportunity to reduce execution time by eliminating unnecessary NOP instructions between dependent ALU operations.

However, the current simulations use the original instruction sequence containing filler instructions. Therefore, the observed results verify forwarding activity and functional correctness but do not establish a measured speed improvement.

## Reproduction Instructions

1. Open the ECE 4300 MIPS Pipeline project in Xilinx Vivado.
2. Add all required Verilog design sources.
3. Add `instr.mem` and `data.mem` to the project for memory initialization.
4. Select `mips_pipeline_tb.v` as the simulation top for the original processor.
5. Run Behavioral Simulation and monitor the pipeline stages and register file.
6. Select `mips_pipeline_forwarding_tb.v` as the simulation top for the forwarding implementation.
7. Run Behavioral Simulation and add `ForwardA`, `ForwardB`, and the forwarded register operands to the waveform.
8. Verify that the final register values match the expected results.

## Repository Organization

The repository includes the original MIPS pipeline implementation, forwarding optimization, testbenches, and memory initialization files.

The original pipeline is implemented through `mips_pipeline.v`, while the forwarding-enabled processor is implemented through `mips_pipeline_forwarding.v`.

Each implementation has a separate testbench, allowing both versions to be simulated independently.

## Known Issues and Future Improvements

The current forwarding implementation handles many ALU data dependencies but does not include a dedicated load-use hazard detection unit. Load-use dependencies require stalling because the loaded memory data is not available early enough for immediate use by the next instruction.

Branch flushing and additional pipeline hazard handling could also be implemented to improve processor correctness for more complex instruction sequences.

Future testing should include consecutive dependent instructions without filler instructions to measure the performance improvement from forwarding.

## Conclusion

The original MIPS pipeline successfully integrates the five processor stages and produces the expected register results. The forwarding optimization adds dependency detection and operand selection between pipeline stages while preserving the correct execution results.

Overall, the project demonstrates the operation of a five-stage MIPS processor and how forwarding can improve pipeline efficiency by reducing unnecessary delays between dependent arithmetic instructions.
