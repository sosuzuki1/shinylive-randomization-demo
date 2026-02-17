# R/mod_results.R

mod_results_ui <- function(id) {
  ns <- NS(id)
  tagList(
    h3("Allocation Results"),
    downloadButton(ns("download_csv"), "Download CSV"),
    hr(),
    tabsetPanel(
      tabPanel("Table", tableOutput(ns("table"))),
      tabPanel("Summary", verbatimTextOutput(ns("summary")))
    )
  )
}

mod_results_server <- function(id, input_vals) {
  moduleServer(id, function(input, output, session) {
    ns <- session$ns
    
    # Reactive: Generate Allocation Table
    allocation_data <- reactive({
      req(input_vals()) # Wait for generate button
      params <- input_vals()
      
      # Basic validation
      validate(
        need(length(params$block_sizes) > 0, "Please enter block sizes."),
        need(length(params$allocation_ratio) > 0, "Please enter allocation ratio."),
        need(length(params$groups) > 0, "Please enter group names."),
        need(sum(params$allocation_ratio) > 0, "Allocation ratio sum must be > 0."),
        need(length(params$groups) == length(params$allocation_ratio), "Number of groups must match allocation ratio length.")
      )
      
      tryCatch({
        generate_randomization_list(
          n_total = params$n_total,
          block_sizes = params$block_sizes,
          allocation_ratio = params$allocation_ratio,
          groups = params$groups,
          strata_list = params$strata_list,
          seed = params$seed
        )
      }, error = function(e) {
        showNotification(paste("Error:", e$message), type = "error")
        return(NULL)
      })
    })
    
    output$table <- renderTable({
      req(allocation_data())
      allocation_data()
    })
    
    output$summary <- renderPrint({
      req(allocation_data())
      df <- allocation_data()
      cat("Total Subjects:", nrow(df), "\n\n")
      
      cat("--- Counts by Treatment ---\n")
      print(table(df$Treatment))
      
      if ("Stratum" %in% names(df) && length(unique(df$Stratum)) > 1) {
        cat("\n--- Counts by Stratum ---\n")
        print(table(df$Stratum))
        
        cat("\n--- Counts by Stratum and Treatment ---\n")
        print(table(df$Stratum, df$Treatment))
      }
    })
    
    output$download_csv <- downloadHandler(
      filename = function() {
        paste("randomization_list_", format(Sys.time(), "%Y%m%d_%H%M%S"), ".csv", sep = "")
      },
      content = function(file) {
        req(allocation_data())
        write.csv(allocation_data(), file, row.names = FALSE)
      }
    )
  })
}
