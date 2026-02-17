# app.R
source("global.R")

ui <- fluidPage(
  titlePanel("Clinical Trial Randomization"),
  
  sidebarLayout(
    sidebarPanel(
      mod_inputs_ui("inputs_ui_1")
    ),
    
    mainPanel(
      mod_results_ui("results_ui_1")
    )
  )
)

server <- function(input, output, session) {
  # Call modules
  input_vals <- mod_inputs_server("inputs_ui_1")
  
  # Pass inputs to results module (logic will be mainly in results or a separate reactive expression)
  mod_results_server("results_ui_1", input_vals)
}

shinyApp(ui = ui, server = server)
