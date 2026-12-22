# RTL reconstruction status

## Supplied original RTL

- `monitor_axi_slave.v`
- `register_bank.v`
- `ro_cell.v`
- `ro_scan_ctrl.v`
- `ro_sensor.v`
- `sync_fifo.v`
- `trojan_ctrl.v`
- `trojan_toggle_bank.v`

## Missing original RTL referenced by the report

- `axi4_lite_slave.v` — controller AXI4-Lite slave, FIFO/register integration, and Trojan generate block.
- `trojan_bram_hammer.v` — T3 BRAM switching payload.
- `ht_detect_ip.v` — wrapper exposing controller and monitor AXI4-Lite interfaces.

The final presentation and report provide block diagrams, register maps, signal descriptions, and expected waveform behaviour. They do not contain the complete original HDL source for these missing modules.

Any future implementation added for these modules must be marked as reconstructed, reviewed against the supplied testbenches, and simulated before it is described as working. It must not be represented as the original source.
