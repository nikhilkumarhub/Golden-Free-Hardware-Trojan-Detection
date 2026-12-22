# Golden-Free Hardware Trojan Detection

**Project:** Golden-Free Hardware Trojan Detection in an AXI4-Lite Memory Controller Using Ring-Oscillator Sensors and GMM.

This repository contains the supplied Verilog RTL modules and simulation testbenches for the project. The design studies golden-free hardware Trojan detection using ring-oscillator sensor measurements and a Gaussian Mixture Model (GMM).

## Repository structure

- `rtl/` — supplied Verilog design modules.
- `testbenches/` — supplied simulation testbenches.
- `docs/` — implementation inventory and project documentation.
- `firmware/` — reserved for ARM/Zynq firmware.
- `python/` — reserved for GMM training, live detection, and dashboard scripts.
- `constraints/` — reserved for XDC constraints.
- `vivado/` — reserved for Vivado project, block-design, and Tcl build files.
- `results/` — reserved for reproducible measurements and plots.

## Project overview

The project report describes an AXI4-Lite memory-controller/FIFO design, four Trojan behaviours, eight ring-oscillator sensors, a scan controller and monitor AXI interface, Zynq-7020/PYNQ-Z2 integration, bare-metal ARM firmware, UART transfer to a host PC, and Python/scikit-learn GMM-based anomaly detection.

## Current limitations

This repository is an initial source drop, not yet a reproducible end-to-end build. The following files are referenced by the report but are not in the supplied source set:

- `axi4_lite_slave.v`
- `trojan_bram_hammer.v`
- Top-level `ht_detect_ip` wrapper
- ARM firmware and Python host scripts
- XDC constraints and Vivado project/build sources

The testbenches are included but have not yet been independently compiled or run as a complete regression suite. See [docs/IMPLEMENTATION_STATUS.md](docs/IMPLEMENTATION_STATUS.md) for the detailed inventory.

## Author

**Nikhil Kumar**
