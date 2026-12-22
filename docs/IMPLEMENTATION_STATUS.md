# Implementation inventory and status

## Supplied RTL files

| File | Module |
|---|---|
| `rtl/monitor_axi_slave.v` | `monitor_axi_slave` |
| `rtl/register_bank.v` | `register_bank` |
| `rtl/ro_cell.v` | `ro_cell` |
| `rtl/ro_scan_ctrl.v` | `ro_scan_ctrl` |
| `rtl/ro_sensor.v` | `ro_sensor` |
| `rtl/sync_fifo.v` | `sync_fifo` |
| `rtl/trojan_ctrl.v` | `trojan_ctrl` |
| `rtl/trojan_toggle_bank.v` | `trojan_toggle_bank` |

## Supplied testbenches

- `testbenches/tb_axi4_lite_slave.v`
- `testbenches/tb_axi4_lite_slave_full.v`
- `testbenches/tb_cdc_protocol.v`
- `testbenches/tb_gaps.v`
- `testbenches/tb_live_replay.v`
- `testbenches/tb_ro_monitor.v`
- `testbenches/tb_sync_fifo.v`
- `testbenches/tb_sync_fifo_full.v`
- `testbenches/tb_system.v`
- `testbenches/tb_trojan.v`
- `testbenches/tb_trojan_all.v`
- `testbenches/tb_trojan_full.v`

Testbench variants are retained under normalized filenames. They have not yet been proven to compile or pass as a complete regression suite.

## Referenced by the project report but not supplied as source

- `axi4_lite_slave.v`
- `trojan_bram_hammer.v`
- Top-level `ht_detect_ip` RTL wrapper (expected filename may be `ht_detect_ip.v`)
- ARM/Zynq bare-metal firmware (`ps_collect.c`)
- Python host-side detection and dashboard scripts (`detect_live.py`, `dashboard_live.py`)
- XDC placement/timing constraints
- Vivado block-design/project sources and Tcl build scripts

## Validation still required

1. Confirm all module dependencies and compile the RTL with the intended simulator/tool version.
2. Run each intended testbench and record pass/fail logs.
3. Confirm which testbench variants should be canonical regression tests.
4. Add synthesis/implementation constraints and check timing/resource reports.
5. Add firmware and host scripts, then document the complete board-to-host data path.
6. Reproduce GMM training, threshold selection, false-alarm filtering, and evaluation metrics from versioned datasets/scripts.

## Evidence boundary

The project report and poster are project-provided documents. Their performance figures are reported project results; this source snapshot does not yet contain enough build files, firmware, host software, datasets, or logs to independently verify them.
