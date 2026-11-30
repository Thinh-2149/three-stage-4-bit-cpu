# Three-Stage 4-Bit CPU

[Interactive demo](https://thinh-2149.github.io/three-stage-4-bit-cpu/) · [Verification runs](../../actions)

A three-stage implementation of the Tiny 4-Bit CPU instruction set uses fetch, decode/execute and writeback. Arithmetic wraps modulo 16. The newest accumulator value forwards into dependent ADD, SUB and JZ instructions. Taken branches discard the fetched wrong-path instruction. The design uses synchronous active-high reset on the rising clock edge.

The instruction encodings are LDI (0), ADD (1), SUB (2), JMP (3), JZ (4), and HLT (F). The low nibble holds the operand or target.

## Block diagram

```mermaid
flowchart LR
  A["Program ROM"]
  B["Fetch"]
  C["Decode and execute"]
  D["Writeback and retirement"]
  A --> B --> C --> D
```

## Signal interface

| Signal | Direction | Behavior |
| --- | --- | --- |
| step, instruction | Input | Advance the pipeline with the current ROM word |
| fetch_address, accumulator | Output | ROM address and architectural accumulator |
| retired, retired_address | Output | Instruction retirement and address |
| forwarded, flushed, halted | Output | Hazard and halt status |

## Verification

Forwarded arithmetic, taken-branch flush, wrong-path retirement exclusion, and a countdown loop exercising both branch outcomes.

The live demo uses an interactive browser model. Its recorded testbench sample table uses the Icarus Verilog VCD. GitHub Actions retains the full VCD, sample JSON, and Yosys synthesis log.

## Reproduce locally

With Icarus Verilog, Yosys and Node.js installed, run the following from this directory.

```sh
iverilog -g2012 -s test -o simulation rtl.sv test.sv
vvp simulation
yosys -p 'read_verilog -sv rtl.sv; synth -top circuit; check -assert; stat'
node build.cjs
```

Open `dist/index.html` to see the demo with recorded RTL samples. The checked-in `index.html` also opens offline.
