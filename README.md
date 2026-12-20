# Instrumentation testing for MISO transfer function analysis

This MATLAB notebook compares how well single-input and multiple-input transfer function analysis recover the known contributions of mean arterial pressure (MAP) and end-tidal CO₂ (EtCO₂) to cerebral blood velocity (CBv). The participant recordings inform the input power spectra and coupling ranges. Fixed Peng/Payne physiological transfer functions define the generating pathways.

## Run the notebook

Open this repository in VS Code or Jupyter, select the **MATLAB kernel** for [main.ipynb](main.ipynb), and use the repository root as the MATLAB working folder. The notebook requires MATLAB and Signal Processing Toolbox. Run the cells in order.

### Participant workbooks

The lab data layout is `ieem_data/NC/`, with one `.xlsx` workbook per recording. Set `dataFolderName` and `cohortFolderName` in the setup cell if your folders have different names. Begin each filename with a unique recording ID followed by an underscore. Use a worksheet named `cleaned` or `Sheet1` and the column names below.

| Signal | Accepted column headers | Units |
| --- | --- | --- |
| Time | `Time` | Seconds, increasing within a recording |
| Mean arterial pressure | `MAP` | mmHg |
| End-tidal CO₂ | `CO2`, `ETCO2`, or `PETCO2` | mmHg |
| Mean cerebral blood velocity | `Vmean` | cm/s |

The notebook resamples the three signals to 4 Hz, removes their means, and expresses CBv as a percentage change from the participant's mean. The participant data remain local to the lab.

### Simulation and recovery

The notebook follows the study in five parts.

1. **Participant reference.** Estimate MAP, EtCO₂ and CBv power, and summarize MAP–EtCO₂ coherence and circular phase by frequency band.
2. **Transfer functions.** Compare empirical SISO and MISO responses, then derive the separate analytical targets from Peng's equations and Payne's parameters.
3. **Broadband synthesis and calibration.** Use the participant-median input spectra and Deodatis's staggered frequency grids to generate 2,048-second inputs. An input-only pilot interpolates the nominal coherence values expected to approach the measured targets. Four sweeps each vary coupling in one band at a time. The five-by-five grids use the observed quartiles and median, and identical prescribed settings share a condition.
4. **Recovery.** Generate CBv by filtering the two inputs through their analytical pathways and summing them. Score SISO and MISO on the same 300-second crop of each realization using 128-second Hann windows, 50% overlap and triangular spectral smoothing. Compare gain and circular phase at the same 44 Welch bins in 0.005–0.350 Hz. Reconstruct and score band-limited impulse responses on a shared lag grid. Compare 300, 600 and 1,024 s crops of those same realizations with 64, 128 and 256 s Welch windows. The shared reference also reports ordinary, partial and multiple output coherence.
5. **Results.** Inspect the condition heatmaps, frequency-resolved recovery, representative responses, and simulated and participant power spectra.

`trialsPerCondition` in Part III is saved at 3 for a quick run. Set it to the planned count of 800 for the production analysis. The complete sweep takes longer than a notebook check because each realization is scored under several Welch settings.

### Resume or extend a run

Leave `resumeRunName` empty to start a fresh timestamped folder under `output/`. To resume or increase the realization count, set `resumeRunName` to the existing folder name and rerun the notebook with the same study settings and seed. Set `trialsPerCondition` to the desired total per condition. The notebook reuses completed realizations and generates the additional trials with reproducible seeds. Checkpoints are written after each completed condition. For a change to the study settings or target model, start a fresh run.

### Find the results

| Folder within `output/<run name>/` | Contents |
| --- | --- |
| `01-participant-data/` | Participant figures and CSVs for study bands and input/output coherence |
| `02-transfer-function-targets/` | Analytical target figures and `analytical-targets.mat` with model parameters and band-limited target impulses |
| `03-single-recording-example/` | Coherence calibration and an example broadband power spectrum |
| `04-input-coherence-and-phase/` | Gain/phase heatmaps, frequency-resolved recovery, impulse comparisons, and power spectra |
| `05-welch-sensitivity/` | Recording-length and Welch-parameter comparisons |
| `simulation/` | Run settings, per-condition checkpoints, grid and condition CSVs, realized coupling, and recovery summaries |

Start with `simulation/band-recovery.csv` for the band error summaries, `simulation/realized-input-coupling.csv` for achieved coupling, and `simulation/recovery-summary.mat` for frequency-resolved recovery and figure data. `ConditionId` joins the condition, sweep grid, and result files. The checkpoints retain realization seeds and errors. Waveforms can be regenerated from those seeds and the saved settings.

## MATLAB packages

Add the repository's `src/` folder to the MATLAB path with `addpath(fullfile(pwd, "src"))`.

| Package | Role |
| --- | --- |
| [`tfa`](src/+tfa) | Welch spectra, SISO and two-input MISO estimates, coherences, circular summaries and impulse reconstruction |
| [`tfasim`](src/+tfasim) | Broadband input synthesis, analytical targets, calibration, experimental conditions, repeated simulation and recovery scoring |

For measured data, pass a matrix with aligned, uniformly sampled columns in MAP, EtCO₂ and CBv order. This example assumes that preprocessing and unit conversions have already been applied.

```matlab
addpath(fullfile(pwd, "src"));

fs = 4;
window = hann(128 * fs);
overlapSamples = numel(window) / 2;
smoothing = [0.25 0.50 0.25];
spectra = tfa.welchSpectra([map, co2, cbv], window, overlapSamples, fs, smoothing);
sisoMap = tfa.sisoResponse(spectra.mapCbv, spectra.mapPower, eps);
sisoCo2 = tfa.sisoResponse(spectra.co2Cbv, spectra.co2Power, eps);
miso = tfa.fitMiso(spectra, eps);
```

The columns of `miso` contain the MAP→CBv and EtCO₂→CBv complex responses at `spectra.frequencyHz`. The notebook shows how to configure and call `tfasim.deodatisInputs` and `tfasim.pengTransferFunction` for the simulation. The notebook calls the `tfasim` package for simulation calibration, execution and evaluation. The ordinary MATLAB source folder [`src/study/`](src/study) contains only study-specific plotting and result export functions. Its MATLAB files are tracked in Git alongside both packages. The notebook adds this folder and its plotting subfolders to the MATLAB path.
