# Golden-Free Hardware Trojan Detection

**Project:** Golden-Free Hardware Trojan Detection in an AXI4-Lite Memory Controller Using Ring-Oscillator Sensors and GMM.

This repository contains the Verilog RTL modules and simulation testbenches for the project, along with the project report and poster. The implementation studies golden-free detection of hardware Trojans using ring-oscillator sensor measurements and a Gaussian Mixture Model (GMM).

## Repository status

This is an initial source drop, not yet a fully reproducible end-to-end build. Some files referenced in the report have not yet been supplied and are intentionally not fabricated. See [docs/IMPLEMENTATION_STATUS.md](docs/IMPLEMENTATION_STATUS.md) for the source inventory and outstanding items.

## Structure

- `rtl/` — supplied Verilog RTL modules.
- `testbenches/` — supplied Verilog simulation testbenches.
- `docs/` — project report, poster, and implementation inventory.
- `firmware/` — reserved for ARM/Zynq firmware.
- `python/` — reserved for GMM training, live detection, and dashboard scripts.
- `constraints/` — reserved for XDC constraints.
- `vivado/` — reserved for Vivado block-design and build Tcl files.
- `results/` — reserved for reproducible measurements and plots.

## System described in the report

The report describes an AXI4-Lite memory-controller/FIFO design, four Trojan behaviours, eight ring-oscillator sensors, a scan controller and monitor AXI interface, Zynq-7020/PYNQ-Z2 integration, bare-metal ARM firmware, UART transfer to a host PC, and Python/scikit-learn GMM-based anomaly detection. Consult `docs/` for project-provided design details and reported evaluation results. Reported metrics have not been independently reproduced from this repository snapshot.

## Current limitations

- `axi4_lite_slave.v`, `trojan_bram_hammer.v`, and the top-level `ht_detect_ip` wrapper are referenced by the report but are not in the supplied RTL set.
- ARM firmware, Python host scripts, XDC constraints, Vivado project/block-design files, and build scripts are not yet included.
- Testbenches are included but have not yet been proven to compile or pass as a complete suite.

## Author

**Nikhil Kumar**

