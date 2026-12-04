# RQ1 — Critical intersections and emergency access

**Reyhan Reginald | Peachland–West Kelowna | Draft for group integration**

**Research question:** Where are the most critical intersections that, if compromised by fire, would cause the greatest disruption to emergency vehicle access?

## Method

I used R to build a road network from the BC Digital Road Atlas. The network contained 2,545 nodes and 2,986 road segments. Nodes represent intersections, road ends and segment breaks; edges represent road segments weighted by length in metres. Roads were treated as two-way. The average number of distinct neighbours was 2.33, and the maximum was four, shared by 198 nodes. This average describes local connectivity; it does not by itself establish whether emergency access is adequate.

I calculated normalized, distance-weighted node betweenness across the full network and ranked 928 intersections within Peachland and West Kelowna with at least three neighbours. Betweenness measures how often a node lies on shortest routes between other nodes; it is not a traffic count. I then removed each intersection and all its connecting road segments separately, and checked whether any of five fire stations could still reach 1,687 local-road destination points. The removed point itself was excluded from the loss count.

## Results

The table compares two types of important intersections in each community: those on the most shortest routes, and those whose closure cut off the most destination points from fire stations.

| Community | Measure | Intersection | Betweenness | Destination points cut off |
|---|---|---|---:|---:|
| West Kelowna | Highest betweenness | Hebert Rd / Main St / Paynter Rd | 0.4034 | 0 |
| West Kelowna | Greatest modelled access loss | Gates Rd / Glenrosa Rd | 0.0804 | 71 |
| Peachland | Highest betweenness | Hwy 97 / Hwy 97 Onramp | 0.2604 | 0 |
| Peachland | Greatest modelled access loss | Princeton Ave / Whinton Cres | 0.0438 | 53 |

Hebert Road / Main Street / Paynter Road had the highest betweenness in the entire tested set (0.4034), but closing it disconnected no other destination points. Gates Road / Glenrosa Road caused the greatest modelled access loss: 71 points became unreachable from all five stations. Another 173 points required longer routes, with a maximum additional distance of 3.13 km. In Peachland, Princeton Avenue / Whinton Crescent had the greatest modelled loss, disconnecting 53 points.

![Key intersections and fire stations](rq1_key_locations.png)

**Figure 1.** Highest-betweenness and greatest-access-loss intersections in each community. These are simulated full-node closures in the selected network, not observed wildfire closures.

## Interpretation and checks

The results show that high betweenness alone did not identify the intersections whose closure caused the greatest loss of station access. Some intersections lie on many shortest routes but have alternatives; others connect fewer routes but are essential for reaching parts of the modelled network. Adding strata roads in a second run left the top three intersections in both overall rankings unchanged. The baseline and strata analyses were rerun on 4 December 2026 using the original 4 November inputs, and key access counts were independently recomputed from the exported CSVs.

## Limitations and conclusion

These findings identify candidates for route-contingency review within a simplified network. They do not prove that a neighbourhood would be isolated in a real wildfire. The model omits one-way and turn restrictions, some road classes and routes outside the study boundary. A municipal planning document identifies Main Street and Dobbin Road as a one-way pair, so the centrality results around Main Street need a directed-network check. The City also lists forest-road evacuation alternatives for Glenrosa that the baseline excludes; their suitability for responding emergency vehicles has not been verified.

Closing a complete node also differs from blocking only one road approach. Peachland documented a partial closure at Princeton/Whinton in 2024 that retained access through the other end of Whinton Crescent; that event is not equivalent to our simulation. Destination counts represent road points, not residents or whole neighbourhoods. Speeds, congestion and dispatch times were not modelled, so results describe distance and reachability rather than response times.

Within these limits, Gates/Glenrosa and Princeton/Whinton warrant closer access-route review, while Hebert/Main/Paynter is a key shortest-path junction. Combining betweenness with closure consequences provides a more useful assessment than relying on centrality alone.

## Sources and handoff

- [BC Digital Road Atlas MPAR](https://catalogue.data.gov.bc.ca/dataset/digital-road-atlas-dra-master-partially-attributed-roads): road data; detailed preparation and station sources are in [the RQ1 method notes](../docs/methods.md).
- [Westbank Centre Revitalization Plan appendices, August 2011, p. 13](https://www.westkelownacity.ca/en/city-hall/resources/Documents/Westbank-Centre-Revitalization-Plan---Appendices.pdf): historical planning evidence for the Main/Dobbin one-way pair, not a verified current segment-level restriction dataset.
- [City of West Kelowna PDF maps and alternate evacuation routes](https://www.westkelownacity.ca/building-business-development/maps-and-gis/pdf-maps/): lists alternate routes beyond the baseline road selection.
- [District of Peachland, Whinton Crescent traffic impacts, 14 June 2024](https://www.peachland.ca/news/whinton-cres-traffic-impacts): partial closure and continued access through the north end.

**Group check still required:** confirm that Q2–Q4 use the same node IDs, roads, station connections and destination definitions. Any travel-time model must document its speeds separately. No teammate results or agreement have been assumed.
