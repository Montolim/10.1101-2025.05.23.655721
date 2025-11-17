## importing libraries
library(Hmisc)
library(corrplot)
library(MASS)
library(psych)
library(igraph)
library(DescTools)

## setting up variables, creating matrices for saving the graph data

#vector with subjects
subjects = c('sub-010005', 'sub-010010', 'sub-010015', 'sub-010016', 'sub-010017', 'sub-010019', 'sub-010020', 'sub-010022', 'sub-010024', 'sub-010027', 'sub-010029', 'sub-010030', 'sub-010031', 'sub-010032', 'sub-010033', 'sub-010034', 'sub-010040', 'sub-010056', 'sub-010062', 'sub-010066', 'sub-010069', 'sub-010070', 'sub-010072', 'sub-010074', 'sub-010076', 'sub-010077', 'sub-010084', 'sub-010100', 'sub-010126', 'sub-010136', 'sub-010137', 'sub-010163', 'sub-010168', 'sub-010183', 'sub-010191', 'sub-010192', 'sub-010197', 'sub-010201', 'sub-010202', 'sub-010203', 'sub-010207', 'sub-010213', 'sub-010214', 'sub-010218', 'sub-010220', 'sub-010224', 'sub-010226', 'sub-010228', 'sub-010229', 'sub-010253', 'sub-010256', 'sub-010269', 'sub-010270', 'sub-010304', 'sub-010310', 'sub-010313', 'sub-010316', 'sub-010318', 'sub-010321')
i = 1

#matrices for saving sparsity-specific data
graph_summary = matrix(, nrow = 59, ncol = 52)
rownames(graph_summary) = subjects
colnames(graph_summary) = c('mean_cluster_coeff', 'avg_nodal_eff', 'global_eff', 'modularity', 'B_VMPFC_cluster_coeff', 'DR_cluster_coeff', 'L_DMPFC_cluster_coeff', 'L_IPL_1_cluster_coeff', 'L_IPL_2_cluster_coeff', 'L_LC_cluster_coeff', 'L_MTG_1_cluster_coeff', 'L_MTG_2_cluster_coeff', 'R_IPL_cluster_coeff', 'R_LC_cluster_coeff', 'R_STG_cluster_coeff', 'VTA_cluster_coeff', 'B_VMPFC_betw_centr', 'DR_betw_centr', 'L_DMPFC_betw_centr', 'L_IPL_1_betw_centr', 'L_IPL_2_betw_centr', 'L_LC_betw_centr', 'L_MTG_1_betw_centr', 'L_MTG_2_betw_centr', 'R_IPL_betw_centr', 'R_LC_betw_centr', 'R_STG_betw_centr', 'VTA_betw_centr', 'B_VMPFC_nodal_eff', 'DR_nodal_eff', 'L_DMPFC_nodal_eff', 'L_IPL_1_nodal_eff', 'L_IPL_2_nodal_eff', 'L_LC_nodal_eff', 'L_MTG_1_nodal_eff', 'L_MTG_2_nodal_eff', 'R_IPL_nodal_eff', 'R_LC_nodal_eff', 'R_STG_nodal_eff', 'VTA_nodal_eff', 'B_VMPFC_strength', 'DR_strength', 'L_DMPFC_strength', 'L_IPL_1_strength', 'L_IPL_2_strength', 'L_LC_strength', 'L_MTG_1_strength', 'L_MTG_2_strength', 'R_IPL_strength', 'R_LC_strength', 'R_STG_strength', 'VTA_strength')

## start of the between-subject loop

for (subject in subjects) {
  
  ## reading in the structural connectivity matrix
  path <- 'C:/Users/noradrenameme/example_path/diff'
  doc <-  file.path(path, subject, paste0(subject, '_sconn.csv'))
  conn_matrix_orig <- read.csv(doc, header = FALSE)

  current_conn_sparsity <- as.matrix(conn_matrix_orig, nrow = 12, ncol = 12)
  
  current_network <- graph_from_adjacency_matrix(current_conn_sparsity, mode = "undirected", weighted = TRUE, diag = FALSE)
  V(current_network)$label <- c('B_VMPFC', 'DR', 'L_DMPFC', 'L_IPL_1', 'L_IPL_2', 'L_LC', 'L_MTG_1', 'L_MTG_2', 'R_IPL', 'R_LC', 'R_STG', 'VTA')
  V(current_network)$name <- V(current_network)$label
    
  current_inverse_conn_sparsity <- 1/current_conn_sparsity
  current_inverse_conn_sparsity <- replace(current_inverse_conn_sparsity, current_inverse_conn_sparsity == Inf, 0)
  current_inverse_conn_sparsity <- round(current_inverse_conn_sparsity, 5)
  current_inverse_network <- graph_from_adjacency_matrix(current_inverse_conn_sparsity, mode = "undirected", weighted = TRUE, diag = FALSE)
  
  # mean clustering coefficient
  graph_summary[i, 1] <- round(mean(transitivity(current_network, type="weighted", isolates = "zero")), 3)
    
  # average nodal efficiency
  graph_summary[i, 2] <- round(average_local_efficiency(current_inverse_network, weights = NULL),3)
  
  # global efficiency
  graph_summary[i, 3] <- round(global_efficiency(current_inverse_network, weights = NULL, directed = FALSE), 3)
  
  # modularity
  network_modularity <- cluster_leiden(current_network, objective_function = c("modularity"), weights = NULL, resolution = 1, beta = 0.01, initial_membership = NULL, n_iterations = 10000)
  graph_summary[i, 4] <- round(modularity(current_network, network_modularity$membership),3)
  
# nodal clustering coefficient
  graph_summary[i, 5] <- round(transitivity(current_network, v = V(current_network), type = "weighted", isolates = "NaN"),3)[1]
  graph_summary[i, 6] <- round(transitivity(current_network, v = V(current_network), type = "weighted", isolates = "NaN"),3)[2]
  graph_summary[i, 7] <- round(transitivity(current_network, v = V(current_network), type = "weighted", isolates = "NaN"),3)[3]
  graph_summary[i, 8] <- round(transitivity(current_network, v = V(current_network), type = "weighted", isolates = "NaN"),3)[4]
  graph_summary[i, 9] <- round(transitivity(current_network, v = V(current_network), type = "weighted", isolates = "NaN"),3)[5]
  graph_summary[i, 10] <- round(transitivity(current_network, v = V(current_network), type = "weighted", isolates = "NaN"),3)[6]
  graph_summary[i, 11] <- round(transitivity(current_network, v = V(current_network), type = "weighted", isolates = "NaN"),3)[7]
  graph_summary[i, 12] <- round(transitivity(current_network, v = V(current_network), type = "weighted", isolates = "NaN"),3)[8]
  graph_summary[i, 13] <- round(transitivity(current_network, v = V(current_network), type = "weighted", isolates = "NaN"),3)[9]
  graph_summary[i, 14] <- round(transitivity(current_network, v = V(current_network), type = "weighted", isolates = "NaN"),3)[10]
  graph_summary[i, 15] <- round(transitivity(current_network, v = V(current_network), type = "weighted", isolates = "NaN"),3)[11]
  graph_summary[i, 16] <- round(transitivity(current_network, v = V(current_network), type = "weighted", isolates = "NaN"),3)[12]
  
  # nodal betweenness centrality
  graph_summary[i, 17] <- round(betweenness(current_inverse_network, v = V(current_inverse_network), normalized = FALSE), 3)[1]
  graph_summary[i, 18] <- round(betweenness(current_inverse_network, v = V(current_inverse_network), normalized = FALSE), 3)[2]
  graph_summary[i, 19] <- round(betweenness(current_inverse_network, v = V(current_inverse_network), normalized = FALSE), 3)[3]
  graph_summary[i, 20] <- round(betweenness(current_inverse_network, v = V(current_inverse_network), normalized = FALSE), 3)[4]
  graph_summary[i, 21] <- round(betweenness(current_inverse_network, v = V(current_inverse_network), normalized = FALSE), 3)[5]
  graph_summary[i, 22] <- round(betweenness(current_inverse_network, v = V(current_inverse_network), normalized = FALSE), 3)[6]
  graph_summary[i, 23] <- round(betweenness(current_inverse_network, v = V(current_inverse_network), normalized = FALSE), 3)[7]
  graph_summary[i, 24] <- round(betweenness(current_inverse_network, v = V(current_inverse_network), normalized = FALSE), 3)[8]
  graph_summary[i, 25] <- round(betweenness(current_inverse_network, v = V(current_inverse_network), normalized = FALSE), 3)[9]
  graph_summary[i, 26] <- round(betweenness(current_inverse_network, v = V(current_inverse_network), normalized = FALSE), 3)[10]
  graph_summary[i, 27] <- round(betweenness(current_inverse_network, v = V(current_inverse_network), normalized = FALSE), 3)[11]
  graph_summary[i, 28] <- round(betweenness(current_inverse_network, v = V(current_inverse_network), normalized = FALSE), 3)[12]
  
  # nodal efficiency
  graph_summary[i, 29] <- round(local_efficiency(current_inverse_network), 3)[1]
  graph_summary[i, 30] <- round(local_efficiency(current_inverse_network), 3)[2]
  graph_summary[i, 31] <- round(local_efficiency(current_inverse_network), 3)[3]
  graph_summary[i, 32] <- round(local_efficiency(current_inverse_network), 3)[4]
  graph_summary[i, 33] <- round(local_efficiency(current_inverse_network), 3)[5]
  graph_summary[i, 34] <- round(local_efficiency(current_inverse_network), 3)[6]
  graph_summary[i, 35] <- round(local_efficiency(current_inverse_network), 3)[7]
  graph_summary[i, 36] <- round(local_efficiency(current_inverse_network), 3)[8]
  graph_summary[i, 37] <- round(local_efficiency(current_inverse_network), 3)[9]
  graph_summary[i, 38] <- round(local_efficiency(current_inverse_network), 3)[10]
  graph_summary[i, 39] <- round(local_efficiency(current_inverse_network), 3)[11]
  graph_summary[i, 40] <- round(local_efficiency(current_inverse_network), 3)[12]
  
  # nodal strength
  graph_summary[i, 41] <- round(strength(current_network, vids = V(current_network)), 3)[1]
  graph_summary[i, 42] <- round(strength(current_network, vids = V(current_network)), 3)[2]
  graph_summary[i, 43] <- round(strength(current_network, vids = V(current_network)), 3)[3]
  graph_summary[i, 44] <- round(strength(current_network, vids = V(current_network)), 3)[4]
  graph_summary[i, 45] <- round(strength(current_network, vids = V(current_network)), 3)[5]
  graph_summary[i, 46] <- round(strength(current_network, vids = V(current_network)), 3)[6]
  graph_summary[i, 47] <- round(strength(current_network, vids = V(current_network)), 3)[7]
  graph_summary[i, 48] <- round(strength(current_network, vids = V(current_network)), 3)[8]
  graph_summary[i, 49] <- round(strength(current_network, vids = V(current_network)), 3)[9]
  graph_summary[i, 50] <- round(strength(current_network, vids = V(current_network)), 3)[10]
  graph_summary[i, 51] <- round(strength(current_network, vids = V(current_network)), 3)[11]
  graph_summary[i, 52] <- round(strength(current_network, vids = V(current_network)), 3)[12]
  
  ## increasing the index for the next subject
  i = i + 1
}

## replacing "NaN" with zeroes to make AUC calculations possible
graph_summary <- replace(graph_summary, graph_summary == "NaN", 0)

## Saving the matrices summarising results for each threshold and AUC
write.table(graph_summary, file.path(path, 'graph_summary.txt'), col.names = TRUE, row.names = TRUE, sep = '\t')

## Visualisation purposes only
#Exemplary line: corrplot(conn_matrix_orig, method="number", col.lim = c(0,1))
