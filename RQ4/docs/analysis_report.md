# RQ4: Fire Station Accessibility

## Contents

1. [Introduction and Research Question](#introduction-and-research-question)
2. [Data and Methodology](#data-and-methodology)
3. [Results Under Normal Conditions](#results-under-normal-conditions)
4. [Results Under Simulated Highway Closures](#results-under-simulated-highway-closures)
5. [Comparative Analysis and Discussion](#comparative-analysis-and-discussion)
6. [Limitations](#limitations)
7. [Conclusion](#conclusion)

## Introduction and Research Question

Wildfires can significantly affect road accessibility, especially when major highways become unavailable due to fire-related closures. These disruptions may force emergency vehicles to take alternative routes, increasing the time required to reach certain neighbourhoods. This is particularly important for fire stations, where access to communities can play a significant role in emergency response.

In West Kelowna and Peachland, major highways such as Highway 97 and Highway 97C are important connections within the road network. Understanding how closures along these highways affect estimated driving times can help identify neighbourhoods that may face greater accessibility challenges during wildfire events.

This analysis uses network science to investigate fire-station accessibility under normal road conditions and simulated wildfire-related highway closures.

Question: Which neighbourhoods have the longest estimated driving times from fire stations under normal conditions, and which experience the greatest increases during wildfire-related road closures?

## Data and Methodology

### Data Inputs

The analysis used `igraph`, `ggplot2`, and `ggrepel`. The CSV files were imported into R, with node and road identifiers stored as character values to preserve exact matches when constructing the graph.

The original shared CSV files were retained, and `neighbourhoods.csv` was added to identify the neighbourhood destinations. For each neighbourhood, this file records:

- Name and municipality: Peachland or West Kelowna.
- Original longitude and latitude.
- Associated road-access node, its coordinates, and the distance from the original point to that node.
- An indicator of whether the access node is inside the neighbourhood.
- Shortest road distance to the nearest fire station.

### Road Network Construction

Road nodes and segments were combined into an undirected graph, with road length used as the edge weight. Node coordinates were matched to the `from` and `to` endpoints of each segment to plot the road network.

![Road network of West Kelowna and Peachland](../images/road_network.png)

*Figure 1. Road segments and their connections within the study area.*

Fire stations and neighbourhood locations were then added to the map. Red markers show fire stations, blue markers show the original neighbourhood points, and green markers show their associated road-access nodes. Orange dashed lines connect each neighbourhood point to its access node.

![Road network with fire stations, neighbourhood points, and road-access nodes](../images/labelled_road_network.png)

*Figure 2. Fire-station locations and neighbourhood access-point mapping.*

### Estimated Driving Times

After constructing the road network and identifying the fire-station and neighbourhood locations, the next step was to estimate the driving time required to reach each neighbourhood from a fire station. Although our original graph used road distance as its edge weight, distance alone does not necessarily determine the fastest route because different road types have different travel speeds.

To account for this, I assigned assumed travel speeds (km/h) to road segments based on their road classifications, such as:

- Freeway \= 100 km/h,  
- Highway \= 90 km/h,  
- Arterial \= 60 km/h,  
- Collector \= 50 km/h,  
- Ramp \= 50 km/h,  
- Local \= 40 km/h,  
- Service \= 30 km/h,  
- Lane \= 20 km/h,  
- Yield \= 30 km/h

Since the dataset did not provide observed vehicle speeds, these values were used as estimates rather than verified speed limits.

For each road segment, I calculated the estimated travel time using:  
$Times\ (in\ minutes)\ =\ (\frac{Distance\ (km)}{Speed\ (km/h)})\ \times \ 60$  
Since the road lengths in `edges.csv` were recorded in metres, the equation became:  
$Times\ (in\ minutes)\ =\ (\frac{m\ /\ 1000}{Speed\ (km/h)})\ \times \ 60$  
Next, I connected the road network to the fire stations using the information from `stations.csv`. Each station was associated with a position along a road segment, represented by a fraction of that segment's length.

The estimated travel time between a station and the first endpoint (`from`) was calculated as:  
$Times\ (in\ minutes)\ =\ (\frac{Distance\ (km)}{Speed\ (km/h)})\ \times \ 60\ =\ (\frac{m\ \times \ fraction\ /\ 1000}{Speed\ (km/h)})\ \times \ 60$  
Similarly, the estimated travel time between the station and the second endpoint (`to`) was:  
$Times\ (in\ minutes)\ =\ (\frac{Distance\ (km)}{Speed\ (km/h)})\ \times \ 60\ =\ (\frac{(m\ \times \ (1\ -\ fraction))\ /\ 1000}{Speed\ (km/h)})\ \times \ 60$  
Using these values, I constructed a directed station-connected graph with separate forward and backward road connections and station-to-road connections. A common source node (`SRC`) was connected to all five fire stations with zero travel-time weights, allowing the shortest-time route from any station to each neighbourhood's representative road-access node to be calculated.

The resulting graph used estimated travel time, rather than road distance, as its edge weight. This allowed me to identify the minimum estimated driving time for each neighbourhood under normal road conditions. The same travel-time model was subsequently used to evaluate accessibility under simulated highway closures.

### Simulated Closure Scenarios

To investigate the effects of wildfire-related road disruptions, I simulated four highway closure scenarios: Highway 97 through Peachland, Highway 97 through West Kelowna, Highway 97C, and the combined closure of Highways 97 and 97C.

For each scenario, I identified the relevant road segments using the road names and municipality information in the dataset. I then created an `analyze_closure()` function that removed the selected road connections from the station-connected graph, including station departure connections associated with closed road segments.

Using the modified network, I recalculated the minimum estimated driving times to each neighbourhood's representative access node and compared them with the baseline values.

The additional driving time was calculated as:

$Increase\ (in\ minutes)\ =\ Closure\ driving\ time\ -\ Baseline\ driving\ time$

Neighbourhood access nodes with no available path from any modelled fire station were classified as disconnected and analyzed separately from those with finite driving times.

These scenarios represent simulated road closures rather than exact historical reconstructions. The results were then visualized using individual closure-impact charts and a combined heatmap.

## Results Under Normal Conditions

The baseline analysis compared neighbourhoods by shortest road distance and minimum estimated driving time from a fire station.

### Road Distance

The `nearest_station_network_km` values were mapped using a green-to-red gradient to show increasing road distance from the nearest fire station.

![Neighbourhood access nodes coloured by shortest road distance to a fire station](../images/normal_condition_neighbourhoods.png)

*Figure 3. Baseline road-distance accessibility across neighbourhoods.*

Casa Loma had the greatest shortest-road distance at 6.77 km, followed by Westside Road / Bear Creek Road at 6.72 km and New Monaco at 6.20 km.

![Neighbourhoods ranked by shortest road distance to a fire station](../images/baseline_neighbourhood_accessibility.png)

*Figure 4. Ranking of neighbourhood access nodes by road distance.*

### Estimated Driving Time

The travel-time-weighted network was used to calculate the minimum estimated driving time from any of the five fire stations to each neighbourhood's representative access node.

Westside Road / Bear Creek Road had the longest estimated driving time at 9.50 minutes, followed by Casa Loma at 7.70 minutes and Upper Princeton at 5.91 minutes.

![Neighbourhoods ranked by minimum estimated driving time from a fire station](../images/timed_neighbourhood_accessibility.png)

*Figure 5. Baseline estimated driving-time ranking.*

The driving-time ranking differs from the distance ranking because estimated travel times account for the assumed speeds of different road classes. A longer road distance does not necessarily imply a longer driving time. Although Casa Loma had the greatest shortest-road distance, Westside Road / Bear Creek Road had the longest minimum estimated driving time under normal road conditions.

## Results Under Simulated Highway Closures

The four simulated closure scenarios were compared with the baseline to identify additional driving time and neighbourhood access nodes that became disconnected from the modelled fire-station network.

### Highway 97 Through Peachland

The Peachland closure disconnected the access nodes for Buchanan and Clements. Among the remaining reachable neighbourhoods, three experienced increased estimated driving times:

1. Trepanier: +3.19 minutes.
2. Hardy Falls: +2.87 minutes.
3. Ponderosa: +0.04 minutes.

![Additional estimated driving time under the Highway 97 closure through Peachland](../images/peachland.png)

*Figure 6. Driving-time increases among affected reachable neighbourhoods under the Peachland closure.*

### Highway 97 Through West Kelowna

No neighbourhood access nodes were disconnected under the West Kelowna closure. Five neighbourhoods experienced increased estimated driving times:

1. New Monaco: +1.79 minutes.
2. Bartley North: +0.80 minutes.
3. Boucherie Centre: +0.70 minutes.
4. Shannon Lake: +0.16 minutes.
5. West Kelowna Business Park: +0.03 minutes.

![Additional estimated driving time under the Highway 97 closure through West Kelowna](../images/west_kelowna.png)

*Figure 7. Driving-time increases among affected reachable neighbourhoods under the West Kelowna closure.*

### Highway 97C

Under the Highway 97C closure, 23 neighbourhood access nodes remained reachable, while New Monaco's access node became disconnected. The connectivity chart summarizes these two groups.

![Counts of reachable and disconnected neighbourhood access nodes under the Highway 97C closure](../images/hwy97c.png)

*Figure 8. Neighbourhood access-node connectivity under the Highway 97C closure.*

### Combined Highway 97 and Highway 97C Closures

The combined closure disconnected the access nodes for Buchanan, Clements, and New Monaco. Eight reachable neighbourhoods experienced increased estimated driving times:

1. Trepanier: +3.19 minutes.
2. Hardy Falls: +2.87 minutes.
3. Casa Loma: +1.70 minutes.
4. Bartley North: +0.80 minutes.
5. Boucherie Centre: +0.70 minutes.
6. Shannon Lake: +0.16 minutes.
7. Ponderosa: +0.04 minutes.
8. West Kelowna Business Park: +0.03 minutes.

![Additional estimated driving time under the combined Highway 97 and Highway 97C closures](../images/hwy_combined.png)

*Figure 9. Driving-time increases among affected reachable neighbourhoods under the combined closure.*

### Comparison Across Closure Scenarios

A combined heatmap summarizes the driving-time changes for each neighbourhood across all four scenarios. The white-to-red gradient shows increasing additional driving time, while grey cells identify disconnected access nodes.

![Heatmap of additional driving time and disconnected access nodes across all four closure scenarios](../images/neighbourhood_closure_heatmap.png)

*Figure 10. Neighbourhood accessibility changes across the simulated highway closures.*

## Comparative Analysis and Discussion

The neighbourhood with the longest baseline estimated driving time did not experience the greatest additional delay during the simulated closures. Comparing total driving times, additional delays, and connectivity provides a fuller picture of accessibility.

### Driving-Time Rankings During Closures

The following lists show the five longest estimated driving times among reachable neighbourhood access nodes in each scenario. Disconnected access nodes are excluded from these finite-time rankings.

#### Highway 97 Through Peachland

1. Westside Road / Bear Creek Road: 9.50 minutes.
2. Trepanier: 8.38 minutes.
3. Casa Loma: 7.70 minutes.
4. Hardy Falls: 6.34 minutes.
5. Upper Princeton: 5.91 minutes.

![Estimated driving-time ranking among reachable neighbourhoods under the Peachland closure](../images/peachland_final_times.png)

*Figure 11. Total estimated driving times under the Highway 97 closure through Peachland.*

#### Highway 97 Through West Kelowna

1. Westside Road / Bear Creek Road: 9.50 minutes.
2. Casa Loma: 7.70 minutes.
3. New Monaco: 6.43 minutes.
4. Bartley North: 6.33 minutes.
5. Upper Princeton: 5.91 minutes.

![Estimated driving-time ranking among reachable neighbourhoods under the West Kelowna closure](../images/west_kelowna_final_times.png)

*Figure 12. Total estimated driving times under the Highway 97 closure through West Kelowna.*

#### Highway 97C

1. Westside Road / Bear Creek Road: 9.50 minutes.
2. Casa Loma: 7.70 minutes.
3. Upper Princeton: 5.91 minutes.
4. Bartley North: 5.53 minutes.
5. Smith Creek: 5.33 minutes.

![Estimated driving-time ranking among reachable neighbourhoods under the Highway 97C closure](../images/hwy97c_final_times.png)

*Figure 13. Total estimated driving times under the Highway 97C closure.*

#### Combined Highway 97 and Highway 97C Closures

1. Westside Road / Bear Creek Road: 9.50 minutes.
2. Casa Loma: 7.70 + 1.70 = 9.40 minutes.
3. Trepanier: 5.19 + 3.19 = 8.38 minutes.
4. Hardy Falls: 3.47 + 2.87 = 6.34 minutes.
5. Bartley North: 5.53 + 0.80 = 6.33 minutes.

![Estimated driving-time ranking among reachable neighbourhoods under the combined highway closures](../images/combined_final_times.png)

*Figure 14. Total estimated driving times under the combined Highway 97 and Highway 97C closures.*

### Baseline Accessibility and Closure Vulnerability

Westside Road / Bear Creek Road had the longest baseline estimated driving time at 9.50 minutes. It also retained the longest estimated driving time among reachable neighbourhoods across all four closure scenarios, despite experiencing no additional delay. Its accessibility challenge was therefore already present under normal road conditions.

Trepanier's baseline estimated driving time was 5.19 minutes. Under the Peachland closure, it increased by 3.19 minutes to 8.38 minutes. Although Trepanier did not have the longest total driving time, it experienced the greatest finite increase, indicating sensitivity to the selected Highway 97 road closures.

Casa Loma's baseline estimated driving time was 7.70 minutes. It remained unchanged under the individual closures but increased to approximately 9.40 minutes under the combined closure. Trepanier therefore had a longer estimated driving time than Casa Loma under the Peachland closure, while Casa Loma ranked above Trepanier under the combined closure.

These results distinguish **baseline accessibility**, measured by driving time under normal conditions, from **closure vulnerability**, reflected in additional delays or lost connectivity. Both matter: a neighbourhood can have a long baseline journey without being affected by these closures, or a shorter baseline journey that increases substantially when selected roads are removed.

### Connectivity and Planning Implications

Under the combined closure, no route from any of the five modelled fire stations remained available to the representative access nodes for Buchanan, Clements, and New Monaco. This identifies potential connectivity vulnerabilities within the model; it does not establish that every location in those neighbourhoods would be inaccessible during a real wildfire.

The findings suggest that assessments of alternative emergency access routes should consider baseline driving times, additional delays, and disconnected access nodes together.

## Limitations

Although this analysis provides useful insights into fire-station accessibility in West Kelowna and Peachland, several limitations should be considered when interpreting the results.

First, the estimated driving times were calculated using assumed travel speeds based on road classifications, rather than observed vehicle speeds or verified speed limits. As a result, the calculated driving times may differ from actual travel conditions. The model also does not account for differences in vehicle types, such as fire trucks and other emergency vehicles, which may travel at different speeds depending on road conditions and operational requirements.

Second, the analysis does not consider traffic congestion, dispatch delays, emergency driving behaviour, or turning restrictions. During a real wildfire, evacuation traffic, road obstructions, and increased emergency vehicle activity could significantly affect driving times. Therefore, the results should be interpreted as estimated travel times under simplified conditions rather than actual emergency response times.

Third, each neighbourhood was represented by a single road-access node. Although this approach allows for consistent comparisons between neighbourhoods, it does not capture differences in accessibility between individual households, streets, or other locations within the same neighbourhood.

Additionally, the highway closure scenarios were simulations based on selected road segments rather than exact reconstructions of verified historical wildfire closures. Consequently, the results demonstrate how the modelled road network responds to these disruptions but do not necessarily reflect the conditions experienced during specific wildfire events.

Finally, the findings depend on the coverage, accuracy, and completeness of the road-network dataset. Missing road connections, road restrictions, or routes outside the study area could influence the estimated driving times and whether certain neighbourhood access nodes appear disconnected.

Overall, these limitations mean that the findings should be interpreted as an evaluation of potential road-network accessibility vulnerabilities rather than precise predictions of emergency vehicle response times during actual wildfires.

## Conclusion

This analysis investigated which neighbourhoods in West Kelowna and Peachland have the longest estimated driving times from fire stations under normal road conditions and which experience the greatest increases during simulated wildfire-related highway closures.

Under normal conditions, Westside Road / Bear Creek Road had the longest estimated driving time of 9.50 minutes, followed by Casa Loma at 7.70 minutes and Upper Princeton at 5.91 minutes.

Under the simulated closures, Trepanier experienced the greatest finite increase of 3.19 minutes during the Highway 97 Peachland closure, while New Monaco experienced the largest increase of 1.79 minutes during the Highway 97 West Kelowna closure. The combined Highway 97 and 97C closure resulted in 3 disconnected neighbourhood access nodes, specifically Buchanan, Clements and New Monaco. 

Interestingly, Westside Road / Bear Creek Road continued to have the longest estimated driving time among reachable neighbourhoods across all 4 scenarios, despite experiencing no additional delay. This result demonstrates that neighbourhoods with already long driving times are not necessarily those most affected by road closures.

Overall, the findings suggest that emergency accessibility should be evaluated using both baseline driving times and vulnerability to road closures. Neighbourhoods with consistently long travel times and those that experience significant disruptions or disconnections may warrant additional attention in emergency planning.

These results are based on simulated conditions and assumed road-class speeds rather than observed emergency response times.
