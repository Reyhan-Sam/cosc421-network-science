# RQ1: Critical intersections and emergency access

Reyhan Reginald — Peachland and West Kelowna

This part of the project looks at which intersections matter most for access from fire stations. I ranked intersections by betweenness, then closed them one at a time in the model to see which destinations could still be reached.

## Results

Start with the [write-up](report/RQ1_writeup.md) for the findings and limitations. The [map](report/rq1_key_locations.png) shows the main locations.

- [Key intersections](report/key_intersections.csv): a short comparison for each community.
- [All intersection results](report/intersection_tests.csv): betweenness scores and closure results for all 928 intersections tested.
- [Methods and sources](docs/methods.md): where the data came from and how the network was built.

Hebert/Main/Paynter had the highest betweenness, but closing Gates/Glenrosa cut off the most destination points in the model (71). Princeton/Whinton had the largest loss in Peachland (53).

The model treats roads as two-way and measures distance, not travel time. Destination points are locations on roads, not population counts. One-way restrictions, turning rules and alternative routes outside the selected network still need checking.

## Files

| File or folder | What it contains |
| --- | --- |
| `analyse.R` | Builds the network, calculates betweenness and tests closures |
| `prepare_report.R` | Checks the results and creates the write-up, tables and map |
| `raw/` | Original road, boundary and fire-station data needed to run the scripts |
| `report/` | Write-up, map and results tables |
| `docs/` | Detailed methods and data sources |

## Running the analysis

Install these packages in R once:

```r
install.packages(c("igraph", "jsonlite"))
```

Then run these commands in a terminal from the folder containing `RQ1`:

```sh
Rscript --vanilla RQ1/analyse.R
Rscript --vanilla RQ1/analyse.R --include-strata
Rscript --vanilla RQ1/prepare_report.R
```

The first command runs the main analysis. The second repeats it with strata roads included to check whether the rankings change. The third checks both runs and creates the report files. If you are already inside the `RQ1` folder, leave `RQ1/` out of each command.

All source data is included, so no new downloads are needed. The scripts save working files in `work/`, which is excluded from Git. Run all three commands after downloading the repository. You can delete `work/` afterward; the scripts will recreate it next time.

## Making changes

To change the analysis, edit `analyse.R`. To change the report text and keep those changes when rerunning, edit the text in `prepare_report.R`. Running that script replaces the files in `report/`, including the write-up.

The data was downloaded on 4 November 2026. Both analyses were checked again on 4 December 2026 using the same data.
