/******************************************************************************
* From: 1136-2021 "Modernizing What-If Analysis with SAS Viya and Visual Analytics"
* Author: Stu Sztukowski
* Adapted: Pretzel scenario what-if analysis — standalone version.
* Original uses Viya CAS and Job Execution; this adapts the scenario logic
* to run standalone using sample data from the pretzel forecast baseline.
******************************************************************************/

/* Pretzel baseline forecast data (sample from pretzel_forecast.csv, 17MAY2021 snapshot) */
data pretzel_forecast;
    infile datalines dsd;
    input date :date9. forecast_date :date9. QtySold forecast l95 u95 price cost;
    format date forecast_date date9.;
    datalines;
17MAY2020,17MAY2021,0,7,1,14,1.99,0.25
18MAY2020,17MAY2021,0,4,-2,9,1.99,0.25
19MAY2020,17MAY2021,0,3,-2,9,1.99,0.25
20MAY2020,17MAY2021,0,2,-3,8,1.99,0.25
21MAY2020,17MAY2021,0,1,-4,6,1.99,0.25
22MAY2020,17MAY2021,0,3,-1,8,1.99,0.25
23MAY2020,17MAY2021,5,7,3,12,1.99,0.25
24MAY2020,17MAY2021,7,8,4,13,1.99,0.25
25MAY2020,17MAY2021,3,6,2,11,1.99,0.25
26MAY2020,17MAY2021,0,4,-1,9,1.99,0.25
27MAY2020,17MAY2021,0,3,-2,8,1.99,0.25
28MAY2020,17MAY2021,4,5,1,10,1.99,0.25
29MAY2020,17MAY2021,.,3,-1,8,2.49,0.25
30MAY2020,17MAY2021,.,4,-1,9,2.49,0.25
;
run;

/* Baseline summary statistics */
title "Pretzel Baseline Forecast Summary";
proc means data=pretzel_forecast n nmiss mean std min max maxdec=2;
    var QtySold forecast l95 u95;
run;

/* Scenario DATA step: apply what-if price/cost, compute revenue and margin projections.
   This mirrors the core scenario logic of MyJob Scoring Code.sas. */
data pretzel_scenario;
    set pretzel_forecast;

    /* Scenario inputs */
    scenario_price = &price.;
    scenario_cost  = &cost.;

    /* Revenue and margin projection from scenario */
    if not missing(forecast) then do;
        scenario_revenue = round(forecast * &price., 0.01);
        scenario_margin  = round(forecast * (&price. - &cost.), 0.01);
    end;

    /* Round negative forecasts to 0 (per original scoring code) */
    if scenario_revenue < 0 then scenario_revenue = 0;
    if scenario_margin  < 0 then scenario_margin  = 0;
run;

title "Pretzel What-If Scenario: Price=&price., Cost=&cost.";
proc print data=pretzel_scenario noobs label;
    var date QtySold forecast scenario_price scenario_cost scenario_revenue scenario_margin;
    label date             = "Date"
          QtySold          = "Actual Sales"
          forecast         = "Forecast"
          scenario_price   = "Scenario Price"
          scenario_cost    = "Scenario Cost"
          scenario_revenue = "Projected Revenue"
          scenario_margin  = "Projected Margin";
run;
