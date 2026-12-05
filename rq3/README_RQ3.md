# RQ3 — Road closure thresholds and emergency access

**Question.** At what level of road closures does the transportation network fracture, cutting destinations off from fire stations?

## Results

In the Peachland–West Kelowna model, a single road closure can cut off access. Half of the destinations lose access at about 15% of roads closed under random closures and 12% under closures ranked by initial edge betweenness. The [write-up](report/RQ3_writeup.md) explains how these thresholds were measured and what they imply.

## How to run

Install the required packages in R once.

```r
install.packages(c("igraph", "dplyr", "ggplot2"))
```

From the repository root, run:

```sh
Rscript --vanilla rq3/q3_road_closures.R
```

From inside `rq3/`, run `Rscript --vanilla q3_road_closures.R`. The script reads the shared `nodes.csv`, `edges.csv`, `stations.csv` and `baseline_access.csv` from the repository root. It regenerates the result tables and figures below and prints a summary to the console.

## Outputs

| File | Contents |
| --- | --- |
| [Single closures](results/single_closure_results.csv) | Destinations isolated by each individual road closure |
| [Progressive closures](results/progressive_closure_results.csv) | Mean random and targeted isolation at each tested closure level |
| [Thresholds](results/closure_thresholds.csv) | First tested closure levels reaching 10%, 25% and 50% isolation |
| [Destination vulnerability](results/destination_vulnerability.csv) | Coordinates and count of single-road closures that isolate each destination |
| [Console output](results/console_output.txt) | Network checks, summary counts and selected results from the verification run |
| [Critical road segments](figures/critical_road_segments.png) | Ten segments ranked by their individual effect on access |
| [Progressive road closures](figures/progressive_road_closures.png) | Random and targeted isolation curves |
| [Destination vulnerability map](figures/destination_vulnerability_map.png) | Spatial distribution of vulnerability to individual closures |
