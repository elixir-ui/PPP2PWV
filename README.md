# PPP2PWV

GNSS precipitable water vapor retrieval using PRIDE PPP-AR and ERA5, with a separate ERA5 profile comparison.

**Status — partial workflow.** The repository contains the PPP driver, hourly ZWD extraction, retrieval algorithms, station comparison and plots. Two ERA5 interfaces are missing. See the [experiment handoffs and limitations](docs/README.md).

```mermaid
flowchart TD
  A[RINEX and PRIDE configuration] --> B[PPP batch]
  B --> C[PRIDE files and station manifest]
  C --> D[Hourly ZWD]
  E[ERA5 surface fields] -. station T2M needed .-> F[Temperature timetable]
  D --> G[GNSS PWV]
  F --> G
  H[ERA5 profiles and surface pressure] -. station sampling needed .-> I[Profile integration]
  I -. station CSV export needed .-> J[Matched station hours]
  G --> J
  J --> K[Statistics and figures]
```

## Experiment stages

| Stage | Entry point | Output |
| --- | --- | --- |
| 1. PPP | [Bash driver](scripts/PPP/README.md) | PRIDE outputs |
| 2. Station retrieval | [Station driver](matlab/run_station_pwv.m) · [ZWD](matlab/troposphere/) · [conversion](matlab/retrieval/) | GNSS PWV by station, requires station T2M |
| 3. Parallel reference series | [ERA5 integration](matlab/era5/calculate_era5_pwv.m) | In-memory station timetable |
| 4. Comparison | [Batch matching](matlab/validation/batch_compare_pwv.m) | Matched hours and station metrics |
| 5. Figures | [Plot driver](matlab/run_visualization.m) · [plot functions](matlab/visualization/) | Time series, scatter and bias/RMSE plots |

The station workflow uses PRIDE wet-delay fields directly. [Python ZTD conversion](src/pwv/ztd2pwv.py) is a separate path requiring supplied ZHD and conversion factor.

Keep observation files, local manifests, credentials and unpublished results outside version control.
