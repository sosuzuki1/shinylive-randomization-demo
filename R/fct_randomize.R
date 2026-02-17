#' Generate Randomization List
#'
#' @param n_total Total number of subjects (target, though function may generate slightly more to fill blocks)
#' @param block_sizes Vector of integer block sizes (e.g., c(2, 4))
#' @param allocation_ratio Vector of integers representing ratio (e.g., c(1, 1) for 1:1)
#' @param groups Vector of group names (e.g. c("Treatment", "Control")). Must match length of allocation_ratio.
#' @param strata_list Named list of factor levels (e.g. list(Sex = c("M", "F"), Age = c("<65", ">=65")))
#' @param seed Integer seed for reproducibility
#'
#' @return A data frame with randomization list
#' @export
generate_randomization_list <- function(n_total, block_sizes, allocation_ratio, groups, strata_list, seed) {
  set.seed(seed)
  
  # Validation
  if (length(allocation_ratio) != length(groups)) {
    stop("Length of allocation_ratio and groups must match.")
  }
  
  # Expand strata combinations
  if (length(strata_list) > 0) {
    strata_grid <- expand.grid(strata_list)
    # Create a string representation of stratum for easier handling
    strata_grid$StratumID <- apply(strata_grid, 1, paste, collapse = "-")
  } else {
    strata_grid <- data.frame(StratumID = "All")
  }
  
  # Basic Block Generator Function
  generate_block <- function(b_size, ratio, grps) {
    total_units <- sum(ratio)
    if (b_size %% total_units != 0) return(NULL) # Block size must be multiple of total ratio units
    
    units_per_group <- (b_size / total_units) * ratio
    block <- rep(grps, times = units_per_group)
    sample(block) # Shuffle
  }
  
  # Calculate approx N per stratum (naive equal distribution assumption for generation limit, but we should generate enough)
  # In dynamic allocation we don't know N per stratum.
  # For static list generation, we usually generate enough blocks to cover a realistic max per stratum or fixed N per stratum.
  # Here, user inputs "Total N", which implies total across all strata? Or per stratum?
  # Usually "Total N" is the target for the whole trial.
  # However, for a blocked randomization list to be pre-generated, we often generate "enough" blocks for each stratum.
  # Let's generate enough to cover n_total in *each* stratum to be safe, or a reasonable upper bound.
  # If n_total is global, we don't know split. Let's assume worst case: all subjects in one stratum.
  # So we generate n_total (rounded up to block size) for EACH stratum.
  
  all_strata_res <- list()
  
  for (i in seq_len(nrow(strata_grid))) {
    current_stratum <- strata_grid[i, , drop = FALSE]
    stratum_id <- current_stratum$StratumID
    
    # Generate sequence for this stratum
    # Valid block sizes for this allocation ratio
    valid_blocks <- block_sizes[block_sizes %% sum(allocation_ratio) == 0]
    if (length(valid_blocks) == 0) stop("No valid block sizes for the given allocation ratio.")
    
    generated_n <- 0
    stratum_allocs <- character(0)
    stratum_blocks <- integer(0)
    block_num <- 0
    
    while (generated_n < n_total) {
      bs <- sample(valid_blocks, 1)
      blk <- generate_block(bs, allocation_ratio, groups)
      
      stratum_allocs <- c(stratum_allocs, blk)
      block_num <- block_num + 1
      stratum_blocks <- c(stratum_blocks, rep(block_num, length(blk)))
      generated_n <- generated_n + length(blk)
    }
    
    # Create DF for this stratum
    temp_df <- data.frame(
      Stratum = stratum_id,
      BlockID = stratum_blocks,
      BlockSize = rep(diff(c(0, which(diff(stratum_blocks) != 0), length(stratum_blocks))), times = diff(c(0, which(diff(stratum_blocks) != 0), length(stratum_blocks)))), # Simplified block size tracking could be better but this works if we reconstruct
      Treatment = stratum_allocs,
      stringsAsFactors = FALSE
    )
    
    # Combine with stratum factors
    # current_stratum excluding StratumID
    vars <- setdiff(names(current_stratum), "StratumID")
    if (length(vars) > 0) {
      for (v in vars) {
        temp_df[[v]] <- current_stratum[[v]]
      }
    }
    
    all_strata_res[[i]] <- temp_df
  }
  
  final_df <- do.call(rbind, all_strata_res)
  
  # Add Subject ID (Base R)
  # Calculate WithinStratumSeq
  final_df$WithinStratumSeq <- ave(as.numeric(row.names(final_df)), final_df$Stratum, FUN = seq_along)
  
  return(final_df)
}
