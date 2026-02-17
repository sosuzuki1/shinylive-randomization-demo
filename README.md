# Clinical Trial Randomization App (Stratified Block Randomization)

A Shiny application for generating stratified block randomization lists for clinical trials. This app runs entirely in the browser using [Shinylive](https://github.com/posit-dev/shinylive-r) technology, meaning no R server is required for deployment.

## Features

*   **Stratified Randomization**: Supports multiple stratification factors (e.g., Sex, Age, Severity).
*   **Block Randomization**: Configurable block sizes (e.g., 2, 4) to ensure balanced allocation within strata.
*   **Dynamic Allocation Ratio**: Supports various allocation ratios (e.g., 1:1, 2:1, 1:1:1).
*   **Reproducibility**: Seed-based generation allows for reproducing the exact same randomization list.
*   **Export**: Download the generated list as a CSV file.
*   **Serverless**: Exported to WebAssembly, capable of running on static hosting services like GitHub Pages.

## Demo

You can try the application directly in your browser: [Link to your GitHub Pages URL]
*(Replace this with your actual GitHub Pages URL after deployment: `https://<username>.github.io/<repo-name>/`)*

## How to Run Locally

### Option 1: Using R (Standard Shiny App)
1.  Clone this repository.
2.  Open `app.R` in RStudio.
3.  Click "Run App".

### Option 2: Running the Exported WebAssembly Version
The exported app is located in the `docs/` folder. Due to browser security restrictions, you cannot open `index.html` directly from your file system. You must run a local server.

**Using R:**
```r
httpuv::runStaticServer("docs/")
```

**Using Python:**
```bash
python -m http.server --directory docs 8000
# Then open http://localhost:8000
```

## Deployment

### Deploying to GitHub Pages
1.  Push this repository to GitHub.
2.  Go to **Settings** > **Pages** in your repository.
3.  Under **Source**, select **Deploy from a branch**.
4.  Select the **main** branch and the **/docs** folder.
5.  Click **Save**.
6.  Your app will be live at `https://<username>.github.io/<repo-name>/`.

### Sharing via Zip
If you send the `docs/` folder as a zip file, the recipient must run a local web server (as described in "How to Run Locally") to view it. Double-clicking `index.html` will **not** work.

## Technology Stack

*   **R**: Core logic and UI.
*   **Shiny**: Web application framework.
*   **Shinylive**: Export tool for running Shiny in WebAssembly.
*   **Bootstrap 5**: UI styling (via `bslib`).

## License

[MIT License](LICENSE) (Optional: Add a LICENSE file if you wish)
