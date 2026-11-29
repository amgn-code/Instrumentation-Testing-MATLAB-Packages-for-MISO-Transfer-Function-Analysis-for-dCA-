# Instrumentation testing for MISO transfer function analysis

The MATLAB notebook compares single-input and multiple-input transfer function analysis of cerebral blood velocity using mean arterial pressure and end-tidal CO₂. It uses participant recordings to set the scale of the simulated inputs and then tests how well each method recovers known responses as the input coupling, Welch settings, and independent CBv variation change.

## Requirements

- MATLAB and Signal Processing Toolbox. The notebook was verified with MATLAB R2025b.
- A MATLAB kernel for Jupyter to run the notebook in VS Code or Jupyter.

## Run with your own data

1. Open the folder containing [main.ipynb](main.ipynb) as the MATLAB working folder.
2. Create `ieem_data/NC/` and add an `.xlsx` workbook for each recording. Begin each filename with a unique recording ID followed by an underscore, for example `001_recording.xlsx`. Use a worksheet named `cleaned` or `Sheet1`.
3. Match the data columns below, or update the aliases in §2 of the notebook.
4. Select **MATLAB Kernel** and run the cells in order. The default five realizations per coherence–phase condition give 600 simulated recordings. Change `trialsPerCondition` in §26 to increase the run size.

| Signal | Accepted column headers | Units |
| --- | --- | --- |
| Time | `Time` | Seconds, increasing within each recording |
| Mean arterial pressure | `MAP` | mmHg |
| End-tidal CO₂ | `CO2`, `ETCO2`, or `PETCO2` | mmHg |
| Mean cerebral blood velocity | `Vmean` | cm/s |

Each run writes figures and results to a timestamped folder under `output/`. The lab workbooks and baseline verification files are local to the lab workspace. The notebook includes the saved figures from the example run.
