# COSC 421 — RQ3: Road closure thresholds and emergency access

library(igraph)
library(dplyr)
library(ggplot2)

# Support running from the repository root or from rq3/.
rq3_dir <- if (dir.exists("rq3")) "rq3" else "."
root <- dirname(normalizePath(rq3_dir))
res_dir <- file.path(rq3_dir, "results")
fig_dir <- file.path(rq3_dir, "figures")
dir.create(res_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(fig_dir, recursive = TRUE, showWarnings = FALSE)

nodes <- read.csv(file.path(root, "nodes.csv"), colClasses = c(id = "character"))
road_edges <- read.csv(
  file.path(root, "edges.csv"),
  colClasses = c(from = "character", to = "character", id = "character")
)
stations <- read.csv(
  file.path(root, "stations.csv"),
  colClasses = c(from = "character", to = "character", road_id = "character")
)
baseline <- read.csv(
  file.path(root, "baseline_access.csv"),
  colClasses = c(id = "character")
)

destination_nodes <- baseline$id
station_connections <- stations %>% select(station, road_id, from, to)
station_edge_index <- match(station_connections$road_id, road_edges$id)
station_from <- road_edges$from[station_edge_index]
station_to <- road_edges$to[station_edge_index]
endpoint_matches <-
  (station_connections$from == station_from & station_connections$to == station_to) |
  (station_connections$from == station_to & station_connections$to == station_from)

stopifnot(
  !anyDuplicated(road_edges$id),
  all(road_edges$from %in% nodes$id),
  all(road_edges$to %in% nodes$id),
  length(destination_nodes) > 0,
  all(destination_nodes %in% nodes$id),
  !anyNA(station_edge_index),
  all(endpoint_matches)
)

road_graph <- graph_from_data_frame(road_edges, directed = FALSE, vertices = nodes)

cat("Road nodes:", vcount(road_graph), "\n")
cat("Road segments:", ecount(road_graph), "\n")
cat("Average degree:", mean(degree(road_graph)), "\n")
cat("Articulation points:", length(articulation_points(road_graph)), "\n")
cat("Graph bridges:", length(bridges(road_graph)), "\n")

# Check access from any station with an open host road.

check_accessibility <- function(closed_roads = character(0)) {

  # Remove closed road segments
  modified_graph <- delete_edges(
    road_graph,
    E(road_graph)[E(road_graph)$id %in% closed_roads]
  )

  # Identify fire stations whose roads remain open
  active_stations <- station_connections[
    !station_connections$road_id %in% closed_roads,
  ]

  # Identify active fire station access nodes
  active_station_nodes <- unique(c(
    active_stations$from,
    active_stations$to
  ))

  # Calculate connected components
  network_components <- components(modified_graph)

  # Identify components containing fire stations
  station_components <- unique(
    network_components$membership[active_station_nodes]
  )

  # Identify destination components
  destination_components <-
    network_components$membership[destination_nodes]

  # Determine which destinations are isolated
  isolated <- !destination_components %in%
    station_components

  # Return results
  return(list(
    roads_closed = length(closed_roads),
    connected_components = network_components$no,
    active_stations = nrow(active_stations),
    accessible_destinations = sum(!isolated),
    isolated_destinations = sum(isolated),
    isolated_percentage = 100 * mean(isolated),
    isolated_nodes = destination_nodes[isolated]
  ))
}
# Test baseline accessibility

baseline_results <- check_accessibility()

print(baseline_results[names(baseline_results) != "isolated_nodes"])

# Single-road closure analysis

single_closure_results <- data.frame(
  road_id = road_edges$id,
  isolated_destinations = sapply(
    road_edges$id,
    function(id) {
      check_accessibility(id)$isolated_destinations
    }
  )
)

# Rank roads by their impact
single_closure_results <- single_closure_results %>%
  arrange(desc(isolated_destinations))

# Number of roads that cause destination isolation
cat("Road closures causing isolation:",
    sum(single_closure_results$isolated_destinations > 0),
    "\n")

# Maximum impact of a single closure
cat("Maximum destinations isolated by one closure:",
    max(single_closure_results$isolated_destinations),
    "\n")

# Display the 10 most critical roads
print(head(single_closure_results, 10))

# Edge betweenness centrality

road_betweenness <- edge_betweenness(
  road_graph,
  directed = FALSE,
  weights = NA
)

centrality_results <- data.frame(
  road_id = E(road_graph)$id,
  betweenness = road_betweenness
)

centrality_results <- centrality_results %>%
  arrange(desc(betweenness))

# Display the 10 highest-centrality roads
print(head(centrality_results, 10))

# Progressive closure simulations

set.seed(42)

total_roads <- ecount(road_graph)

# Test closure percentages from 0% to 100%
closure_percentages <- seq(0, 100, by = 1)

closure_counts <- round(
  total_roads * closure_percentages / 100
)

# Function to simulate progressive closures
simulate_closures <- function(road_order) {

  sapply(closure_counts, function(k) {

    closed <- head(road_order, k)

    check_accessibility(closed)$isolated_percentage

  })
}

# Random closures: 30 independent simulations
random_simulations <- replicate(
  30,
  simulate_closures(sample(road_edges$id))
)

# Average random closure results
random_average <- rowMeans(random_simulations)

# Targeted closures
targeted_results <- simulate_closures(
  centrality_results$road_id
)

# Combine results
progressive_results <- data.frame(
  roads_closed = closure_counts,
  closure_percentage = 100 * closure_counts / total_roads,
  random_isolation = random_average,
  targeted_isolation = targeted_results
)

# Display results at approximately 10% intervals
print(progressive_results[seq(1, 101, by = 10), ])

# Calculate isolation thresholds

thresholds <- c(10, 25, 50)

threshold_results <- data.frame(
  destination_isolation = thresholds,
  random_closure_percentage = sapply(
    thresholds,
    function(t) {
      min(progressive_results$closure_percentage[
        progressive_results$random_isolation >= t
      ])
    }
  ),
  targeted_closure_percentage = sapply(
    thresholds,
    function(t) {
      min(progressive_results$closure_percentage[
        progressive_results$targeted_isolation >= t
      ])
    }
  )
)

print(threshold_results)

# Minimum closure threshold for first isolation
if (any(single_closure_results$isolated_destinations > 0)) {

  cat("Minimum roads required for first isolation: 1\n")

  cat("Minimum closure percentage:",
      round(100 / total_roads, 4), "%\n")

} else {

  cat("No single-road closure causes destination isolation.\n")

}

# Plot progressive road closures

closure_plot <- ggplot(
  progressive_results,
  aes(x = closure_percentage)
) +
  geom_line(
    aes(y = random_isolation, color = "Random closures"),
    linewidth = 1.2
  ) +
  geom_line(
    aes(y = targeted_isolation, color = "Targeted closures"),
    linewidth = 1.2
  ) +
  scale_color_manual(
    values = c(
      "Random closures" = "blue",
      "Targeted closures" = "red"
    )
  ) +
  labs(
    title = "Impact of Road Closures on Emergency Accessibility",
    subtitle = "Peachland–West Kelowna Road Network",
    x = "Percentage of Roads Closed (%)",
    y = "Percentage of Destinations Isolated (%)",
    color = "Closure Strategy"
  ) +
  theme_minimal()

ggsave(
  file.path(fig_dir, "progressive_road_closures.png"),
  plot = closure_plot,
  width = 10,
  height = 6,
  dpi = 300
)

# Plot critical roads

top10_roads <- head(single_closure_results, 10)

critical_plot <- ggplot(
  top10_roads,
  aes(
    x = reorder(road_id, isolated_destinations),
    y = isolated_destinations
  )
) +
  geom_col(fill = "firebrick") +
  coord_flip() +
  labs(
    title = "Top 10 Most Critical Road Segments",
    x = "Road ID",
    y = "Number of Destinations Isolated"
  ) +
  theme_minimal()

ggsave(
  file.path(fig_dir, "critical_road_segments.png"),
  plot = critical_plot,
  width = 10,
  height = 6,
  dpi = 300
)

# Identify vulnerable destinations

critical_road_ids <- single_closure_results$road_id[
  single_closure_results$isolated_destinations > 0
]

vulnerable_nodes <- unlist(
  lapply(
    critical_road_ids,
    function(id) {
      check_accessibility(id)$isolated_nodes
    }
  ),
  use.names = FALSE
)

vulnerability_counts <- sort(
  table(vulnerable_nodes),
  decreasing = TRUE
)

cat("Destinations vulnerable to single-road closures:",
    length(vulnerability_counts), "\n")

cat("Maximum number of single-road failures affecting",
    "one destination:",
    max(vulnerability_counts), "\n")

# Display the 10 most vulnerable destinations
print(head(vulnerability_counts, 10))

# Map vulnerable destinations

# Extract geographic coordinates from node IDs
coordinates <- strsplit(destination_nodes, ",")

destination_map <- data.frame(
  id = destination_nodes,
  longitude = sapply(
    coordinates,
    function(x) as.numeric(x[1])
  ),
  latitude = sapply(
    coordinates,
    function(x) as.numeric(x[2])
  )
)

destination_map$vulnerability <- as.numeric(
  vulnerability_counts[destination_map$id]
)

destination_map$vulnerability[
  is.na(destination_map$vulnerability)
] <- 0

vulnerability_plot <- ggplot(
  destination_map,
  aes(
    x = longitude,
    y = latitude,
    color = vulnerability
  )
) +
  geom_point(size = 1.8) +
  scale_color_gradient(
    low = "grey80",
    high = "red"
  ) +
  coord_quickmap() +
  labs(
    title = "Geographic Distribution of Vulnerable Destinations",
    subtitle = "Vulnerability to Individual Road Closures",
    x = "Longitude",
    y = "Latitude",
    color = "Isolating\nroad closures"
  ) +
  theme_minimal()

ggsave(
  file.path(fig_dir, "destination_vulnerability_map.png"),
  plot = vulnerability_plot,
  width = 10,
  height = 8,
  dpi = 300
)

# Export CSV files
write.csv(
  single_closure_results,
  file.path(res_dir, "single_closure_results.csv"),
  row.names = FALSE
)

write.csv(
  progressive_results,
  file.path(res_dir, "progressive_closure_results.csv"),
  row.names = FALSE
)

write.csv(
  threshold_results,
  file.path(res_dir, "closure_thresholds.csv"),
  row.names = FALSE
)

write.csv(
  destination_map,
  file.path(res_dir, "destination_vulnerability.csv"),
  row.names = FALSE
)
