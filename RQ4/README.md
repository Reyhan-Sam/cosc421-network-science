
# Research Question 4 \- Fire Station Accessibility

**Question:** Which neighbourhoods have the longest estimated driving times from fire stations under normal conditions, and which experience the greatest increases during wildfire-related road closures?

This research investigates fire-station accessibility across 24 neighbourhoods in Peachland and West Kelowna using network science.

## How to Run

Install the required packages once from an R console:

```r
install.packages(c("igraph", "ggplot2", "ggrepel"), repos = "https://cloud.r-project.org")
```

Set your working directory to the **repository root**, `cosc421-network-science/`. This is the folder containing `nodes.csv`, `edges.csv`, `stations.csv`, and `neighbourhoods.csv`, alongside the `RQ4/` folder.

From an R console in that directory, run:

```r
source("RQ4/ProjectQ4.R")
```

Or, from a terminal in the repository root, run:

```sh
Rscript --vanilla -e 'source("RQ4/ProjectQ4.R")'
```

The script creates the output directories if needed, saves all 14 report figures in `RQ4/images/`, and writes numerical results to `RQ4/results/`. Rerunning it overwrites these generated files. The input CSV files are not modified.

Open [the analysis report](docs/analysis_report.md) in Markdown preview to view the regenerated figures. Its written results are not automatically updated when inputs change; compare them with the exported tables after rerunning the analysis.

## Structure

```
RQ4/
├── README.md
├── ProjectQ4.R
├── images/
│   └── 14 generated report figures
├── results/
│   └── CSV result tables
└── docs/
    └── analysis_report.md
```

## Additional Files

| File or Folder | What it contains |
| :---- | :---- |
| ProjectQ4.R | Main R script that contains the road networks, driving-time calculate, wildfire closure simulations and visualizations |
| images/ | List of road network maps, accessibility rankings, closure-impact charts, and comparison heatmap |
| results/ | Generated baseline and closure results |
| docs/ | Detailed report and results |

`neighbourhoods.csv` is a required input for this research question and belongs in the repository root with the other input CSV files.

## Numerical Results

| Generated file in `results/` | Contents |
| --- | --- |
| `baseline_distances.csv` | Neighbourhood road distances from `neighbourhoods.csv`, sorted from longest to shortest; these distances are supplied inputs, not recalculated by this script |
| `baseline_driving_times.csv` | Calculated baseline driving times in minutes, sorted from longest to shortest |
| `peachland_closure.csv` | Baseline time, closure time, increase, and reachability under the Peachland closure |
| `west_kelowna_closure.csv` | The same measures under the West Kelowna closure |
| `highway97c_closure.csv` | The same measures under the Highway 97C closure |
| `combined_highways_closure.csv` | The same measures under the combined highway closures |
| `all_closure_comparisons.csv` | All four closure comparisons, identified by the `Scenario` column |

Times and time increases are in minutes. `Inf` indicates that no route exists to the access node under that scenario; the corresponding `status` is `Disconnected`. Numerical values are exported before the two-decimal rounding used in figure labels.

## Visualizations  
The images/ folder contains the following main figures:

| Image | Description |
| :---- | :---- |
| road\_network.png | Road network |
| labelled\_road\_network.png | Road network, fire stations, neighbourhood locations, and access nodes |
| normal\_condition\_neighbourhoods.png | Map of baseline road-distance accessibility |
| baseline\_neighbourhood\_accessibility.png | Ranking of shortest road distances under normal conditions |
| timed\_neighbourhood\_accessibility.png | Ranking of estimated baseline driving times |
| peachland.png | Effects of the Highway 97 Peachland closure |
| west\_kelowna.png | Effects of the Highway 97 West Kelowna closure |
| hwy97c.png | Neighbourhood connectivity under the Highway 97C closure |
| hwy\_combined.png | Effects of the combined Highway 97 and 97C closure |
| neighbourhood\_closure\_heatmap.png | Driving-time changes and disconnected access nodes across all four scenarios |
| peachland\_final\_times.png | Total driving-time ranking under the Peachland closure |
| west\_kelowna\_final\_times.png | Total driving-time ranking under the West Kelowna closure |
| hwy97c\_final\_times.png | Total driving-time ranking under the Highway 97C closure |
| combined\_final\_times.png | Total driving-time ranking under the combined highway closures |

## Closure Scenarios  
The analysis examines four simulated road-closure scenarios:

- Highway 97 through Peachland  
- Highway 97 through West Kelowna  
- Highway 97C  
- Combined Highway 97 and 97C closure

## Notes  
All driving times are modelled estimates based on assumed road-class speeds. The closure scenarios are simulations, not necessarily documented historical road closures. Each neighbourhood is represented by one selected road-access node.

The original shared datasets are not modified by the analysis.  
