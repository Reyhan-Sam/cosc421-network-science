library(igraph)
library(ggplot2)
library(ggrepel)

# Run this script from the repository root, where the input CSV files are stored.
input_files <- c("nodes.csv", "edges.csv", "stations.csv", "neighbourhoods.csv")
missing_files <- input_files[!file.exists(input_files)]
if (length(missing_files) > 0) {
  stop(
    "Run from the repository root. Missing input files: ",
    paste(missing_files, collapse = ", "),
    call. = FALSE
  )
}

image_dir <- file.path("RQ4", "images")
results_dir <- file.path("RQ4", "results")
dir.create(image_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(results_dir, recursive = TRUE, showWarnings = FALSE)

nodes <- read.csv("nodes.csv", colClasses = c(id = "character"))
edges <- read.csv(
  "edges.csv",
  colClasses = c(id = "character", from = "character", to = "character")
)
stations <- read.csv("stations.csv")
neighbourhoods <- read.csv(
  "neighbourhoods.csv",
  colClasses = c(access_node_id = "character")
)

road_g <- graph_from_data_frame(
  d = edges,
  directed = FALSE,
  vertices = nodes
)
E(road_g)$weight <- E(road_g)$m

V(road_g)
E(road_g)
is_connected(road_g)

vertex_data <- data.frame(
  id = V(road_g)$name,
  lon = V(road_g)$lon,
  lat = V(road_g)$lat
)
edge_data <- edges[, c("from", "to")]

from_index <- match(edge_data$from, vertex_data$id)
to_index <- match(edge_data$to, vertex_data$id)

edges_plot <- data.frame(
  from = edge_data$from,
  to = edge_data$to,
  from_lon = vertex_data$lon[from_index],
  from_lat = vertex_data$lat[from_index],
  to_lon = vertex_data$lon[to_index],
  to_lat = vertex_data$lat[to_index]
)

# Road Network for West Kelowna and Peachland

graphics.off()

network_plot <- ggplot() +
  geom_segment(
    data = edges_plot,
    aes(x = from_lon, y = from_lat, xend = to_lon, yend = to_lat),
    color = "grey60",
    linewidth = 0.4
  ) +
  coord_quickmap() +
  labs(
    title = "West Kelowna and Peachland Road Network",
    x = "Longitude",
    y = "Latitude"
  ) +
  theme_minimal()

road_network_plot <- network_plot

network_plot <- network_plot +
  geom_point(
    data = stations,
    aes(x = lon, y = lat),
    color = "red",
    shape = 17,
    size = 4
  )
network_plot # + Fire Stations
network_plot <- network_plot +
  geom_point(
    data = neighbourhoods,
    aes(x = original_lon, y = original_lat),
    color = "blue",
    size = 3
  )
network_plot # + Neighbourhoods
network_plot <- network_plot +
  geom_point(
    data = neighbourhoods,
    aes(x = access_lon, y = access_lat),
    color = "forestgreen",
    size = 3
  )
network_plot # + Neighbourhood access nodes
network_plot <- network_plot +
  geom_text_repel(
    data = neighbourhoods,
    aes(x = original_lon, y = original_lat, label = Name),
    size = 3,
    max.overlaps = Inf,
    box.padding = 0.4,
    seed = 42
  )
network_plot
network_plot <- network_plot +
  geom_segment(
    data = neighbourhoods,
    aes(
      x = original_lon,
      y = original_lat,
      xend = access_lon,
      yend = access_lat
    ),
    color = "darkorange",
    linewidth = 1.3,
    linetype = "dashed"
  )
network_plot
network_plot <- network_plot +
  labs(
    title = "West Kelowna–Peachland Fire Station Accessibility Network",
    subtitle = "Road network, fire stations and neighbourhood access-point mapping",
    caption = paste(
      "Grey: Roads | Red: Fire stations | Blue: Original neighbourhood locations",
      "| Green: Road access nodes | Orange dashed: Point-to-node gaps"
    )
  )
network_plot

# What is the shortest road distance from each neighbourhood to the nearest fire station?

graphics.off()

access_plot <- ggplot() +
  geom_segment(
    data = edges_plot,
    aes(x = from_lon, y = from_lat, xend = to_lon, yend = to_lat),
    color = "grey75",
    linewidth = 0.35
  ) +
  geom_point(
    data = neighbourhoods,
    aes(x = access_lon, y = access_lat, colour = nearest_station_network_km),
    size = 4
  ) +
  geom_point(
    data = stations,
    aes(x = lon, y = lat),
    colour = "black",
    shape = 17,
    size = 3.5
  ) +
  scale_color_gradientn(
    colours = c("forestgreen", "gold", "red"),
    name = "Nearest station\nroad distance (km)"
  ) +
  coord_quickmap() +
  labs(
    title = "Fire Station Accessibility by Neighbourhood",
    subtitle = "Normal road-network conditions — West Kelowna and Peachland",
    x = "Longitude",
    y = "Latitude"
  ) +
  theme_minimal()

access_plot <- access_plot +
  geom_text_repel(
    data = neighbourhoods,
    aes(x = access_lon, y = access_lat, label = Name),
    size = 3,
    max.overlaps = Inf,
    seed = 42
  )
access_plot

# What is the ranking of all neighbourhoods from longest to shortest road distances?

graphics.off()

ranked_plot <- ggplot(
  neighbourhoods,
  aes(
    x = nearest_station_network_km,
    y = reorder(Name, nearest_station_network_km),
    fill = nearest_station_network_km
  )
) +
  geom_col() +
  geom_text(
    aes(label = sprintf("%.2f km", nearest_station_network_km)),
    hjust = -0.1,
    size = 3
  ) +
  scale_x_continuous(expand = expansion(mult = c(0, 0.15))) +
  scale_fill_gradientn(colours = c("forestgreen", "gold", "red")) +
  labs(
    title = "Neighbourhood Fire Station Accessibility Ranking",
    subtitle = "Normal road-network conditions",
    x = "Shortest road distance to nearest fire station (km)",
    y = "Neighbourhood",
    fill = "Road distance (km)"
  ) +
  theme_minimal(base_size = 13)
ranked_plot

# Estimated Driving Times
time_g <- road_g
time_g

speeds <- c(
  freeway = 100,
  highway = 90,
  arterial = 60,
  collector = 50,
  ramp = 50,
  local = 40,
  service = 30,
  lane = 20,
  yield = 30
) # in km/h

E(time_g)$speed <- speeds[E(time_g)$class]
sum(is.na(E(time_g)$speed))

E(time_g)$time_min <- (E(time_g)$m / 1000) / E(time_g)$speed * 60

head(E(time_g)$time_min)

V(time_g)
E(time_g)
summary(E(time_g)$time_min)

names(stations)
head(stations)

stations[, c("station", "road_id", "from", "to", "fraction")]
station_index <- match(as.character(stations$road_id), as.character(edges$id))
station_roads <- edges[station_index, ]
station_roads[, c("id", "street", "class", "m")]
anyNA(station_index)
station_speed <- speeds[station_roads$class]
station_to_from_min <- (station_roads$m * stations$fraction / 1000) /
  station_speed *
  60

station_to_to_min <- (station_roads$m * (1 - stations$fraction) / 1000) /
  station_speed *
  60

# Directed station-connected graph

roads_forward <- data.frame(
  from = edges$from,
  to = edges$to,
  time_min = E(time_g)$time_min
)
roads_backward <- data.frame(
  from = edges$to,
  to = edges$from,
  time_min = E(time_g)$time_min
)
station_links <- data.frame(
  from = rep(as.character(stations$station), each = 2),
  to = as.vector(t(cbind(stations$from, stations$to))),
  time_min = as.vector(t(cbind(station_to_from_min, station_to_to_min)))
)
source_links <- data.frame(
  from = "SRC",
  to = as.character(stations$station),
  time_min = 0
)
all_links <- rbind(roads_forward, roads_backward, station_links, source_links)

station_g <- graph_from_data_frame(all_links, directed = TRUE)
E(station_g)$weight <- E(station_g)$time_min

match(neighbourhoods$access_node_id, V(station_g)$name)
all(!is.na(match(neighbourhoods$access_node_id, V(station_g)$name)))

baseline_times <- distances(
  station_g,
  v = "SRC",
  to = as.character(neighbourhoods$access_node_id),
  weights = E(station_g)$time_min
)

time_results <- data.frame(
  Name = neighbourhoods$Name,
  Municipality = neighbourhoods$Municipality,
  baseline_time_min = as.numeric(baseline_times[1, ])
)
time_results <- time_results[
  order(time_results$baseline_time_min, decreasing = TRUE),
]

print(time_results)

# Normal Condition estimated Driving Time ranking

graphics.off()

time_ranked_plot <- ggplot(
  time_results,
  aes(
    x = baseline_time_min,
    y = reorder(Name, baseline_time_min),
    fill = baseline_time_min
  )
) +
  geom_col() +
  geom_text(
    aes(label = sprintf("%.2f min", baseline_time_min)),
    hjust = -0.1,
    size = 3
  ) +
  scale_x_continuous(expand = expansion(mult = c(0, 0.18))) +
  scale_fill_gradientn(colours = c("forestgreen", "gold", "red")) +
  labs(
    title = "Baseline Fire Station Accessibility by Neighbourhood",
    subtitle = "Estimated driving times under normal road conditions",
    x = "Estimated driving time from nearest fire station (minutes)",
    y = "Neighbourhood",
    fill = "Driving time (min)"
  ) +
  theme_minimal(base_size = 13)
time_ranked_plot

# ==============================================================================

analyze_closure <- function(closed_ids) {
  n_roads <- nrow(edges)
  n_stations <- nrow(stations)

  stopifnot(ecount(station_g) == 2 * n_roads + 3 * n_stations)
  graphs_ends <- ends(station_g, E(station_g)[seq_len(n_roads)])
  stopifnot(
    identical(as.character(graphs_ends[, 1]), as.character(edges$from)),
    identical(as.character(graphs_ends[, 2]), as.character(edges$to))
  )
  backwards_ends <- ends(station_g, E(station_g)[(n_roads + 1):(2 * n_roads)])
  stopifnot(
    identical(as.character(backwards_ends[, 1]), as.character(edges$to)),
    identical(as.character(backwards_ends[, 2]), as.character(edges$from))
  )
  closed_positions <- which(!is.na(match(edges$id, closed_ids)))

  remove_edges <- c(closed_positions, n_roads + closed_positions)
  closed_stations <- which(
    !is.na(match(as.character(stations$road_id), closed_ids))
  )

  for (i in closed_stations) {
    remove_edges <- c(
      remove_edges,
      2 * n_roads + 2 * i - 1,
      2 * n_roads + 2 * i,
      2 * n_roads + 2 * n_stations + i
    )
  }

  wildfire_g <- delete_edges(station_g, E(station_g)[remove_edges])
  wildfire_times <- distances(
    wildfire_g,
    v = "SRC",
    to = as.character(neighbourhoods$access_node_id),
    weights = E(wildfire_g)$time_min
  )

  # Compare baseline and wildfire times

  comparison <- data.frame(
    Name = neighbourhoods$Name,
    Municipality = neighbourhoods$Municipality,
    baseline_min = as.numeric(baseline_times[1, ]),
    wildfire_min = as.numeric(wildfire_times[1, ])
  )
  comparison$increase_min <- comparison$wildfire_min - comparison$baseline_min
  comparison$status <- ifelse(
    is.finite(comparison$wildfire_min),
    "Reachable",
    "Disconnected"
  )
  comparison <- comparison[
    order(
      comparison$wildfire_min == Inf,
      comparison$increase_min,
      decreasing = TRUE
    ),
  ]

  return(list(graph = wildfire_g, comparison = comparison))
}
plot_closure <- function(result, scenario_name) {
  comparison <- result$comparison
  disconnected <- comparison[comparison$status == "Disconnected", ]
  affected <- comparison[
    comparison$status == "Reachable" & comparison$increase_min > 0.000001,
  ]

  if (nrow(disconnected) == 0) {
    caption_text <- "No Neighbourhood access nodes disconnected"
  } else {
    caption_text <- paste(
      "Disconnected:",
      paste(disconnected$Name, collapse = ", ")
    )
  }

  if (nrow(affected) == 0) {
    message("No finite driving-time increases in this scenario.")
    return(NULL)
  }

  closure_plot <- ggplot(
    affected,
    aes(x = increase_min, y = reorder(Name, increase_min), fill = increase_min)
  ) +
    geom_col() +
    geom_text(
      aes(label = sprintf("+%.2f min", increase_min)),
      hjust = -0.1,
      size = 3
    ) +
    scale_x_continuous(expand = expansion(mult = c(0, 0.20))) +
    scale_fill_gradient(low = "gold", high = "red") +
    labs(
      title = paste("Impact of", scenario_name),
      subtitle = "Additional estimated driving time from the nearest fire station",
      x = "Increase in estimated driving time (minutes)",
      y = "Neighbourhood",
      fill = "Added minutes",
      caption = caption_text
    ) +
    theme_minimal(base_size = 13)

  return(closure_plot)
}

is97 <- !is.na(edges$street) & edges$street == "Hwy 97"

from_town <- nodes$town[match(edges$from, nodes$id)]
to_town <- nodes$town[match(edges$to, nodes$id)]

segment_town <- ifelse(
  !is.na(from_town),
  from_town,
  ifelse(!is.na(to_town), to_town, "Between")
)

closed_ids <- edges$id[is97 & segment_town == "Peachland"]

peachland <- analyze_closure(closed_ids)
table(peachland$comparison$status)
peachland_plot <- plot_closure(
  peachland,
  "Highway 97 Closure Through Peachland"
)
peachland_plot

closed_ids_wk <- edges$id[is97 & segment_town == "West Kelowna"]

west_kelowna <- analyze_closure(closed_ids_wk)
table(west_kelowna$comparison$status)
wk_plot <- plot_closure(west_kelowna, "Highway 97 Closure Through West Kelowna")
wk_plot

edges$street

is97C <- !is.na(edges$street) & edges$street == "Hwy 97C"
closed_ids_c <- edges$id[is97C]

highway97c <- analyze_closure(closed_ids_c)
table(highway97c$comparison$status)
status_data <- data.frame(
  Status = c("Reachable", "Disconnected"),
  Count = c(
    sum(highway97c$comparison$status == "Reachable"),
    sum(highway97c$comparison$status == "Disconnected")
  )
)
disconnected_names <- highway97c$comparison$Name[
  highway97c$comparison$status == "Disconnected"
]
hwy97c_subtitle <- paste0(
  status_data$Count[1], " reachable access nodes; ",
  if (length(disconnected_names) > 0) {
    paste(paste(disconnected_names, collapse = ", "), "disconnected")
  } else {
    "none disconnected"
  }
)
hwy97c_plot <- ggplot(status_data, aes(x = Status, y = Count, fill = Status)) +
  geom_col(width = 0.5) +
  geom_text(aes(label = Count), vjust = -0.5, size = 5) +
  scale_fill_manual(
    values = c("Reachable" = "forestgreen", "Disconnected" = "red3")
  ) +
  scale_y_continuous(expand = expansion(mult = c(0, 0.12))) +
  labs(
    title = "Neighbourhood Connectivity Under Highway 97C Closure",
    subtitle = hwy97c_subtitle,
    x = NULL,
    y = "Number of neighbourhood access nodes",
    caption = "Simulated closure; one representative road node per neighbourhood."
  ) +
  theme_minimal(base_size = 13) +
  theme(legend.position = "none")
hwy97c_plot

closed_ids_both <- edges$id[is97 | is97C]
length(closed_ids_both)
highways_both <- analyze_closure(closed_ids_both)
table(highways_both$comparison$status)

highways_both$comparison[
  highways_both$comparison$status == "Disconnected",
  c("Name", "Municipality")
]
reachable_both <- highways_both$comparison[
  highways_both$comparison$status == "Reachable",
]
head(reachable_both, 10)

both_plot <- plot_closure(highways_both, "Combined Highway 97 and 97C Closure")
both_plot

# ==============================================================================

peachland_df <- peachland$comparison
peachland_df$Scenario <- "Hwy 97 Peachland"

wk_df <- west_kelowna$comparison
wk_df$Scenario <- "Hwy 97 West Kelowna"

hwy97c_df <- highway97c$comparison
hwy97c_df$Scenario <- "Hwy 97C"

both_df <- highways_both$comparison
both_df$Scenario <- "Hwy 97 + 97C"

heatmap_data <- rbind(peachland_df, wk_df, hwy97c_df, both_df)
heatmap_data$Scenario <- factor(
  heatmap_data$Scenario,
  levels = c(
    "Hwy 97 Peachland",
    "Hwy 97 West Kelowna",
    "Hwy 97C",
    "Hwy 97 + 97C"
  )
)
heatmap_data$Name <- factor(heatmap_data$Name, levels = rev(time_results$Name))
heatmap_data$plot_increase <- ifelse(
  heatmap_data$status == "Disconnected",
  NA_real_,
  heatmap_data$increase_min
)

heatmap_plot <- ggplot(heatmap_data, aes(x = Scenario, y = Name)) +
  geom_tile(aes(fill = plot_increase), colour = "white", linewidth = 0.5) +
  geom_text(
    aes(
      label = ifelse(
        status == "Disconnected",
        "Disconnected",
        sprintf("+%.2f", increase_min)
      )
    ),
    size = 2.8
  ) +
  scale_fill_gradient(
    low = "white",
    high = "red",
    na.value = "grey40",
    name = "Added time\n(minutes)"
  ) +
  labs(
    title = "Neighbourhood Accessibility Under Simulated Highway Closures",
    subtitle = "Changes in estimated driving time relative to normal road conditions",
    x = "Closure scenario",
    y = "Neighbourhood",
    caption = "Grey = disconnected. Times use assumed road-class speeds and one access node per neighbourhood."
  ) +
  theme_minimal(base_size = 12) +
  theme(
    axis.text.x = element_text(angle = 25, hjust = 1),
    panel.grid = element_blank()
  )

heatmap_plot

# ==============================================================================

plot_wildfire_ranking <- function(result, scenario_name) {
  comparison <- result$comparison

  reachable <- comparison[comparison$status == "Reachable", ]
  disconnected <- comparison[comparison$status == "Disconnected", ]

  if (nrow(reachable) == 0) {
    message("No reachable neighbourhoods in this scenario.")
    return(NULL)
  }

  reachable <- reachable[order(reachable$wildfire_min, decreasing = TRUE), ]
  reachable$Name <- factor(reachable$Name, levels = rev(reachable$Name))

  if (nrow(disconnected) == 0) {
    caption_text <- "All neighbourhood access nodes remain reachable."
  } else {
    caption_text <- paste(
      "Disconnected:",
      paste(disconnected$Name, collapse = ", ")
    )
  }

  wildfire_plot <- ggplot(
    reachable,
    aes(
      x = wildfire_min,
      y = Name,
      fill = wildfire_min
    )
  ) +
    geom_col() +
    geom_text(
      aes(label = sprintf("%.2f min", wildfire_min)),
      hjust = -0.1,
      size = 3
    ) +
    scale_x_continuous(
      expand = expansion(mult = c(0, 0.15))
    ) +
    scale_fill_gradient(
      low = "gold",
      high = "red"
    ) +
    labs(
      title = paste("Neighbourhood Accessibility Under", scenario_name),
      subtitle = "Estimated driving times during simulated wildfire-related closure",
      x = "Estimated driving time from nearest fire station (minutes)",
      y = "Neighbourhood",
      fill = "Driving time (min)",
      caption = caption_text
    ) +
    theme_minimal(base_size = 13)

  return(wildfire_plot)
}

peachland_final_plot <- plot_wildfire_ranking(
  peachland,
  "Highway 97 Closure Through Peachland"
)
peachland_final_plot

wk_final_plot <- plot_wildfire_ranking(
  west_kelowna,
  "Highway 97 Closure Through West Kelowna"
)
wk_final_plot

hwy97c_final_plot <- plot_wildfire_ranking(highway97c, "Highway 97C Closure")
hwy97c_final_plot

both_final_plot <- plot_wildfire_ranking(
  highways_both,
  "Combined Highway 97 and 97C Closure"
)
both_final_plot

# Export the figures and numerical results used
save_report_plot <- function(filename, plot, width = 12, height = 8) {
  if (is.null(plot)) {
    stop("Cannot export ", filename, ": the scenario did not produce a plot.")
  }
  ggsave(
    filename = file.path(image_dir, filename),
    plot = plot,
    width = width,
    height = height,
    units = "in",
    dpi = 300,
    bg = "white"
  )
}

save_report_plot("road_network.png", road_network_plot, 12, 10)
save_report_plot("labelled_road_network.png", network_plot, 12, 10)
save_report_plot("normal_condition_neighbourhoods.png", access_plot, 12, 10)
save_report_plot("baseline_neighbourhood_accessibility.png", ranked_plot, 14, 11)
save_report_plot("timed_neighbourhood_accessibility.png", time_ranked_plot, 14, 11)
save_report_plot("peachland.png", peachland_plot, 12, 6)
save_report_plot("west_kelowna.png", wk_plot, 12, 6)
save_report_plot("hwy97c.png", hwy97c_plot, 10, 5)
save_report_plot("hwy_combined.png", both_plot, 12, 6)
save_report_plot("neighbourhood_closure_heatmap.png", heatmap_plot, 14, 11)
save_report_plot("peachland_final_times.png", peachland_final_plot)
save_report_plot("west_kelowna_final_times.png", wk_final_plot)
save_report_plot("hwy97c_final_times.png", hwy97c_final_plot)
save_report_plot("combined_final_times.png", both_final_plot)

baseline_distances <- neighbourhoods[
  , c("Name", "Municipality", "access_node_id", "nearest_station_network_km")
]
baseline_distances <- baseline_distances[
  order(baseline_distances$nearest_station_network_km, decreasing = TRUE),
]
closure_comparisons <- rbind(peachland_df, wk_df, hwy97c_df, both_df)

result_tables <- list(
  baseline_distances = baseline_distances,
  baseline_driving_times = time_results,
  peachland_closure = peachland$comparison,
  west_kelowna_closure = west_kelowna$comparison,
  highway97c_closure = highway97c$comparison,
  combined_highways_closure = highways_both$comparison,
  all_closure_comparisons = closure_comparisons
)
for (name in names(result_tables)) {
  write.csv(
    result_tables[[name]],
    file = file.path(results_dir, paste0(name, ".csv")),
    row.names = FALSE,
    fileEncoding = "UTF-8"
  )
}
message(
  "Saved 14 figures to ", image_dir, " and ", length(result_tables),
  " CSV result tables to ", results_dir, "."
)
