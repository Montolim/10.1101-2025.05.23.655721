library(readxl)
library(permuco)

data <- as.matrix(graph_summary_alex_age, nrow = 59, ncol = 59)
  
results <- matrix(, nrow = 52, ncol = 8)
  
st_index = 1
  
for (col in 2:53) {
    
    # running permutation model
    
    current_model <- lmperm(data[, col] ~ as.double(TAS_Identification) + as.character(Age) + as.character(Gender), data = graph_summary_alex_age, type='permutation')
    
    t_value <- round(current_model$table$`t value`[2], 2)
    p_value <- round(current_model$table$`resampled Pr(>|t|)`[2], 4)
    
    results[st_index, 1] <- t_value
    results[st_index, 2] <- p_value
    
    current_model <- lmperm(data[, col] ~ as.double(TAS_Describing) + as.character(Age) + as.character(Gender), data = graph_summary_alex_age, type='permutation')
    
    t_value <- round(current_model$table$`t value`[2], 2)
    p_value <- round(current_model$table$`resampled Pr(>|t|)`[2], 4)
    
    results[st_index, 3] <- t_value
    results[st_index, 4] <- p_value
    
    current_model <- lmperm(data[, col] ~ as.double(TAS_ExternalThinking) + as.character(Age) + as.character(Gender), data = graph_summary_alex_age, type='permutation')
    
    t_value <- round(current_model$table$`t value`[2], 2)
    p_value <- round(current_model$table$`resampled Pr(>|t|)`[2], 4)
    
    results[st_index, 5] <- t_value
    results[st_index, 6] <- p_value
    
    current_model <- lmperm(data[, col] ~ as.double(TAS_OverallScore) + as.character(Age) + as.character(Gender), data = graph_summary_alex_age, type='permutation')
    
    t_value <- round(current_model$table$`t value`[2], 2)
    p_value <- round(current_model$table$`resampled Pr(>|t|)`[2], 4)
    
    results[st_index, 7] <- t_value
    results[st_index, 8] <- p_value
    
    st_index = st_index +1
}
  
write.table(results, 'C:/Users/noradrenameme/exapmle_path/graph_statistics.txt', sep = '\t')



              