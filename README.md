# Golden-Free Hardware Trojan Detection

**Project:** Golden-Free Hardware Trojan Detection in an AXI4-Lite Memory Controller Using Ring-Oscillator Sensors and GMM.

**Author:** Nikhil Kumar

This repository contains the supplied Verilog RTL modules and simulation testbenches, plus a detailed implementation specification and validation notes transcribed from the project report and final presentation.

## Project overview

The design described in the project documents combines:

- An AXI4-Lite memory controller with a 16 x 8-bit synchronous FIFO.
- Four hardware Trojan behaviours (T1–T4), protected by a configuration key.
- Eight ring-oscillator sensors and a sequential scan controller.
- A second AXI4-Lite monitor interface that captures coherent sensor counts and Trojan status.
- Zynq-7000 / PYNQ-Z2 integration, ARM firmware, UART streaming, and host-side GMM anomaly detection.

## Repository layout

- `rtl/` — eight supplied Verilog RTL modules and missing-source reconstruction status.
- `testbenches/` — twelve supplied simulation testbenches.
- `docs/PROJECT_SPECIFICATION.md` — architecture, register maps, Trojan triggers, RO scan flow, host pipeline, and reported results.
- `docs/RTL_ARCHITECTURE_AND_WAVEFORM_REFERENCE.md` — block and waveform observations from the final presentation.
- `docs/BUILD_AND_VALIDATION.md` — simulator guidance, testbench inventory, and validation checklist.
- `firmware/` — notes for the ARM/Zynq firmware source.
- `python/` — notes for the host-side GMM and dashboard scripts.
- `vivado/` — notes for the Vivado project and block design.
- `constraints/` — notes for the missing XDC constraints.
- `results/` — reproducibility and evidence guidance.

## Current implementation status

The supplied RTL and testbench files are committed. However, the original source files below were referenced by the report but were not included in the uploaded source set:

- `axi4_lite_slave.v`
- `trojan_bram_hammer.v`
- Top-level `ht_detect_ip.v`
- ARM firmware (`ps_collect.c`)
- Python host scripts (`detect_live.py`, `dashboard_live.py`)
- XDC constraints and Vivado project / Tcl sources

The report and presentation provide architecture diagrams, register maps, signal descriptions, and expected waveform behaviour, but those are not equivalent to the missing editable source files. No reconstructed implementation is presented as original project code.

## Verification status

The testbenches are preserved, but a complete simulation/build has not been run from this repository snapshot. See [docs/BUILD_AND_VALIDATION.md](docs/BUILD_AND_VALIDATION.md) and [rtl/RECONSTRUCTION_STATUS.md](rtl/RECONSTRUCTION_STATUS.md).

Performance figures in the specification are quoted from the project report and have not been independently reproduced here.
