/******************************************************************************
* From: 1136-2021 "Modernizing What-If Analysis with SAS Viya and Visual Analytics"
* Author: Stu Sztukowski
* Adapted: Residual car value analysis — standalone version.
* Original uses Viya CAS, DDC (Data-Driven Content), and PROC CASUTIL;
* this adapts the summary statistics and aggregation logic to run
* standalone on a sample from the bundled sales_data_simple.csv.
******************************************************************************/

/* Vehicle sales sample (from sales_data_simple.csv: GR_VR, age_at_sale, mileage, sales_res_pct) */
data sales_data;
    infile datalines dsd;
    input GR_VR age_at_sale mileage sales_res_pct;
    datalines;
201,58.62,179832,28.4
201,51.61,132932,35.9
201,55.87,197228,24.7
201,61.34,191822,29.9
201,64.03,96656,39.0
203,72.49,168512,25.9
203,72.49,189392,24.0
203,62.39,226508,26.7
203,65.38,205557,23.8
203,57.64,126338,36.1
203,58.85,145124,35.4
203,70.52,106617,28.3
203,71.48,208370,20.0
203,57.34,120150,30.2
203,69.31,180744,25.5
203,69.02,95504,32.4
203,66.07,142294,28.9
209,42.36,37591,41.0
209,41.18,33975,38.2
209,56.20,105236,28.7
;
run;

/* Summary statistics by vehicle group — mirrors PROC MEANS from MyDDCJob.sas */
title "Residual Car Value Analysis - Summary by Vehicle Group";
proc means data=sales_data nway n mean std min max maxdec=2;
    class GR_VR;
    var age_at_sale mileage sales_res_pct;
    output out=group_summary mean= / autoname;
run;

/* Frequency distribution of vehicle groups */
title "Vehicle Group Distribution";
proc freq data=sales_data order=freq;
    tables GR_VR / nocum;
run;

/* Aggregation by vehicle group — mirrors SQL logic from MyDDCJob.sas */
title "Vehicle Group Summary: Age, Mileage, and Residual Value";
proc sql;
    select GR_VR
         , count(*) as n_sales
         , mean(age_at_sale) as avg_age format=8.1
         , mean(mileage) as avg_mileage format=comma12.
         , mean(sales_res_pct) as avg_residual_pct format=8.1
    from sales_data
    group by GR_VR
    order by n_sales desc;
quit;
