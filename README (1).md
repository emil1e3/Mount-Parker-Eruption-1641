# Mount Parker Eruption 1641

## Description
Research into the 1641 eruption of Mount Parker in the Philippines. Particular attention is paid to both local and large-scale climatic consequences. The study also examines the end of the Ming Dynasty and the mega-drought in China.

## Instructions
The data used for the R analysis and climate reconstruction were taken from the MODE-RA ensemble mean and from the Climatology III course. All sources are listed below.

## Authors
- Emilie Streilein
- Jil Meyer

## Directory Structure
```text
ParkerEruption/
├── Fig1_timeseries_JJA.pdf
├── Fig2_JJA_temp_maps_1640-1645.pdf
├── Fig3a_DJF_temp_maps.pdf
├── Fig3b_DJF_slp_maps.pdf
├── Fig4_JJA_prec_maps_1641-1645.pdf
├── Fig5_superposed_epoch.pdf
├── Fig6_forcings.pdf
└── Vulkan1641_Plots.R
```

## Other Files

### `Fig1_timeseries_JJA.pdf`

### `Fig2_JJA_temp_maps_1640-1645.pdf`

### `Fig3a_DJF_temp_maps.pdf`

### `Fig3b_DJF_slp_maps.pdf`

### `Fig4_JJA_prec_maps_1641-1645.pdf`

### `Fig5_superposed_epoch.pdf`

### `Fig6_forcings.pdf`

## Code
Scripts should be run in the following order:

1. **`Vulkan1641_Plots.R`**

   This script analyses the climatic response to the 1641 Mount Parker volcanic eruption in the Philippines. It uses ModE-RA climate reconstructions to calculate temperature, sea-level pressure and precipitation anomalies. The script generates time series, spatial anomaly maps, superposed epoch analyses and volcanic and solar forcing plots for the period surrounding the eruption.

## R Environment
**R version:** —

Packages with source *not recorded* have no version in an renv.lock; run `sessionInfo()` in the project to find them.

| Package | Version | Source |
| :------ | :------ | :----- |
| `maps` | — | not recorded |
| `ncdf4` | — | not recorded |

---
*README generated with READMEBuilder on 02 December 2026.*

