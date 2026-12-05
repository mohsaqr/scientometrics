# Format the main table of a result for a manuscript

`result_format()` turns the main table of a result of a describing verb
into a formatted table, as a 'gt' table or as LaTeX to paste into a
manuscript. It answers how to put a result into a paper without
formatting it by hand.

Column names become headings (underscores read as spaces, a leading
`percent` as `%`, the first letter in capitals), text columns are put in
title case unless `case = "asis"`, whole numbers are written with
thousands separators and no decimals (years and ranks without
separators), other numbers with one decimal, and missing values as empty
cells. The result itself is not changed.

## Usage

``` r
result_format(
  x,
  n = NULL,
  format = c("gt", "latex"),
  case = c("title", "asis"),
  title = FALSE
)
```

## Arguments

- x:

  A `scientometrics_result`, the result of a describing verb.

- n:

  The number of rows to show, from the top: one whole number. Default
  `NULL`: all of them.

- format:

  `"gt"` (default) for a 'gt' table, or `"latex"` for its LaTeX.

- case:

  How names read, as in
  [`plot.scientometrics_result()`](https://pak.dynasite.org/scientometrics/reference/scientometrics_result.md):
  `"title"` (default) or `"asis"`.

- title:

  `TRUE` puts the result's title above the table. Default `FALSE`.

## Value

A `gt_tbl` object, or for `format = "latex"` one character string of
LaTeX.

Raises `scientometrics_bad_input` when `x` is not a result of a
describing verb, `n` is not a whole number of 1 or more, or `title` is
not `TRUE` or `FALSE`, and `scientometrics_missing_package` when gt is
not installed.

## See also

[`figure_save()`](https://pak.dynasite.org/scientometrics/reference/figure_save.md)
for the figures,
[`keyword_descriptives()`](https://pak.dynasite.org/scientometrics/reference/keyword_descriptives.md)
and the other describing verbs for the results.

## Examples

``` r
papers <- data.frame(
  SO = c("JOURNAL A", "JOURNAL A", "JOURNAL B"),
  PY = c(2020, 2020, 2021)
)
top <- source_descriptives(papers)
if (requireNamespace("gt", quietly = TRUE)) {
  table <- result_format(top)
  print(table)
}
#> <div id="hcssatdmah" style="padding-left:0px;padding-right:0px;padding-top:10px;padding-bottom:10px;overflow-x:auto;overflow-y:auto;width:auto;height:auto;">
#>   <style>#hcssatdmah table {
#>   font-family: system-ui, 'Segoe UI', Roboto, Helvetica, Arial, sans-serif, 'Apple Color Emoji', 'Segoe UI Emoji', 'Segoe UI Symbol', 'Noto Color Emoji';
#>   -webkit-font-smoothing: antialiased;
#>   -moz-osx-font-smoothing: grayscale;
#> }
#> 
#> #hcssatdmah thead, #hcssatdmah tbody, #hcssatdmah tfoot, #hcssatdmah tr, #hcssatdmah td, #hcssatdmah th {
#>   border-style: none;
#> }
#> 
#> #hcssatdmah p {
#>   margin: 0;
#>   padding: 0;
#> }
#> 
#> #hcssatdmah .gt_table {
#>   display: table;
#>   border-collapse: collapse;
#>   line-height: normal;
#>   margin-left: auto;
#>   margin-right: auto;
#>   color: #333333;
#>   font-size: 16px;
#>   font-weight: normal;
#>   font-style: normal;
#>   background-color: #FFFFFF;
#>   width: auto;
#>   border-top-style: solid;
#>   border-top-width: 2px;
#>   border-top-color: #A8A8A8;
#>   border-right-style: none;
#>   border-right-width: 2px;
#>   border-right-color: #D3D3D3;
#>   border-bottom-style: solid;
#>   border-bottom-width: 2px;
#>   border-bottom-color: #A8A8A8;
#>   border-left-style: none;
#>   border-left-width: 2px;
#>   border-left-color: #D3D3D3;
#> }
#> 
#> #hcssatdmah .gt_caption {
#>   padding-top: 4px;
#>   padding-bottom: 4px;
#> }
#> 
#> #hcssatdmah .gt_title {
#>   color: #333333;
#>   font-size: 125%;
#>   font-weight: initial;
#>   padding-top: 4px;
#>   padding-bottom: 4px;
#>   padding-left: 5px;
#>   padding-right: 5px;
#>   border-bottom-color: #FFFFFF;
#>   border-bottom-width: 0;
#> }
#> 
#> #hcssatdmah .gt_subtitle {
#>   color: #333333;
#>   font-size: 85%;
#>   font-weight: initial;
#>   padding-top: 3px;
#>   padding-bottom: 5px;
#>   padding-left: 5px;
#>   padding-right: 5px;
#>   border-top-color: #FFFFFF;
#>   border-top-width: 0;
#> }
#> 
#> #hcssatdmah .gt_heading {
#>   background-color: #FFFFFF;
#>   text-align: center;
#>   border-bottom-color: #FFFFFF;
#>   border-left-style: none;
#>   border-left-width: 1px;
#>   border-left-color: #D3D3D3;
#>   border-right-style: none;
#>   border-right-width: 1px;
#>   border-right-color: #D3D3D3;
#> }
#> 
#> #hcssatdmah .gt_bottom_border {
#>   border-bottom-style: solid;
#>   border-bottom-width: 2px;
#>   border-bottom-color: #D3D3D3;
#> }
#> 
#> #hcssatdmah .gt_col_headings {
#>   border-top-style: solid;
#>   border-top-width: 2px;
#>   border-top-color: #D3D3D3;
#>   border-bottom-style: solid;
#>   border-bottom-width: 2px;
#>   border-bottom-color: #D3D3D3;
#>   border-left-style: none;
#>   border-left-width: 1px;
#>   border-left-color: #D3D3D3;
#>   border-right-style: none;
#>   border-right-width: 1px;
#>   border-right-color: #D3D3D3;
#> }
#> 
#> #hcssatdmah .gt_col_heading {
#>   color: #333333;
#>   background-color: #FFFFFF;
#>   font-size: 100%;
#>   font-weight: normal;
#>   text-transform: inherit;
#>   border-left-style: none;
#>   border-left-width: 1px;
#>   border-left-color: #D3D3D3;
#>   border-right-style: none;
#>   border-right-width: 1px;
#>   border-right-color: #D3D3D3;
#>   vertical-align: bottom;
#>   padding-top: 5px;
#>   padding-bottom: 6px;
#>   padding-left: 5px;
#>   padding-right: 5px;
#>   overflow-x: hidden;
#> }
#> 
#> #hcssatdmah .gt_column_spanner_outer {
#>   color: #333333;
#>   background-color: #FFFFFF;
#>   font-size: 100%;
#>   font-weight: normal;
#>   text-transform: inherit;
#>   padding-top: 0;
#>   padding-bottom: 0;
#>   padding-left: 4px;
#>   padding-right: 4px;
#> }
#> 
#> #hcssatdmah .gt_column_spanner_outer:first-child {
#>   padding-left: 0;
#> }
#> 
#> #hcssatdmah .gt_column_spanner_outer:last-child {
#>   padding-right: 0;
#> }
#> 
#> #hcssatdmah .gt_column_spanner {
#>   border-bottom-style: solid;
#>   border-bottom-width: 2px;
#>   border-bottom-color: #D3D3D3;
#>   vertical-align: bottom;
#>   padding-top: 5px;
#>   padding-bottom: 5px;
#>   overflow-x: hidden;
#>   display: inline-block;
#>   width: 100%;
#> }
#> 
#> #hcssatdmah .gt_spanner_row {
#>   border-bottom-style: hidden;
#> }
#> 
#> #hcssatdmah .gt_group_heading {
#>   padding-top: 8px;
#>   padding-bottom: 8px;
#>   padding-left: 5px;
#>   padding-right: 5px;
#>   color: #333333;
#>   background-color: #FFFFFF;
#>   font-size: 100%;
#>   font-weight: initial;
#>   text-transform: inherit;
#>   border-top-style: solid;
#>   border-top-width: 2px;
#>   border-top-color: #D3D3D3;
#>   border-bottom-style: solid;
#>   border-bottom-width: 2px;
#>   border-bottom-color: #D3D3D3;
#>   border-left-style: none;
#>   border-left-width: 1px;
#>   border-left-color: #D3D3D3;
#>   border-right-style: none;
#>   border-right-width: 1px;
#>   border-right-color: #D3D3D3;
#>   vertical-align: middle;
#>   text-align: left;
#> }
#> 
#> #hcssatdmah .gt_empty_group_heading {
#>   padding: 0.5px;
#>   color: #333333;
#>   background-color: #FFFFFF;
#>   font-size: 100%;
#>   font-weight: initial;
#>   border-top-style: solid;
#>   border-top-width: 2px;
#>   border-top-color: #D3D3D3;
#>   border-bottom-style: solid;
#>   border-bottom-width: 2px;
#>   border-bottom-color: #D3D3D3;
#>   vertical-align: middle;
#> }
#> 
#> #hcssatdmah .gt_from_md > :first-child {
#>   margin-top: 0;
#> }
#> 
#> #hcssatdmah .gt_from_md > :last-child {
#>   margin-bottom: 0;
#> }
#> 
#> #hcssatdmah .gt_row {
#>   padding-top: 8px;
#>   padding-bottom: 8px;
#>   padding-left: 5px;
#>   padding-right: 5px;
#>   margin: 10px;
#>   border-top-style: solid;
#>   border-top-width: 1px;
#>   border-top-color: #D3D3D3;
#>   border-left-style: none;
#>   border-left-width: 1px;
#>   border-left-color: #D3D3D3;
#>   border-right-style: none;
#>   border-right-width: 1px;
#>   border-right-color: #D3D3D3;
#>   vertical-align: middle;
#>   overflow-x: hidden;
#> }
#> 
#> #hcssatdmah .gt_stub {
#>   color: #333333;
#>   background-color: #FFFFFF;
#>   font-size: 100%;
#>   font-weight: initial;
#>   text-transform: inherit;
#>   border-right-style: solid;
#>   border-right-width: 2px;
#>   border-right-color: #D3D3D3;
#>   padding-left: 5px;
#>   padding-right: 5px;
#> }
#> 
#> #hcssatdmah .gt_stub_row_group {
#>   color: #333333;
#>   background-color: #FFFFFF;
#>   font-size: 100%;
#>   font-weight: initial;
#>   text-transform: inherit;
#>   border-right-style: solid;
#>   border-right-width: 2px;
#>   border-right-color: #D3D3D3;
#>   padding-left: 5px;
#>   padding-right: 5px;
#>   vertical-align: top;
#> }
#> 
#> #hcssatdmah .gt_row_group_first td {
#>   border-top-width: 2px;
#> }
#> 
#> #hcssatdmah .gt_row_group_first th {
#>   border-top-width: 2px;
#> }
#> 
#> #hcssatdmah .gt_summary_row {
#>   color: #333333;
#>   background-color: #FFFFFF;
#>   text-transform: inherit;
#>   padding-top: 8px;
#>   padding-bottom: 8px;
#>   padding-left: 5px;
#>   padding-right: 5px;
#> }
#> 
#> #hcssatdmah .gt_first_summary_row {
#>   border-top-style: solid;
#>   border-top-color: #D3D3D3;
#> }
#> 
#> #hcssatdmah .gt_first_summary_row.thick {
#>   border-top-width: 2px;
#> }
#> 
#> #hcssatdmah .gt_last_summary_row {
#>   padding-top: 8px;
#>   padding-bottom: 8px;
#>   padding-left: 5px;
#>   padding-right: 5px;
#>   border-bottom-style: solid;
#>   border-bottom-width: 2px;
#>   border-bottom-color: #D3D3D3;
#> }
#> 
#> #hcssatdmah .gt_grand_summary_row {
#>   color: #333333;
#>   background-color: #FFFFFF;
#>   text-transform: inherit;
#>   padding-top: 8px;
#>   padding-bottom: 8px;
#>   padding-left: 5px;
#>   padding-right: 5px;
#> }
#> 
#> #hcssatdmah .gt_first_grand_summary_row {
#>   padding-top: 8px;
#>   padding-bottom: 8px;
#>   padding-left: 5px;
#>   padding-right: 5px;
#>   border-top-style: double;
#>   border-top-width: 6px;
#>   border-top-color: #D3D3D3;
#> }
#> 
#> #hcssatdmah .gt_last_grand_summary_row_top {
#>   padding-top: 8px;
#>   padding-bottom: 8px;
#>   padding-left: 5px;
#>   padding-right: 5px;
#>   border-bottom-style: double;
#>   border-bottom-width: 6px;
#>   border-bottom-color: #D3D3D3;
#> }
#> 
#> #hcssatdmah .gt_striped {
#>   background-color: rgba(128, 128, 128, 0.05);
#> }
#> 
#> #hcssatdmah .gt_table_body {
#>   border-top-style: solid;
#>   border-top-width: 2px;
#>   border-top-color: #D3D3D3;
#>   border-bottom-style: solid;
#>   border-bottom-width: 2px;
#>   border-bottom-color: #D3D3D3;
#> }
#> 
#> #hcssatdmah .gt_footnotes {
#>   color: #333333;
#>   background-color: #FFFFFF;
#>   border-bottom-style: none;
#>   border-bottom-width: 2px;
#>   border-bottom-color: #D3D3D3;
#>   border-left-style: none;
#>   border-left-width: 2px;
#>   border-left-color: #D3D3D3;
#>   border-right-style: none;
#>   border-right-width: 2px;
#>   border-right-color: #D3D3D3;
#> }
#> 
#> #hcssatdmah .gt_footnote {
#>   margin: 0px;
#>   font-size: 90%;
#>   padding-top: 4px;
#>   padding-bottom: 4px;
#>   padding-left: 5px;
#>   padding-right: 5px;
#> }
#> 
#> #hcssatdmah .gt_sourcenotes {
#>   color: #333333;
#>   background-color: #FFFFFF;
#>   border-bottom-style: none;
#>   border-bottom-width: 2px;
#>   border-bottom-color: #D3D3D3;
#>   border-left-style: none;
#>   border-left-width: 2px;
#>   border-left-color: #D3D3D3;
#>   border-right-style: none;
#>   border-right-width: 2px;
#>   border-right-color: #D3D3D3;
#> }
#> 
#> #hcssatdmah .gt_sourcenote {
#>   font-size: 90%;
#>   padding-top: 4px;
#>   padding-bottom: 4px;
#>   padding-left: 5px;
#>   padding-right: 5px;
#> }
#> 
#> #hcssatdmah .gt_left {
#>   text-align: left;
#> }
#> 
#> #hcssatdmah .gt_center {
#>   text-align: center;
#> }
#> 
#> #hcssatdmah .gt_right {
#>   text-align: right;
#>   font-variant-numeric: tabular-nums;
#> }
#> 
#> #hcssatdmah .gt_font_normal {
#>   font-weight: normal;
#> }
#> 
#> #hcssatdmah .gt_font_bold {
#>   font-weight: bold;
#> }
#> 
#> #hcssatdmah .gt_font_italic {
#>   font-style: italic;
#> }
#> 
#> #hcssatdmah .gt_super {
#>   font-size: 65%;
#> }
#> 
#> #hcssatdmah .gt_footnote_marks {
#>   font-size: 75%;
#>   vertical-align: 0.4em;
#>   position: initial;
#> }
#> 
#> #hcssatdmah .gt_asterisk {
#>   font-size: 100%;
#>   vertical-align: 0;
#> }
#> 
#> #hcssatdmah .gt_indent_1 {
#>   text-indent: 5px;
#> }
#> 
#> #hcssatdmah .gt_indent_2 {
#>   text-indent: 10px;
#> }
#> 
#> #hcssatdmah .gt_indent_3 {
#>   text-indent: 15px;
#> }
#> 
#> #hcssatdmah .gt_indent_4 {
#>   text-indent: 20px;
#> }
#> 
#> #hcssatdmah .gt_indent_5 {
#>   text-indent: 25px;
#> }
#> 
#> #hcssatdmah .katex-display {
#>   display: inline-flex !important;
#>   margin-bottom: 0.75em !important;
#> }
#> 
#> #hcssatdmah div.Reactable > div.rt-table > div.rt-thead > div.rt-tr.rt-tr-group-header > div.rt-th-group:after {
#>   height: 0px !important;
#> }
#> </style>
#>   <table class="gt_table" data-quarto-disable-processing="false" data-quarto-bootstrap="false">
#>   <thead>
#>     <tr class="gt_col_headings">
#>       <th class="gt_col_heading gt_columns_bottom_border gt_right" rowspan="1" colspan="1" scope="col" id="rank">Rank</th>
#>       <th class="gt_col_heading gt_columns_bottom_border gt_left" rowspan="1" colspan="1" scope="col" id="name">Name</th>
#>       <th class="gt_col_heading gt_columns_bottom_border gt_right" rowspan="1" colspan="1" scope="col" id="papers">Papers</th>
#>       <th class="gt_col_heading gt_columns_bottom_border gt_right" rowspan="1" colspan="1" scope="col" id="percent_papers">% papers</th>
#>       <th class="gt_col_heading gt_columns_bottom_border gt_right" rowspan="1" colspan="1" scope="col" id="first_year">First year</th>
#>       <th class="gt_col_heading gt_columns_bottom_border gt_right" rowspan="1" colspan="1" scope="col" id="last_year">Last year</th>
#>       <th class="gt_col_heading gt_columns_bottom_border gt_right" rowspan="1" colspan="1" scope="col" id="active_years">Active years</th>
#>       <th class="gt_col_heading gt_columns_bottom_border gt_right" rowspan="1" colspan="1" scope="col" id="percent_total">% total</th>
#>       <th class="gt_col_heading gt_columns_bottom_border gt_right" rowspan="1" colspan="1" scope="col" id="cumulative_percent">Cumulative percent</th>
#>     </tr>
#>   </thead>
#>   <tbody class="gt_table_body">
#>     <tr><td headers="rank" class="gt_row gt_right">1</td>
#> <td headers="name" class="gt_row gt_left">Journal A</td>
#> <td headers="papers" class="gt_row gt_right">2</td>
#> <td headers="percent_papers" class="gt_row gt_right">66.7</td>
#> <td headers="first_year" class="gt_row gt_right">2,020</td>
#> <td headers="last_year" class="gt_row gt_right">2,020</td>
#> <td headers="active_years" class="gt_row gt_right">1</td>
#> <td headers="percent_total" class="gt_row gt_right">66.7</td>
#> <td headers="cumulative_percent" class="gt_row gt_right">66.7</td></tr>
#>     <tr><td headers="rank" class="gt_row gt_right">2</td>
#> <td headers="name" class="gt_row gt_left">Journal B</td>
#> <td headers="papers" class="gt_row gt_right">1</td>
#> <td headers="percent_papers" class="gt_row gt_right">33.3</td>
#> <td headers="first_year" class="gt_row gt_right">2,021</td>
#> <td headers="last_year" class="gt_row gt_right">2,021</td>
#> <td headers="active_years" class="gt_row gt_right">1</td>
#> <td headers="percent_total" class="gt_row gt_right">33.3</td>
#> <td headers="cumulative_percent" class="gt_row gt_right">100.0</td></tr>
#>   </tbody>
#>   
#> </table>
#> </div>
if (requireNamespace("gt", quietly = TRUE)) {
  latex <- result_format(top, format = "latex", title = TRUE)
  cat(latex)
}
#> \begin{table}[t]
#> \caption*{
#> {\fontsize{20}{25}\selectfont  Sources: 2 of 2\fontsize{12}{15}\selectfont }
#> } 
#> \fontsize{12.0pt}{14.0pt}\selectfont
#> \begin{tabular*}{\linewidth}{@{\extracolsep{\fill}}rlrrrrrrr}
#> \toprule
#> Rank & Name & Papers & \% papers & First year & Last year & Active years & \% total & Cumulative percent \\ 
#> \midrule\addlinespace[2.5pt]
#> 1 & Journal A & 2 & 66.7 & 2,020 & 2,020 & 1 & 66.7 & 66.7 \\ 
#> 2 & Journal B & 1 & 33.3 & 2,021 & 2,021 & 1 & 33.3 & 100.0 \\ 
#> \bottomrule
#> \end{tabular*}
#> \end{table}
```
