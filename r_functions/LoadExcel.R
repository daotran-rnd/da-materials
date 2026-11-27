#' @title Load spreadsheets 
#' 
#' @description Reads every sheet from a Excel file (xlsx., xls., and also csv.) and assigns each to  
#' global environment as a standalone dataframe named after the sheet.
#' @author daotq
#'
#' @param file_path Character. The path to the .xlsx, .xls, or csv. file.
#' @return Invisibly returns a character vector of the processed sheet names.
#' @export

LoadExcel <- function(file_path) {
  
  # Setup environment
  if (!require("pacman")) install.packages("pacman")
  pacman::p_load(readxl, readr, purrr, tools)
  
  # Validation
  if (!file.exists(file_path)) {
    stop(paste("Error: File not found at", file_path), call. = FALSE)
  }
  
  file_ext <- tolower(tools::file_ext(file_path))
  
  # Case 1: CSV file
  if (file_ext == "csv") {
    message("--- Starting CSV Data Import ---")
    message(paste("File:", basename(file_path)))
    
    data <- readr::read_csv(file_path, show_col_types = FALSE)
    base_name <- tools::file_path_sans_ext(basename(file_path))
    var_name <- tolower(make.names(base_name))
    
    assign(var_name, data, envir = .GlobalEnv)
    message(paste0("Successfully imported CSV [", basename(file_path), "] as object: ", var_name))
    message("--- Import Complete ---")
    
    return(invisible(var_name))
  }
  
  # Case 2: Excel file (.xlsx / .xls)
  if (file_ext %in% c("xlsx", "xls")) {
    all_sheets <- readxl::excel_sheets(file_path)
    
    message("--- Starting Excel Data Import ---")
    message(paste("File:", basename(file_path)))
    message(paste("Total sheets found:", length(all_sheets)))
    
    purrr::walk(all_sheets, function(sheet) {
      data <- readxl::read_excel(file_path, sheet = sheet)
      var_name <- tolower(make.names(sheet))
      
      assign(var_name, data, envir = .GlobalEnv)
      message(paste0("Successfully imported sheet [", sheet, "] as object: ", var_name))
    })
    
    message("--- Import Complete ---")
    return(invisible(all_sheets))
  }
  
  # Unsupported extension
  stop(paste0("Error: Unsupported file extension '.", file_ext, "'. Use .csv, .xls, or .xlsx."), call. = FALSE)
}
