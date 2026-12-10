# Fixed-Point CNN Inference RTL

A complete Verilog datapath for ten-class CNN inference using banked SRAM, three 3 × 3 convolution stages, a residual branch, global average pooling, and fixed-point Softmax. The repository contains all 19 RTL source files and self-checking tests with synthetic inputs.

## Dataflow

```text
Unshuffled feature map -> Conv1 -> Conv2 -> max pooling ---+
                            +---> Conv3 (stride 2) -------+--> residual sum
                                                               |
                                                               v
                                                global average pooling -> Softmax
```

Conv2 and Conv3 use the same Conv1 feature map. The stride-two branch produces a spatial grid that aligns with the pooled Conv2 branch. The controller schedules the convolutions and SRAM traffic, and the datapath requantizes intermediate results before reuse.

| Datapath item | Representation |
| --- | --- |
| Activations | 12 bits with four fractional bits |
| Weights and biases | Signed 8 bits with six fractional bits |
| SRAM feature-map word | 16 activation lanes packed into 192 bits |
| Class probabilities | Unsigned 24 bits with 23 fractional bits |

## Run the tests

With Icarus Verilog and GNU Make installed, run from the repository root:

```sh
make test
```

| Regression | What it checks |
| --- | --- |
| Arithmetic units | Signed kernel row MACs, max pooling, residual addition, and saturation |
| Uniform classifier | Ten probability writes, 0.1 per class, normalization, and completion |
| Single-class bias | One injected Conv3 bias shifts the expected class probability according to an independent Softmax calculation |
| Nonzero weights | Analytically predictable Conv1, Conv2, and stride-two Conv3 with constant features and weights. The test checks the pooled logits and all ten probability writes |

The synthetic full-pipeline cases complete in **1,192 clocks** as counted by the testbench. All fixtures are generated in the testbenches.

Direct commands for PowerShell with Icarus Verilog on PATH:

```powershell
New-Item -ItemType Directory -Force build | Out-Null
$rtl = @(Get-ChildItem rtl -Filter '*.v' | ForEach-Object FullName)
iverilog -g2012 -s arithmetic_tb -o build/arithmetic.vvp @rtl tb/arithmetic_tb.sv
if ($LASTEXITCODE -ne 0) { throw 'Arithmetic build failed' }
vvp build/arithmetic.vvp
if ($LASTEXITCODE -ne 0) { throw 'Arithmetic test failed' }
iverilog -g2012 -s convnet_tb -o build/convnet.vvp @rtl tb/convnet_tb.sv
if ($LASTEXITCODE -ne 0) { throw 'ConvNet build failed' }
foreach ($case in @('', '+biased', '+weighted')) {
    if ($case) { vvp build/convnet.vvp $case } else { vvp build/convnet.vvp }
    if ($LASTEXITCODE -ne 0) { throw "ConvNet test failed: $case" }
}
```

## Top-level interface

Use [`ConvNet_top`](rtl/ConvNet_top.v) with the default data widths. Preload group A with the unshuffled feature map and supply the weight and bias read ports. The simulation harness uses clocked reads and active-low write enables and word-mask bits. After synchronous active-low reset, pulse `enable` for one clock. At completion, `valid` asserts and group C bank 0 addresses 0–9 contain the ten probabilities in their low 24 bits. Reset before starting another inference.

## Source layout

- [`rtl/`](rtl/) contains the original layers, fixed-point arithmetic, pipeline registers, state machine, and SRAM controllers.
- [`tb/`](tb/) contains portable SRAM arrays and independent checks for the full path and arithmetic units.

The portable release replaces constant group A SRAM-control assignments with continuous drivers and widens the Softmax denominator to handle ten equal maximum LUT values without overflow. The hardware datapath and layer schedule are retained. This release was verified in RTL simulation.
