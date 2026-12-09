# Stroke EEG Network Recovery

MATLAB code accompanying the paper **“Contralesional Small-Worldness and Ipsilesional Motor Cortex Efficiency Predict Baseline Function and Recovery After Stroke”** by `...`.

## Repository contents

- `paper_compute_sensor_plv.m` — computes sensor-level PLV from raw EEG and writes files used by the figure pipeline.
- `figures.m` — generates the paper figures and reports correlation results.
- Other `.m` files — helper functions for channel selection, connectivity, graph measures, and plotting.

## Requirements

- MATLAB with Signal Processing Toolbox (`designfilt`, `filtfilt`, and `hilbert`).
- Parallel Computing Toolbox for `parfor` in the small-worldness calculation.
- The required EEG and clinical data files. Participant data are not included in this repository.

## Data layout

Run scripts from the repository root. They use paths relative to `./data`.

```text
data/
├── Participant_Demographics.xlsx
├── graph_final_code.mat
├── sub01/sub01.mat                 # raw EEG input (one folder/file per subject)
├── ...
└── plv-sig/high_beta/
    ├── sub1_High_Beta.mat
    └── ...
```

The raw EEG files must contain a variable named `data`. The demographics workbook is read by `read_demographic_data.m`. The graph file must contain a `graph` variable used for the precomputed graph features. The `data/` directory is excluded from version control.

## Compute sensor PLV

Run in MATLAB from the repository root:

```matlab
paper_compute_sensor_plv
```

The script processes subjects 1–27 from `./data/sub01/sub01.mat` through `./data/sub27/sub27.mat`. It saves per-subject `plv_sub` results under each subject folder, and writes each subject's 65-channel, 25–30 Hz PLV matrix to `./data/plv-sig/high_beta/sub<id>_High_Beta.mat`. These files use the nested variable/field structure expected by `figures.m`. Alpha (8–12 Hz) and gamma (35–45 Hz) PLV results are also saved in the per-subject `plv_sub` files.

## Generate figures

After the input files are in place, run:

```matlab
figures
```

This reads `Participant_Demographics.xlsx`, the precomputed `graph_final_code.mat`, and high-beta PLV files. It computes or loads cached small-worldness values, reports correlations in the MATLAB console, and saves PNG and SVG figures under `./figures/`. Set `params.force_recompute` to `true` in `figures.m` to recalculate the small-worldness cache.

`paper_compute_sensor_plv.m` creates the high-beta PLV files used for small-worldness analysis. The global-efficiency measures used by `figures.m` come from `graph_final_code.mat`, which this script does not rebuild.

## Citation

If you use this code, please cite the paper:

> ...
