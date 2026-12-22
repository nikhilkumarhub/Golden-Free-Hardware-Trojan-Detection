# CI regression results

Latest verified run: **RTL smoke tests #11** on commit `d7e663f7e0842344cf09b6a092ded78905ab8ecd`.

GitHub Actions result: **success**.

- 13 runnable testbench tops passed.
- 0 testbench compile/runtime failures.
- 2 test targets were explicitly skipped because their required source/fixtures are incomplete or absent.

## Passed test tops

- `tb_sync_fifo`
- `tb_sync_fifo_full`
- `tb_axi4_lite_slave`
- `tb_trojan`
- `tb_trojan_all`
- `tb_trojan_full`
- `tb_trojan_noforce`
- `tb_trojan_off`
- `tb_ro_monitor`
- `tb_cdc_protocol`
- `tb_system`
- `tb_gaps_trojan`
- `tb_gaps_monitor`

## Skipped targets

### `tb_axi4_lite_slave_full`

The supplied file is truncated during its final same-clock corner-case test and has no closing task/module blocks. It cannot be compiled as supplied. The testbench should be restored from the original source or completed and reviewed; do not count it as passed.

### `tb_live_replay`

This testbench requires four generated memory/record files:

- `live_n.mem`
- `live_stim.mem`
- `live_det.mem`
- `live_cmd.mem`

These files and the host-side conversion script were not supplied. The CI script skips this target when fixtures are absent so simulator `$readmemh` errors cannot be mistaken for a successful replay.

## Interpretation

The passing results are Icarus Verilog simulation results for the selected runnable testbench tops. They do not establish Vivado synthesis/implementation, physical ring-oscillator behaviour, PYNQ-Z2 board operation, timing closure, or reproducibility of the reported GMM metrics. Three RTL modules remain first-pass reconstructions and should be reviewed before hardware use.

## Workflow

The workflow runs on pushes and pull requests to `main`. See the [GitHub Actions page](https://github.com/nikhilkumarhub/Golden-Free-Hardware-Trojan-Detection/actions) for the run history.
