# RQ3 — Road closure thresholds and emergency access

**Peachland–West Kelowna**

**Research question.** At what level of road closures does the transportation network fracture, cutting destinations off from fire stations?

## Method

I built an undirected road network in R using the [shared project data](../../README.md) derived from the BC Digital Road Atlas. It contains 2,545 nodes and 2,986 road segments, with a mean degree of 2.35, 883 articulation points and 1,095 bridges. The intact network has one connected component, and all 1,687 destination points can be reached from the five fire stations.

I simulated closures by removing road segments and recording which destination points were in components with no active station. A station can access both endpoints of its host road while that road is open. Closing the host road makes the station unavailable in that scenario.

I tested every segment individually, then simulated cumulative closures in 30 random orders using seed 42 and in one order ranked by decreasing initial unweighted edge betweenness. Each run evaluated closures from 0% to 100% in roughly one-percentage-point increments. The random curve averages destination isolation across the 30 runs.

## Results

**A single closure can cut off emergency access.** Closing one segment represents 0.0335% of the network. Of the 2,986 segments tested, 896 (30.01%) individually isolated at least one destination. Closing segment 57178 isolated 71 points (4.21%), the largest single-closure loss. Segments 55754, 465651 and 465650 each isolated 64 points.

![Ten road segments ranked by the number of destinations isolated](../figures/critical_road_segments.png)

**Figure 1.** Destination points that lose access to all fire stations when each road segment is closed on its own.

**Half of the destinations lose access at about 12–15% of roads closed.** The table reports the first sampled closure level at which each strategy reaches the specified isolation threshold.

| Destinations isolated | Random closures, mean across runs | Targeted closures |
| --- | ---: | ---: |
| 10% | 4.99% | 7.00% |
| 25% | 9.01% | 9.01% |
| 50% | 15.00% | 11.99% |

At roughly 10% of roads closed, random closures isolated 32.11% of destinations on average and targeted closures isolated 43.03%. At roughly 20%, isolation rose to 72.27% and 82.93%, respectively. Both strategies exceeded 90% isolation at roughly 30% of roads closed.

![Destination isolation as random and targeted road closures accumulate](../figures/progressive_road_closures.png)

**Figure 2.** Isolation as road closures accumulate. The targeted curve uses a fixed ranking from the intact network.

**Single-road vulnerability varies across the study area.** A total of 962 destinations (57.02%) lost access under at least one individual closure, and 725 retained access in every single-closure scenario. The highest vulnerability score was 21, meaning that any one of 21 different segment closures could isolate the same destination.

![Map of destination points coloured by their single-road closure vulnerability](../figures/destination_vulnerability_map.png)

**Figure 3.** Grey points retained access in every single-road test. Redder points lost access in more separate single-road closure scenarios.

## Interpretation and limitations

The model shows that access can fail locally after one closure and that isolation grows quickly as closures accumulate. Targeted closures reached the 50% isolation threshold sooner, while random closures reached 10% sooner. Initial edge betweenness describes how often roads occur on shortest paths across the intact graph, which helps explain why its ranking does not consistently produce the most isolation from fire stations.

The network assumes two-way travel and measures reachability within the study boundary. The simulation omits travel times, traffic, turning restrictions, and wildfire spread. Closures in an actual fire can cluster geographically. The station-road rule simplifies how a blockage affects station departures. The reported thresholds depend on the sampled closure increments, and the random threshold summarizes an average across simulations. Destination counts represent equally weighted road points.

## Reproduction and handoff

The [RQ3 README](../README_RQ3.md) links the R script’s outputs and gives the run instructions. The [shared data guide](../../README.md) documents the source data and network boundaries.

**AI usage.** I ran the analysis in RStudio, checked the console outputs and generated the figures using the group’s data. ChatGPT assisted with development and troubleshooting of R code, analysis organization, interpretation, and report drafting and formatting.
