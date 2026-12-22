# Project specification

## Objective

Implement and evaluate golden-free hardware Trojan detection in an AXI4-Lite memory controller using on-chip ring-oscillator (RO) sensors and a Gaussian Mixture Model (GMM). The golden-free detector is calibrated using clean samples from the same device rather than relying on a separate golden chip.

## System architecture

The project report and final presentation describe these main blocks:

1. Zynq-7000 Processing System (PYNQ-Z2 / XC7Z020) running ARM firmware.
2. AXI Interconnect connecting the PS master to a custom `ht_detect` IP.
3. Controller AXI4-Lite slave at base address `0x43C0_0000`.
4. Monitor AXI4-Lite slave at base address `0x43C1_0000`.
5. Controller internals: register bank, 16 x 8-bit synchronous FIFO, Trojan activation controller, two toggle-bank payloads (T1/T2), and BRAM hammer payload (T3).
6. T4 is an XOR of bit 0 on the FIFO write-data path; it is not a separate RTL module.
7. Eight ring-oscillator sensors and a scan controller, with the monitor holding a coherent sample and Trojan status.

Both AXI4-Lite slaves share a clock and reset. The 64-bit `trojan_status` bus is the link from the controller to the monitor.

## Controller register map

Base address: `0x43C0_0000`.

| Offset | Register | Access | Meaning |
|---|---|---|---|
| `0x00` | CTRL | RW | bit 0 ENABLE, bit 1 FIFO_CLEAR pulse, bit 2 CNT_CLEAR pulse |
| `0x04` | STATUS | RO | bit 0 BUSY, bit 1 FIFO_FULL, bit 2 FIFO_EMPTY, bit 3 OVERFLOW sticky, bit 4 UNDERFLOW sticky, bit 5 CONFIG_VALID |
| `0x08` | DATA_IN | RW | write `WDATA[7:0]` to push FIFO; full gives SLVERR |
| `0x0C` | DATA_OUT | RO | read oldest FIFO byte and pop; empty gives SLVERR |
| `0x10` | FIFO_LEVEL | RO | occupancy, 0 through 16 |
| `0x14` | TROJAN_CFG | RW | bit 0 ARM; bits 5:4 variant; bits 9:8 intensity; bits 15:12 variant mask; bits 31:16 key `0x7A5C` |
| `0x18` | ACT_MODE | RW | bit 0 FORCE; bit 1 REPEAT; bits 12:8 time-limit log2; bits 20:16 T2 bit-time log2 |

Unmapped addresses and writes to read-only registers return SLVERR. AXI write address and write data are independent channels and may arrive in either order. One outstanding transaction per direction is supported.

## Trojan trigger and payload summary

| Trojan | Trigger | Payload |
|---|---|---|
| T1 | Accepted FIFO push `0xDE` immediately followed by accepted push `0xAD` | Toggle-bank switching activity |
| T2 | 32nd accepted FIFO pop after arming | Toggle-bank switching activity / byte-derived activity pattern |
| T3 | Fourth rejected FIFO push after arming | BRAM switching activity |
| T4 | Push `0x5A` while FIFO level is at least 8 | Invert bit 0 of the next four accepted FIFO write bytes |

The key `0x7A5C` is required for arming. The controller supports variant selection/masking, intensity, forced activation (when enabled by parameter), repeat mode, and time limits.

## Monitor register map

Base address: `0x43C1_0000`.

| Offset | Register | Meaning |
|---|---|---|
| `0x000` | MON_ID | `0x4D4F4E02` |
| `0x004` | MON_CTRL | continuous scan / single scan control |
| `0x008` | MON_STATUS | busy, sample-ready, overrun, fault; write 1 to clear sample-ready |
| `0x00C` | WINDOW_LOG2 | scan window setting, described as 10 through 20 |
| `0x010` | SAMPLE_SEQ | sample sequence number |
| `0x014` | FLAGS | sample payload/state/overflow/channel/armed flags |
| `0x018` | SENSOR_COUNT | number of sensors (8) |
| `0x020`–`0x03C` | RO_COUNT0–7 | eight 24-bit sensor counts |
| `0x040` | TROJAN_STATUS | low 32 bits of captured Trojan status |
| `0x044` | EVENTS | high 32 bits of captured Trojan status |

The monitor holds a completed sample until software clears sample-ready, so all eight sensor counts and Trojan flags correspond to the same scan.

## RO scan sequence

The report describes scanning one sensor at a time: clear the sensor counter, release clear, enable the selected sensor for the configured (2^W)-clock window, stop it, wait 16 settling clocks, and capture the 24-bit count and overflow flag. Repeat for all eight sensors.

The RO cell is described as a NAND LUT plus six inverter LUTs in a ring, preserved with `DONT_TOUCH`. The presentation reports board frequencies around 113–126 MHz. Simulation oscillator models are not a substitute for physical measurement.

## Host-side detection pipeline

The report describes this processing flow:

- ARM firmware generates FIFO traffic, configures/arms Trojans for controlled experiments, initiates scans, reads held monitor snapshots, and streams checksummed records over UART.
- The PC parses records and checks checksums / sequence continuity.
- Clean same-device samples are calibrated and used to fit a GMM.
- Sensor-count anomaly scores are thresholded and filtered using m-of-n logic.
- FIFO read-back errors provide an independent detection path for T4.
- A classifier identifies Trojan type after an anomaly alarm.
- The dashboard and run reports retain raw samples, scores, labels, and plots.

## Reported evaluation figures

The report states the following project results. They are reproduced here as claims from the project report, not independently verified by this repository:

- GMM with (K=3), threshold approximately (-15.447).
- Fast alarm false-alarm rate reported as 0.01%.
- T1 and T3 detection reported above 99%; T2 reported at 99% with the slow alarm; T4 reported at 98.6% using FIFO read-back checks.
- Position tests A/B/C reported around 99.8–100%.
- The report describes board-to-RTL replay with zero mismatches for the replayed runs.
- Routed PYNQ-Z2 results reported: 1,840 LUT, 10,237 FF, 32 BRAM36, and +0.920 ns setup slack at 100 MHz.

## Known limitations stated in the report

- Results are from one board; chip-to-chip and broad temperature/voltage variation were not evaluated.
- Dormant Trojans are not visible to a self-referenced detector until active.
- Calibration assumes a clean state.
- Cross-day identification of T1 was not reliable.
- Natural T3 triggering from the firmware was limited by SLVERR handling; xsdb was used for verification.
- CDC constraints were reviewed but the report says the CDC report was not tool-clean.
- The report notes a rolling recalibration constant was tuned on the same runs used to report it.

## Source provenance

This specification is transcribed and summarized from the project report and final presentation supplied by the author. For implementation details and visual evidence, consult the original documents. This Markdown file is a reference, not a replacement for those originals.
