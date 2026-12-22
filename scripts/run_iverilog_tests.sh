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

PASS_COUNT=0
FAIL_COUNT=0
FAILURES=()

run_test() {
  local top="$1"
  local tb="$2"
  echo
  echo "============================================================"
  echo "TEST: $top ($tb)"
  echo "============================================================"
  if iverilog -g2012 -Wall -s "$top" -o "$BUILD_DIR/$top.vvp" "${RTL[@]}" "$ROOT/testbenches/$tb"; then
    if vvp "$BUILD_DIR/$top.vvp"; then
      echo "RESULT: PASS — $top"
      PASS_COUNT=$((PASS_COUNT + 1))
    else
      echo "RESULT: FAIL at runtime — $top"
      FAIL_COUNT=$((FAIL_COUNT + 1))
      FAILURES+=("$top: runtime failure")
    fi
  else
    echo "RESULT: FAIL at compile — $top"
    FAIL_COUNT=$((FAIL_COUNT + 1))
    FAILURES+=("$top: compile failure")
  fi
}

# FIFO and AXI
run_test tb_sync_fifo tb_sync_fifo.v
run_test tb_sync_fifo_full tb_sync_fifo_full.v
run_test tb_axi4_lite_slave tb_axi4_lite_slave.v
run_test tb_axi4_lite_slave_full tb_axi4_lite_slave_full.v

# Trojan controller and payloads
run_test tb_trojan tb_trojan.v
run_test tb_trojan_all tb_trojan_all.v
run_test tb_trojan_full tb_trojan_full.v
run_test tb_trojan_noforce tb_trojan_full.v
run_test tb_trojan_off tb_trojan_full.v

# Ring-oscillator monitor and CDC
run_test tb_ro_monitor tb_ro_monitor.v
run_test tb_cdc_protocol tb_cdc_protocol.v

# Integration, replay and timing/gap scenarios
run_test tb_system tb_system.v
run_test tb_live_replay tb_live_replay.v
run_test tb_gaps_trojan tb_gaps.v
run_test tb_gaps_monitor tb_gaps.v

echo
echo "============================================================"
echo "SUMMARY: $PASS_COUNT passed; $FAIL_COUNT failed"
echo "============================================================"
if (( FAIL_COUNT > 0 )); then
  printf 'Failures:\n'
  printf ' - %s\n' "${FAILURES[@]}"
  exit 1
fi
echo "All supplied testbench tops passed."
