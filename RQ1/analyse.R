# From the project folder, run: Rscript --vanilla RQ1/analyse.R
# Add --include-strata to repeat the analysis with strata roads included.
if(dir.exists("RQ1/raw")) setwd("RQ1")
suppressPackageStartupMessages(library(igraph))
library(jsonlite)
options(stringsAsFactors=FALSE)
expanded="--include-strata" %in% commandArgs(trailingOnly=TRUE)
out=if(expanded) "work/with_strata" else "work/baseline"
dir.create(out,showWarnings=FALSE,recursive=TRUE)
savecsv=function(x,name) write.csv(x,file.path(out,name),row.names=FALSE,na="")
readg=function(f) fromJSON(file.path("raw",f))
roads=readg("roads.geojson"); stopifnot(nrow(roads$features)==roads$totalFeatures)
prop=roads$features$properties; geo=roads$features$geometry$coordinates
endkey=function(x) sprintf("%.8f,%.8f",x[1],x[2])
edges=data.frame(from=sapply(geo,function(x) endkey(x[1,])),to=sapply(geo,function(x) endkey(x[nrow(x),])),id=as.character(prop$DIGITAL_ROAD_ATLAS_LINE_ID),street=prop$ROAD_NAME_FULL,class=prop$ROAD_CLASS,m=prop$FEATURE_LENGTH_M)
# Keep roads within the study window, including connections outside town boundaries.
# Only intersections and destinations inside the two towns are assessed.
inside=function(q) {a=q[1,];b=q[nrow(q),]; all(c(a[1],b[1])>= -119.81 & c(a[1],b[1])<= -119.515 & c(a[2],b[2])>=49.73 & c(a[2],b[2])<=49.93)}
use=which(edges$class %in% c("local","collector","arterial","freeway","highway","ramp","lane","yield","service",if(expanded) "strata") & prop$FEATURE_TYPE %in% c("Road","Bridge") & edges$m>0 & edges$from!=edges$to & sapply(geo,inside))
e=edges[use,]; lines=geo[use];stopifnot(!anyDuplicated(e$id))
ids=unique(c(e$from,e$to));xy=t(vapply(strsplit(ids,","),as.numeric,c(0,0)))
nodes=data.frame(id=ids,lon=xy[,1],lat=xy[,2],town=NA_character_)
mun=fromJSON("raw/municipalities.geojson",simplifyVector=FALSE)$features
ring=function(r){a=do.call(rbind,lapply(r,unlist));x=nodes$lon;y=nodes$lat;v=rep(FALSE,length(x));for(i in 2:nrow(a)){p=a[i-1,];q=a[i,];if(p[2]==q[2])next; v=xor(v,(p[2]>y)!=(q[2]>y) & x < (q[1]-p[1])*(y-p[2])/(q[2]-p[2])+p[1])};v}
for(f in mun){nm=f$properties$ADMIN_AREA_ABBREVIATION;if(!nm %in% c("Peachland","West Kelowna"))next; polys=f$geometry$coordinates;if(f$geometry$type=="Polygon")polys=list(polys);for(poly in polys){v=ring(poly[[1]]);if(length(poly)>1)for(h in poly[-1])v=v & !ring(h);nodes$town[v]=nm}}
g0=graph_from_data_frame(e,directed=FALSE)
cc=components(g0);keep=names(cc$membership)[cc$membership==which.max(cc$csize)]
nodes=nodes[nodes$id %in% keep,];i=e$from %in% keep;e=e[i,];lines=lines[i]; rownames(e)=NULL
g=graph_from_data_frame(e,directed=FALSE,vertices=nodes)
deg=degree(simplify(g));bc=betweenness(g,directed=FALSE,weights=E(g)$m,normalized=TRUE)
street=function(v) paste(sort(unique(na.omit(e$street[e$from==v | e$to==v]))),collapse=" / ")
candidate=nodes$id[!is.na(nodes$town) & deg[nodes$id]>=3]
targets=intersect(nodes$id[!is.na(nodes$town)],unique(c(e$from[e$class=="local"],e$to[e$class=="local"])))
# Place each fire station on the road named in its address.
# Connect it to both ends of that segment using the distance along the road.
lonm=111320*cos(49.83*pi/180); latm=111200
stfiles=Sys.glob("raw/station_*.json");sn=c("3rd St","Old Okanagan Hwy","Anders Rd","Westlake Rd","Gates Rd")
stopifnot(length(stfiles)==5)
stations=list();access=data.frame()
for(j in seq_along(stfiles)){
 f=fromJSON(stfiles[j])$features; p=as.numeric(f$geometry$coordinates[[1]])
 idx=which(tolower(e$street)==tolower(sn[j]));stopifnot(length(idx)>0)
 proj=function(i){z=sweep(sweep(lines[[i]],2,p),2,c(lonm,latm),"*");a=z[-nrow(z),,drop=FALSE];d=z[-1,,drop=FALSE]-a; mag=rowSums(d*d); t=pmin(1,pmax(0,-rowSums(a*d)/pmax(mag,1e-12)));gap=sqrt(rowSums((a+t*d)^2)); k=which.min(gap);lens=sqrt(mag);c(gap[k],(sum(head(lens,k-1))+lens[k]*t[k])/sum(lens))}
 pr=t(sapply(idx,proj));k=which.min(pr[,1]); i=idx[k];frac=pr[k,2]; sid=paste0("S",sub(".*station_([0-9]+).json","\\1",stfiles[j]))
 stations[[j]]=data.frame(station=sid,address=f$properties$fullAddress,score=f$properties$score,lon=p[1],lat=p[2],road_id=e$id[i],offset_m=round(pr[k,1],1),from=e$from[i],to=e$to[i],fraction=frac)
 access=rbind(access,data.frame(from=sid,to=c(e$from[i],e$to[i]),m=e$m[i]*c(frac,1-frac)))
}
st=do.call(rbind,stations);stopifnot(all(st$offset_m<200))
# SOURCE lets us find the shortest route from any of the five stations at once.
# Station links allow travel out only, so routes cannot take shortcuts through a station.
arcs=rbind(e[,c("from","to","m")],setNames(e[,c("to","from","m")],c("from","to","m")),access,data.frame(from="SOURCE",to=st$station,m=0))
gr=graph_from_data_frame(arcs,directed=TRUE)
distat=function(h,t) as.numeric(distances(h,v="SOURCE",to=t,mode="out",weights=E(h)$m))
base=distat(gr,targets);stopifnot(all(is.finite(base)))
impact=t(vapply(candidate,function(v){h=delete_vertices(gr,v);ok=targets!=v;delta=distat(h,targets[ok])-base[ok];finite=is.finite(delta);stopifnot(all(delta[finite]> -1e-6));c(lost=sum(!finite),detoured=sum(delta[finite]>1),total_extra_km=sum(pmax(0,delta[finite]))/1000,max_extra_km=max(c(0,delta[finite]))/1000)},numeric(4)))
res=data.frame(node_id=candidate,roads=sapply(candidate,street),town=nodes$town[match(candidate,nodes$id)],degree=unname(deg[candidate]),betweenness=unname(bc[candidate]),impact,row.names=NULL)
res$bc_rank=rank(-res$betweenness,ties.method="min");res=res[order(-res$lost,-res$total_extra_km,res$node_id),];res$impact_order=seq_len(nrow(res))
nodes$degree=unname(deg[nodes$id]);nodes$betweenness=unname(bc[nodes$id]);nodes$is_target=nodes$id %in% targets
savecsv(res,"intersection_tests.csv");savecsv(nodes,"nodes.csv");savecsv(e,"edges.csv");savecsv(st,"stations.csv")
savecsv(data.frame(id=targets,nearest_station_baseline_km=base/1000),"baseline_access.csv")
capture.output(print(list(raw_count=nrow(edges),included_roads_before_component=length(use),excluded_vertices_outside_main_component=length(ids)-nrow(nodes),nodes=nrow(nodes),segments=nrow(e),intersections_tested=nrow(res),destinations=length(targets),average_distinct_neighbours=mean(deg),max_degree=max(deg),max_degree_nodes=names(deg)[deg==max(deg)],station_snaps=st[,c("address","offset_m")],largest_BC=head(res[order(res$bc_rank),],5),largest_impacts=head(res,6))),file=file.path(out,"run_summary.txt"))
writeLines(capture.output(sessionInfo()),file.path(out,"R_session.txt"))
savecsv(res[order(res$bc_rank,res$node_id),],"betweenness_ranked.csv")
# Run prepare_report.R after both analyses to create the report and map.
