# Roads Under Fire

**Evaluating Road Infrastructure Impacts on Emergency Vehicle Mobility During Wildfire Events in Western Canada**  
COSC 421 · University of British Columbia Okanagan

This project uses network science to examine emergency access during simulated wildfire-related road closures in **Peachland and West Kelowna, British Columbia**. We compare intersection importance, highway rerouting, progressive road failures and neighbourhood accessibility using a shared road network and R.

The repository contains the code, input data, result tables, maps and question-specific write-ups for all four analyses.

## Start here

| Analysis | Lead | Guide and findings | Results |
| --- | --- | --- | --- |
| **RQ1 — Critical intersections:** Which intersection closures cause the greatest disruption to fire-station access? | Reyhan Reginald | [Guide](RQ1/README.md) · [Write-up](RQ1/report/RQ1_writeup.md) · [Methods](RQ1/docs/methods.md) | [Key intersections](RQ1/report/key_intersections.csv) · [All 928 closure tests](RQ1/report/intersection_tests.csv) · [Map](RQ1/report/rq1_key_locations.png) |
| **RQ2 — Highway closures:** How do closures redistribute emergency and evacuation routes? | Anita Nambuuza | [Guide and methods](rq2/README_RQ2.md) | [Driving-time summary](rq2/results/rq2_summary.csv) · [Evacuation summary](rq2/results/rq2_evacuation_summary.csv) · [Figures](rq2/figures/) |
| **RQ3 — Network fragmentation:** How quickly do destinations lose fire-station access as roads close? | Daniel Rukundo | [Guide](rq3/README_RQ3.md) · [Write-up](rq3/report/RQ3_writeup.md) | [Closure thresholds](rq3/results/closure_thresholds.csv) · [Single-road tests](rq3/results/single_closure_results.csv) · [Figures](rq3/figures/) |
| **RQ4 — Neighbourhood access:** Which neighbourhoods have the longest baseline driving times and largest increases during closures? | Daniel Ogundare | [Guide](RQ4/README.md) · [Analysis report](RQ4/docs/analysis_report.md) | [Baseline times](RQ4/results/baseline_driving_times.csv) · [Closure comparisons](RQ4/results/all_closure_comparisons.csv) · [Figures](RQ4/images/) |

## Main findings

- **RQ1:** The highest-betweenness intersection, Hebert/Main/Paynter, disconnected no other destination points when removed. Gates/Glenrosa disconnected 71, while Princeton/Whinton disconnected 53. High centrality and high closure impact were different measures of importance.
- **RQ2:** Closing Highway 97 through Peachland disconnected 21 destinations. Mean estimated driving time among reachable destinations increased from 3.31 to 3.46 minutes, showing why averages should be read alongside access loss. Closing Highway 97 through West Kelowna redirected 1,324 modelled evacuation routes toward Westside Road.
- **RQ3:** Targeted closures reached 50% destination isolation after approximately 12% of roads were removed, compared with 15% for the mean of 30 random closure sequences. Across independent single-road tests, 57% of destinations lost access under at least one closure; this does not mean one closure isolated 57% at once.
- **RQ4:** Westside Road/Bear Creek Road had the longest baseline estimated driving time, at 9.50 minutes. Among neighbourhood access nodes that remained reachable, Trepanier and Hardy Falls experienced the largest increases, at 3.19 and 2.87 minutes.

These are modelled outcomes under the assumptions below, not observed emergency response times or evidence of real-world neighbourhood isolation.

## Reproduce the analyses

Download or clone the repository, then open a terminal in its root folder—the folder containing `nodes.csv` and `edges.csv`. Keep the folder names and capitalisation as shown.

Install the R packages once:

```r
install.packages(c("igraph", "jsonlite", "dplyr", "readr", "ggplot2", "ggrepel"))
```

Run the following commands from the repository root:

```sh
# RQ1: baseline, strata-road sensitivity test, then report outputs
Rscript --vanilla RQ1/analyse.R
Rscript --vanilla RQ1/analyse.R --include-strata
Rscript --vanilla RQ1/prepare_report.R

# RQ2: highway closures and route redistribution
Rscript --vanilla rq2/q2_highway_closures.R

# RQ3: individual and progressive road closures
Rscript --vanilla rq3/q3_road_closures.R

# RQ4: neighbourhood distances, driving times and closures
Rscript --vanilla -e 'source("RQ4/ProjectQ4.R")'
```

All required input data is included. RQ1 uses cached source files in `RQ1/raw/`; the other analyses read the shared CSV files at the repository root. RQ2–RQ4 can run independently. RQ1's three commands must run in the order shown.

Rerunning the scripts replaces their generated tables and figures. RQ1 also creates intermediate files in `RQ1/work/`, which is excluded from Git. For review after the submission deadline, run a downloaded copy and leave the submitted repository unchanged.

**RQ4 verification:** On 9 December 2026, the script and four input CSV files were checked against GitHub and rerun in a separate local folder. All seven generated CSV tables exactly matched the saved results. An independent shortest-distance calculation also matched all 24 supplied baseline distances to their recorded four-decimal precision. This verifies computational reproducibility with the supplied inputs, not the accuracy of real-world travel assumptions.

## Shared data and network

The baseline contains **2,545 nodes, 2,986 road segments, five fire stations and 1,687 destination points**. RQ4 uses 24 representative neighbourhood access nodes.

| File | Contents |
| --- | --- |
| [nodes.csv](nodes.csv) | Road-node `id`, longitude, latitude, municipality (`town`) and destination flag (`is_target`). Nodes include intersections, road ends and segment breaks. |
| [edges.csv](edges.csv) | Segment `id`, endpoint IDs (`from`, `to`), street name, road class and length `m` in metres. |
| [stations.csv](stations.csv) | Fire-station locations, address matches and connections to road segments. |
| [baseline_access.csv](baseline_access.csv) | Shortest baseline road distance from any station to each of the 1,687 destinations, in kilometres. |
| [neighbourhoods.csv](neighbourhoods.csv) | The 24 neighbourhood locations, representative road-access nodes and supplied baseline road distances used by RQ4. |
| [original-source-data.zip](original-source-data.zip) | Downloaded road and municipal-boundary data, road schema and five cached geocoder responses. These source files are also available in [RQ1/raw](RQ1/raw/). |

Read node and segment IDs as character strings. Join edges to nodes using `from`/`to` and `id`. Coordinates use EPSG:4326.

Roads are treated as two-way. RQ1 weights paths by distance. RQ2 and RQ4 calculate driving times using assumed speeds by road class. RQ2 retains the faster segment where parallel segments join the same node pair, leaving 2,964 edges. RQ3 uses connectivity and a fixed ranking of unweighted edge betweenness for targeted removals. These differences are described in each analysis guide.

For stations, `road_id` identifies the host segment and `fraction` gives the position along it from the `from` endpoint. Baseline station-to-endpoint distances are `fraction * m` and `(1 - fraction) * m`. Stations act as origins, not shortcuts between road endpoints. `offset_m` is the station-to-road offset and is excluded from baseline distances; the geocoder `score` measures address matching, not road accessibility.

## Sources and preparation

The road and municipal-boundary snapshot was downloaded on **4 November 2026**. The study window is longitude −119.81 to −119.515 and latitude 49.73 to 49.93. It includes connecting corridors outside municipal boundaries; it is not a study of the whole City of Kelowna.

- [BC Digital Road Atlas — Master Partially-Attributed Roads](https://catalogue.data.gov.bc.ca/dataset/digital-road-atlas-dra-master-partially-attributed-roads)
- [BC municipal boundaries](https://catalogue.data.gov.bc.ca/dataset/municipalities-legally-defined-administrative-areas-of-bc)
- [BC address geocoder](https://geocoder.api.gov.bc.ca/addresses.json)
- [West Kelowna fire-hall addresses](https://www.westkelownacity.ca/city-hall/contact-us/)
- [Updated Station 32 address](https://www.westkelownacity.ca/news/posts/new-fire-station-32-community-hall-and-park-improvements-officially-opened/)
- [Peachland community handbook](https://www.peachland.ca/sites/default/files/2026-02/2026%20Peachland%20Community%20Handbook%20for%20web.pdf)
- [West Kelowna neighbourhood GIS data](https://www.westkelownacity.ca/building-business-development/maps-and-gis/open-data/)
- [RDCO Peachland neighbourhood boundaries — layer 37](https://www.rdcogis.com/arcgis/rest/services/DataDownload/PCH_DataDownload/MapServer/37)

The raw road response contained 5,992 features. Preparation retained Road/Bridge features in the local, collector, arterial, highway, freeway, ramp, lane, yield and service classes, with both endpoints inside the study window. The largest connected component was retained, excluding 152 other vertices. Endpoint coordinates were rounded to eight decimal places to identify connections; crossing lines were not automatically joined. Strata roads were excluded from the baseline and added in the RQ1 sensitivity test.

For exact download settings and processing steps, see [RQ1 methods](RQ1/docs/methods.md) and [the preparation script](RQ1/analyse.R). Source datasets retain their original terms and attribution.

## Assumptions and limits

- The 1,687 destination points are equally weighted road locations, not households or population counts. Each RQ4 neighbourhood is represented by one access node.
- One-way and turning restrictions were not verified. Speeds are assumed, and driving-time estimates exclude congestion, dispatch, staffing and turn delays.
- Closures are simulated. The analyses do not reconstruct wildfire spread or exact historical closure boundaries.
- Route-use counts describe selected shortest paths, not measured vehicle volumes or road capacity.
- Excluded road classes and routes beyond the study window may offer alternatives. Disconnection in this graph does not prove that a community would be inaccessible in practice.

## Team

| Member | Student number | Main responsibility |
| --- | --- | --- |
| Anita Nambuuza | 32245417 | RQ2: highway closures and rerouting |
| Daniel Ogundare | 23632896 | RQ4: neighbourhood accessibility |
| Reyhan Reginald | 12117677 | Shared network preparation and RQ1 |
| Daniel Rukundo | 57046641 | RQ3: network fragmentation |

All members contributed to the related work, presentation and final report.
