# Instrumentation testing for MISO transfer function analysis

This repository contains a MATLAB research notebook and two MATLAB packages. The notebook uses participant recordings to set the scale of its simulation, then compares how well single-input and multiple-input transfer function analysis recover the known contributions of mean arterial pressure (MAP) and end-tidal CO₂ to cerebral blood velocity (CBv).

Both paths use MATLAB and Signal Processing Toolbox and were tested with MATLAB R2025b.

## Run the research notebook

Open the repository folder in VS Code or Jupyter and select **MATLAB Kernel** for [main.ipynb](main.ipynb). Use the folder containing the notebook as the MATLAB working folder.

### Set your data folders

Store one workbook per recording, all in one cohort folder inside your data folder. Both folder names are yours to choose.

```text
project-root/
├── main.ipynb
└── study-recordings/
    └── control-cohort/
        ├── 001_recording.xlsx
        └── 002_recording.xlsx
```

Set the two names in the second code cell of §1 to match.

```matlab
dataFolderName = "study-recordings";
cohortFolderName = "control-cohort";
```

The defaults `ieem_data` and `NC` are the folders used for the lab study. Begin each filename with a unique recording ID followed by an underscore. Use a worksheet named `cleaned` or `Sheet1` with the columns below, or update the aliases in §2.

| Signal | Accepted column headers | Units |
| --- | --- | --- |
| Time | `Time` | Seconds, increasing within each recording |
| Mean arterial pressure | `MAP` | mmHg |
| End-tidal CO₂ | `CO2`, `ETCO2`, or `PETCO2` | mmHg |
| Mean cerebral blood velocity | `Vmean` | cm/s |

Run the cells in order. The default five realizations per coherence–phase condition give 600 simulated recordings. Set `trialsPerCondition` in §26 to change the run size. The notebook writes figures and results to a timestamped folder under `output/`. The lab workbooks and baseline verification files are local to the lab workspace. The saved figures and accompanying results text describe the original lab run.

### Find the results

Each run creates a timestamped folder under `output/». The numbered folders follow the notebook. Each has a `figures/» subfolder.

| Folder | Saved tables and MATLAB files |
| --- | --- |
| `01-participant-data/» | Band definitions, MAP–CO₂ input coupling, and participant output coherence with quartiles |
| `02-transfer-function-targets/» | `target.mat» with the fitted responses, model medians, and impulse responses |
| `03-single-recording-example/» | Figures from the synthetic example |
| `04-input-coherence-and-phase/» | `scores.csv» across all bands and `heatmap-summary.csv» for the shared VVLF line shown in Figure 17 |
| `05-window-length/» and `06-window-count/» | A `summary.csv» and `scores.csv» for each Welch sweep |
| `07-independent-cbv-variation/» | `summary.csv», `scores.csv», and the multiple-coherence calibration table |
| `simulation/» | Generated waveforms, `recording-index.csv», and `run-settings.mat» for all sweeps |

Start with `summary.csv» or `heatmap-summary.csv» to read the values behind a figure. Use `scores.csv» for individual errors and `FamilyID» to link a score to the recording index.


## Use the packages directly in MATLAB

Add the repository’s `src/` folder to your MATLAB path. From the repository root, run `addpath(fullfile(pwd, "src"))`. The packages work with arrays in MATLAB scripts and at the command line.

| Package | What it provides |
| --- | --- |
| [`tfa`](src/+tfa) | Welch spectra, SISO and two-input MISO transfer functions, input and output coherence, and impulse responses |
| [`tfasim`](src/+tfasim) | Synthetic inputs with shared components, generation of CBv from known transfer functions, and independent noise |

The example below uses `tfasim` to generate CBv, then uses `tfa` to estimate the two pathways. For measured data, start at the Welch step with aligned column vectors for MAP, CO₂ and CBv, sampled uniformly at `fs` Hz.

```matlab
addpath(fullfile(pwd, "src"))

rng(1)
fs = 4;
map = randn(1200, 1);
co2 = randn(1200, 1);
mapToCbv = @(f) 0.8 * ones(size(f));
co2ToCbv = @(f) 2.0 * ones(size(f));
[cbvDriven, cbvNoise] = tfasim.buildCbv(map, co2, mapToCbv, co2ToCbv, ...
    fs, 1:numel(map), 30);
cbv = cbvDriven + cbvNoise;

window = hann(128 * fs);
spectra = tfa.welchSpectra([map, co2, cbv], window, numel(window) / 2, fs, ...
    [0.25 0.50 0.25]);
sisoMap = tfa.sisoResponse(spectra.mapCbv, spectra.mapPower, eps);
miso = tfa.fitMiso(spectra, eps);
coherence = tfa.outputCoherences(spectra, eps, miso);
```

The columns of `miso` hold the MAP→CBv and CO₂→CBv responses at `spectra.frequencyHz`. Use `help tfa.fitMiso` or `help tfasim.buildCbv` for details. [`src/study/`](src/study) contains the research notebook’s sweep and plotting helpers.
