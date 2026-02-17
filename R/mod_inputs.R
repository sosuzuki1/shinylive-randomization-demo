# R/mod_inputs.R

mod_inputs_ui <- function(id) {
  ns <- NS(id)
  tagList(
    h3("Settings"),
    wellPanel(
      numericInput(ns("n_total"), "Total Sample Size (Target)", value = 100, min = 1),
      textInput(ns("block_sizes"), "Block Sizes (comma separated, e.g. 2,4)", value = "2, 4"),
      textInput(ns("allocation_ratio"), "Allocation Ratio (e.g. 1:1 or 1,1)", value = "1:1"),
      textInput(ns("group_names"), "Group Names (comma separated)", value = "Treatment, Control"),
      numericInput(ns("seed"), "Random Seed", value = 12345),
      hr(),
      h4("Stratification Factors"),
      p("Enter factor name and levels (comma separated)."),
      uiOutput(ns("strata_ui")),
      actionButton(ns("add_strata"), "Add Factor", icon = icon("plus")),
      actionButton(ns("remove_strata"), "Remove Factor", icon = icon("minus")),
      hr(),
      actionButton(ns("generate"), "Generate Allocation", class = "btn-primary", width = "100%")
    )
  )
}

mod_inputs_server <- function(id) {
  moduleServer(id, function(input, output, session) {
    ns <- session$ns
    
    # Track number of strata
    factors <- reactiveValues(count = 0)
    
    observeEvent(input$add_strata, {
      factors$count <- factors$count + 1
    })
    
    observeEvent(input$remove_strata, {
      if (factors$count > 0) factors$count <- factors$count - 1
    })
    
    output$strata_ui <- renderUI({
      count <- factors$count
      if (count == 0) return(NULL)
      
      lapply(1:count, function(i) {
        div(
          style = "border: 1px solid #ddd; padding: 10px; margin-bottom: 5px; border-radius: 5px;",
          textInput(ns(paste0("factor_name_", i)), paste("Factor", i, "Name"), value = paste("Factor", i)),
          textInput(ns(paste0("factor_levels_", i)), paste("Factor", i, "Levels (comma separated)"), value = "Level A, Level B")
        )
      })
    })
    
    # Gather inputs on generate
    eventReactive(input$generate, {
      # Parse Block Sizes
      bs_str <- unlist(strsplit(input$block_sizes, "[, ]+"))
      bs <- as.integer(bs_str[!is.na(bs_str) & bs_str != ""])
      
      # Parse Allocation Ratio
      ar_str <- unlist(strsplit(input$allocation_ratio, "[:;, ]+")) # allow : or ,
      ar <- as.integer(ar_str[!is.na(ar_str) & ar_str != ""])
      
      # Parse Group Names
      gn_str <- unlist(strsplit(input$group_names, "[,]+"))
      gn <- trimws(gn_str[!is.na(gn_str) & gn_str != ""])
      
      # Parse Strata
      strata_list <- list()
      if (factors$count > 0) {
        for (i in 1:factors$count) {
          f_name <- input[[paste0("factor_name_", i)]]
          f_levels_str <- input[[paste0("factor_levels_", i)]]
          
          if (!is.null(f_name) && f_name != "" && !is.null(f_levels_str)) {
            f_levels <- trimws(unlist(strsplit(f_levels_str, ",")))
            f_levels <- f_levels[f_levels != ""]
            if (length(f_levels) > 0) {
              strata_list[[f_name]] <- f_levels
            }
          }
        }
      }
      
      list(
        n_total = input$n_total,
        block_sizes = bs,
        allocation_ratio = ar,
        groups = gn,
        strata_list = strata_list,
        seed = input$seed
      )
    })
  })
}
