# Build and validation guide

## Current status

The repository currently contains the eight supplied RTL modules and twelve supplied testbench files. The original controller AXI slave, T3 BRAM-hammer module, top-level custom-IP wrapper, firmware, Python host tools, XDC, and Vivado project files were referenced in the report but were not supplied as source files.

Because of these missing dependencies, a complete project build is not yet reproducible from this repository alone.

## Suggested simulation environment

The original report uses Vivado 2025.2 / xsim. A compatible Verilog-2001 simulator may also be used for the RTL portions that do not depend on Xilinx primitives.

Before running a testbench, confirm that all instantiated modules are present. In particular, the controller-related testbenches instantiate `axi4_lite_slave`, which is currently absent.

## Testbench inventory

| Testbench | Intended coverage |
|---|---|
| `tb_axi4_lite_slave.v` | Basic AXI4-Lite write/read |
| `tb_axi4_lite_slave_full.v` | AXI protocol, register and error-path regression |
| `tb_sync_fifo.v` | FIFO operation and scoreboard |
| `tb_sync_fifo_full.v` | FIFO full/empty and boundary behaviour |
| `tb_trojan.v` | Trojan activation / scoreboard |
| `tb_trojan_all.v` | Natural trigger sequence for T1–T4 and forced activation |
| `tb_trojan_full.v` | Full Trojan tests and variants |
| `tb_ro_monitor.v` | RO monitor behaviour |
| `tb_cdc_protocol.v` | Sensor/monitor CDC protocol |
| `tb_gaps.v` | Gap and timing cases |
| `tb_live_replay.v` | Live-record replay |
| `tb_system.v` | Controller and monitor integration |

These names indicate intended test coverage; they do not imply that the suite has been run successfully in this repository.

## Validation checklist

- [ ] Restore or reconstruct the missing AXI controller slave.
- [ ] Restore or reconstruct the T3 BRAM-hammer payload.
- [ ] Restore or reconstruct the top-level `ht_detect_ip` wrapper.
- [ ] Compile all RTL with Vivado 2025.2.
- [ ] Run each testbench and save xsim logs and waveform files.
- [ ] Compare waveforms against the supplied presentation.
- [ ] Run synthesis and implementation with the original XDC constraints.
- [ ] Rebuild/export the hardware platform and compile the ARM firmware.
- [ ] Run host-side GMM training and detection using versioned datasets.
- [ ] Reproduce the report's detection metrics and retain the raw evaluation data.

## Do not infer a pass from a screenshot

A waveform screenshot is useful as an expected-behaviour reference, but it is not a substitute for an executable testbench, simulator log, or waveform database.
