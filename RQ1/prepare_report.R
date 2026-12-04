# Run both versions of analyse.R first, then run this from the project folder:
# Rscript --vanilla RQ1/prepare_report.R
if (dir.exists('RQ1/raw')) setwd('RQ1')
library(igraph)
library(jsonlite)
dir.create('report', showWarnings=FALSE)
dir.create('work/validation', recursive=TRUE, showWarnings=FALSE)
if (!file.exists('work/baseline/intersection_tests.csv') || !file.exists('work/with_strata/intersection_tests.csv')) stop('Run analyse.R and analyse.R --include-strata before prepare_report.R.')
a=read.csv('work/baseline/intersection_tests.csv',stringsAsFactors=FALSE)
file.copy('work/baseline/intersection_tests.csv', 'report/intersection_tests.csv', overwrite=TRUE)
b=read.csv('work/with_strata/intersection_tests.csv',stringsAsFactors=FALSE)
n=read.csv('work/baseline/nodes.csv',stringsAsFactors=FALSE)
e=read.csv('work/baseline/edges.csv',stringsAsFactors=FALSE,colClasses=c('character','character','character','character','character','numeric'))
s=read.csv('work/baseline/stations.csv',stringsAsFactors=FALSE)
t=read.csv('work/baseline/baseline_access.csv',stringsAsFactors=FALSE)
stopifnot(nrow(n)==2545,nrow(e)==2986,nrow(a)==928,nrow(t)==1687,
          all(e$from %in% n$id),all(e$to %in% n$id),!anyDuplicated(n$id),all(e$m>0))
rankbc=function(x) x[order(-x$betweenness,x$node_id),]
rankloss=function(x) x[order(-x$lost,-x$total_extra_km,x$node_id),]
stopifnot(identical(head(rankbc(a)$node_id,3),head(rankbc(b)$node_id,3)),
          identical(head(rankloss(a)$node_id,3),head(rankloss(b)$node_id,3)))
selected=do.call(rbind,lapply(c('West Kelowna','Peachland'),function(town){
 x=a[a$town==town,]; r=rbind(head(rankbc(x),1),head(rankloss(x),1));
 r$comparison=c('Highest betweenness','Greatest modelled access loss');r
}))
write.csv(selected,'report/key_intersections.csv',row.names=FALSE)
# Rebuild station access from the saved CSVs and check the reported distances
# and number of destinations cut off at each selected intersection.
links=do.call(rbind,lapply(seq_len(nrow(s)),function(i){m=e$m[match(as.character(s$road_id[i]),e$id)];data.frame(from=s$station[i],to=c(s$from[i],s$to[i]),m=m*c(s$fraction[i],1-s$fraction[i]))}))
arcs=rbind(e[,c('from','to','m')],setNames(e[,c('to','from','m')],c('from','to','m')),links,data.frame(from='SOURCE',to=s$station,m=0))
g=graph_from_data_frame(arcs,directed=TRUE)
base=as.numeric(distances(g,v='SOURCE',to=t$id,mode='out',weights=E(g)$m))/1000
stopifnot(max(abs(base-t$nearest_station_baseline_km))<1e-8)
lostlist=lapply(seq_len(nrow(selected)),function(i){v=selected$node_id[i];dest=setdiff(t$id,v);h=delete_vertices(g,v);d=distances(h,v='SOURCE',to=dest,mode='out',weights=E(h)$m);lost=dest[!is.finite(d)];stopifnot(length(lost)==selected$lost[i]);lost})
write.csv(do.call(rbind,lapply(seq_along(lostlist),function(i){if(!length(lostlist[[i]]))return(NULL);data.frame(failed_node=selected$node_id[i],destination_id=lostlist[[i]])})),'work/validation/disconnected_destination_ids.csv',row.names=FALSE)
raw=fromJSON('raw/roads.geojson')$features
idx=match(e$id,as.character(raw$properties$DIGITAL_ROAD_ATLAS_LINE_ID));stopifnot(!anyNA(idx))
geometry=raw$geometry$coordinates[idx]
labels=paste0(seq_len(nrow(selected)),'. ',selected$roads)
png('report/rq1_key_locations.png',width=1600,height=1100,res=150)
layout(matrix(c(1,2),1,2),widths=c(1.5,1))
par(mar=c(4,4,4,1))
plot(n$lon,n$lat,type='n',asp=1/cos(49.83*pi/180),xlab='Longitude',ylab='Latitude',main='RQ1: key intersections in the model')
for(z in geometry)lines(z,col='#bbc3cc',lwd=.65)
points(s$lon,s$lat,pch=17,col='#1c5685',cex=1.1)
p=n[match(selected$node_id,n$id),]
colors=rep(c('#007c69','#bd432b'),2)
points(p$lon,p$lat,pch=21,bg=colors,cex=1.8)
text(p$lon,p$lat,labels=1:4,pos=4,cex=.9,font=2)
legend('topleft',c('Fire station','Highest betweenness in community','Greatest modelled loss in community'),pch=c(17,21,21),col=c('#1c5685','black','black'),pt.bg=c(NA,'#007c69','#bd432b'),cex=.65,bty='n')
par(mar=c(2,0,4,1));plot.new();title('How to read the map',adj=0)
y=.9
for(i in seq_len(nrow(selected))){words=c(paste0(i,'. ',selected$town[i]),strwrap(selected$roads[i],width=32),paste('Betweenness:',sprintf('%.4f',selected$betweenness[i])),paste('Destination points cut off:',selected$lost[i]));text(0,y,paste(words,collapse='\n'),adj=c(0,1),cex=.88);y=y-.21}
text(0,.03,'Two-way, distance-weighted model.\nHypothetical closure of a complete node.\nSource snapshot: 4 November 2026.',adj=c(0,0),cex=.72)
dev.off()
rows=vapply(seq_len(nrow(selected)),function(i){r=selected[i,];sprintf('| %s | %s | %s | %.4f | %d |',r$town,r$comparison,r$roads,r$betweenness,r$lost)},'')
writeLines(c('# RQ1 — Critical intersections and emergency access','',
'**Reyhan Reginald | Peachland–West Kelowna | Draft for group integration**','',
'**Research question:** Where are the most critical intersections that, if compromised by fire, would cause the greatest disruption to emergency vehicle access?','',
'## Method','',
'I used R to build a road network from the BC Digital Road Atlas. The network contained 2,545 nodes and 2,986 road segments. Nodes represent intersections, road ends and segment breaks; edges represent road segments weighted by length in metres. Roads were treated as two-way. The average number of distinct neighbours was 2.33, and the maximum was four, shared by 198 nodes. This average describes local connectivity; it does not by itself establish whether emergency access is adequate.','',
'I calculated normalized, distance-weighted node betweenness across the full network and ranked 928 intersections within Peachland and West Kelowna with at least three neighbours. Betweenness measures how often a node lies on shortest routes between other nodes; it is not a traffic count. I then removed each intersection and all its connecting road segments separately, and checked whether any of five fire stations could still reach 1,687 local-road destination points. The removed point itself was excluded from the loss count.','',
'## Results','',
'The table compares two types of important intersections in each community: those on the most shortest routes, and those whose closure cut off the most destination points from fire stations.','',
'| Community | Measure | Intersection | Betweenness | Destination points cut off |',
'|---|---|---|---:|---:|',rows,'',
'Hebert Road / Main Street / Paynter Road had the highest betweenness in the entire tested set (0.4034), but closing it disconnected no other destination points. Gates Road / Glenrosa Road caused the greatest modelled access loss: 71 points became unreachable from all five stations. Another 173 points required longer routes, with a maximum additional distance of 3.13 km. In Peachland, Princeton Avenue / Whinton Crescent had the greatest modelled loss, disconnecting 53 points.','',
'![Key intersections and fire stations](rq1_key_locations.png)','',
'**Figure 1.** Highest-betweenness and greatest-access-loss intersections in each community. These are simulated full-node closures in the selected network, not observed wildfire closures.','',
'## Interpretation and checks','',
'The results show that high betweenness alone did not identify the intersections whose closure caused the greatest loss of station access. Some intersections lie on many shortest routes but have alternatives; others connect fewer routes but are essential for reaching parts of the modelled network. Adding strata roads in a second run left the top three intersections in both overall rankings unchanged. The baseline and strata analyses were rerun on 4 December 2026 using the original 4 November inputs, and key access counts were independently recomputed from the exported CSVs.','',
'## Limitations and conclusion','',
'These findings identify candidates for route-contingency review within a simplified network. They do not prove that a neighbourhood would be isolated in a real wildfire. The model omits one-way and turn restrictions, some road classes and routes outside the study boundary. A municipal planning document identifies Main Street and Dobbin Road as a one-way pair, so the centrality results around Main Street need a directed-network check. The City also lists forest-road evacuation alternatives for Glenrosa that the baseline excludes; their suitability for responding emergency vehicles has not been verified.','',
'Closing a complete node also differs from blocking only one road approach. Peachland documented a partial closure at Princeton/Whinton in 2024 that retained access through the other end of Whinton Crescent; that event is not equivalent to our simulation. Destination counts represent road points, not residents or whole neighbourhoods. Speeds, congestion and dispatch times were not modelled, so results describe distance and reachability rather than response times.','',
'Within these limits, Gates/Glenrosa and Princeton/Whinton warrant closer access-route review, while Hebert/Main/Paynter is a key shortest-path junction. Combining betweenness with closure consequences provides a more useful assessment than relying on centrality alone.','',
'## Sources and handoff','',
'- [BC Digital Road Atlas MPAR](https://catalogue.data.gov.bc.ca/dataset/digital-road-atlas-dra-master-partially-attributed-roads): road data; detailed preparation and station sources are in [the RQ1 method notes](../docs/methods.md).',
'- [Westbank Centre Revitalization Plan appendices, August 2011, p. 13](https://www.westkelownacity.ca/en/city-hall/resources/Documents/Westbank-Centre-Revitalization-Plan---Appendices.pdf): historical planning evidence for the Main/Dobbin one-way pair, not a verified current segment-level restriction dataset.',
'- [City of West Kelowna PDF maps and alternate evacuation routes](https://www.westkelownacity.ca/building-business-development/maps-and-gis/pdf-maps/): lists alternate routes beyond the baseline road selection.',
'- [District of Peachland, Whinton Crescent traffic impacts, 14 June 2024](https://www.peachland.ca/news/whinton-cres-traffic-impacts): partial closure and continued access through the north end.',
'',
'**Group check still required:** confirm that Q2–Q4 use the same node IDs, roads, station connections and destination definitions. Any travel-time model must document its speeds separately. No teammate results or agreement have been assumed.'),'report/RQ1_writeup.md')
writeLines(c('Rerun and export checks passed.','Baseline: 2545 nodes; 2986 edges; 928 candidates; 1687 destinations.',paste('Maximum-degree nodes:',sum(n$degree==max(n$degree))),'Baseline station distances reproduced within 1e-8 km.','Selected closure-loss counts reproduced from exported inputs.','Top three overall betweenness and loss identities unchanged with strata roads.','Road direction, out-of-boundary alternatives, legal turns and vehicle suitability remain unvalidated.'),'work/validation/checks.txt')
