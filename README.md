# Stroke EEG Network Recovery

MATLAB code repository accompanying the paper **“Contralesional Small-Worldness and Ipsilesional Motor Cortex Efficiency Predict Baseline Function and Recovery After Stroke”** by `...` .

## Repository contents

- `figures.m` — main script for generating the paper figures and correlation summaries.
- `paper_*.m`, `small_worldness.m`, and other `.m` files — helper functions for channel selection, connectivity graph processing, graph metrics, plotting, and figure export.

## Requirements

- MATLAB with Parallel Computing Toolbox (the small-worldness calculation uses `parfor`).
- The study data files, which are not included in this repository.

## Data setup

Place the required files under a local `data/` directory (this directory is excluded from version control):

```text
data/
├── Participant_Demographics.xlsx
├── graph_final_code.mat
└── plv-sig/
    └── high_beta/
        ├── sub1_High_Beta.mat
        ├── sub2_High_Beta.mat
        └── ...
```

The PLV files are loaded for the subject IDs and frequency band specified in `figures.m`. Each file is expected to contain a variable named `sub<id>_High_Beta`, with a nested field of the same name. The graph file is expected to contain a `graph` variable. Keep participant identifiers and field names consistent with the MATLAB scripts.

## Generate figures

From the repository root in MATLAB, run:

```matlab
figures
```

The script reads the demographic and graph data, computes or loads cached small-worldness values, reports correlation results in the MATLAB console, and saves figures as PNG and SVG files in `figures/`. The cache is written under `data/`; set `params.force_recompute` to `true` in `figures.m` to recompute it.

## Data availability

Participant-level EEG and clinical data are not distributed with this code. Obtain the required data through the study authors and follow the applicable institutional and data-use requirements before use.

## Citation

If you use this code, please cite the accompanying paper:

> ...

