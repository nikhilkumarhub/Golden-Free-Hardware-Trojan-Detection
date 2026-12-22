# RTL architecture and waveform reference

Source: `EL_Final_Phase_PPT.pptx`, supplied by the project team. Slide numbers below refer to that presentation.

> Important: the presentation contains RTL/block-design screenshots and waveform screenshots, not the editable Verilog source or native Vivado waveform database files. These figures are design and verification references; they cannot replace missing RTL modules.

## RTL architecture references

### Slide 14 — top-level and controller architecture

The top-level design is identified as `ht_detect_ip`. It connects two AXI4-Lite interfaces:

- `axi4_lite_slave`: controller interface.
- `monitor_axi_slave`: sensor-monitor interface.

The controller diagram shows:

- `register_bank`
- `sync_fifo`
- `trojan_ctrl`
- T1 and T2 `trojan_toggle_bank` instances
- T3 `trojan_bram_hammer`
- A 64-bit `trojan_status` connection from the controller to the monitor.

The presentation notes that T4 is implemented in the controller's FIFO write-data path rather than as a separate module.

### Slide 15 — ring-oscillator monitor

The monitor contains a scan controller and eight `ro_sensor` instances. Each sensor contains an RO cell implemented as a NAND LUT and six inverter LUTs in a loop. The scan controller selects sensors and captures their counts.

The presentation describes a 2^16-clock measurement window and 24-bit count values.

## Waveform references

### Slide 18 — AXI4-Lite write/read

The waveform demonstrates a write of `0xA5` to register address `0x08`, followed by a read from address `0x0C` returning `0xA5`. AXI transfers occur when VALID and READY are both asserted on a clock edge.

### Slide 19 — synchronous FIFO

The waveform demonstrates:

- FIFO writes and ordered reads (examples: `A1`, `B2`, `C3`, `D4`).
- Filling the 16-entry FIFO.
- The `full` flag asserting.
- An additional write (`0xEE`) being rejected when full.

### Slide 21 — Trojan state waveform

The testbench sequence shows natural activation of T1, T2, T3 and T4, followed by a forced-all-Trojans phase. The state signals shown are `t1_state` through `t4_state`, with payload and armed indicators.

### Slide 22 — T4 data corruption

The presentation shows a write of `0x5A` when FIFO level is at least 8, triggering T4. The next four bytes have bit 0 inverted:

| Written | Read back |
|---|---|
| `0x20` | `0x21` |
| `0x21` | `0x20` |
| `0x22` | `0x23` |
| `0x23` | `0x22` |

## What this presentation does and does not provide

It provides visual evidence of the intended hierarchy, signal relationships, and expected simulation behaviour. It does not provide the underlying RTL text for `axi4_lite_slave`, `trojan_bram_hammer`, or `ht_detect_ip`, nor the original `.wdb` waveform database or complete Vivado project.

To reproduce the design, the missing HDL and project sources must still be supplied or recreated and validated against these references. Any recreated module must be labelled as reconstructed rather than original project source.
