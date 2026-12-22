#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD_DIR="${BUILD_DIR:-$ROOT/build/iverilog}"
mkdir -p "$BUILD_DIR"

RTL=(
  "$ROOT/rtl/register_bank.v"
  "$ROOT/rtl/sync_fifo.v"
  "$ROOT/rtl/trojan_ctrl.v"
  "$ROOT/rtl/trojan_toggle_bank.v"
  "$ROOT/rtl/trojan_bram_hammer.v"
  "$ROOT/rtl/ro_cell.v"
  "$ROOT/rtl/ro_sensor.v"
  "$ROOT/rtl/ro_scan_ctrl.v"
  "$ROOT/rtl/monitor_axi_slave.v"
  "$ROOT/rtl/axi4_lite_slave.v"
  "$ROOT/rtl/ht_detect_ip.v"
)

run_test() {
  local top="$1"
  local tb="$2"
  echo "==> Compiling $top"
  iverilog -g2012 -Wall -s "$top" -o "$BUILD_DIR/$top.vvp" "${RTL[@]}" "$ROOT/testbenches/$tb"
  echo "==> Running $top"
  vvp "$BUILD_DIR/$top.vvp"
}

run_test tb_sync_fifo tb_sync_fifo.v
run_test tb_ro_monitor tb_ro_monitor.v
run_test tb_cdc_protocol tb_cdc_protocol.v
run_test tb_trojan tb_trojan.v
run_test tb_trojan_all tb_trojan_all.v

echo "Selected Icarus Verilog tests completed."
