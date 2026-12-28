# PPP2PWV

GNSS precipitable water vapor retrieval using PRIDE PPP-AR and ERA5, with a separate ERA5 profile comparison.

**Status — static review only.** Both branches have station drivers. Prepare local station metadata and PRIDE outputs before matching. See [handoffs](docs/README.md) and [ERA5 inputs](matlab/era5/README_ERA5.md).

```mermaid
flowchart TD
  A[RINEX and PRIDE configuration] --> B[PPP batch]
  B --> C[PRIDE files and station manifest]
  C --> D[Hourly ZWD]
  E[ERA5 surface fields] -->|T2M| F[Temperature timetable]
  D --> G[GNSS PWV]
  F --> G
  H[ERA5 profiles and surface pressure] -->|Station sampling| I[Profile integration]
  I -->|Station CSV| J[Matched station hours]
  G --> J
  J --> K[Statistics and figures]
```

## Experiment stages

| Stage | Entry point | Output |
| --- | --- | --- |
| 1. PPP | [Bash driver](scripts/PPP/README.md) | PRIDE outputs |
| 2. Station retrieval | [Station driver](matlab/run_station_pwv.m) · [ZWD](matlab/troposphere/) · [conversion](matlab/retrieval/) | GNSS PWV by station, using ERA5 T2M |
| 3. Parallel reference series | [ERA5 driver](matlab/era5/run_era5_pwv.m) | Station CSVs and ERA5 summary |
| 4. Comparison | [Batch matching](matlab/validation/batch_compare_pwv.m) | Matched hours and station metrics |
| 5. Figures | [Plot driver](matlab/run_visualization.m) · [plot functions](matlab/visualization/) | Time series, scatter and bias/RMSE plots |

The station workflow uses PRIDE wet-delay fields directly. [Python ZTD conversion](src/pwv/ztd2pwv.py) is a separate path requiring supplied ZHD and conversion factor.

Keep observation files, local manifests, credentials and unpublished results outside version control.
