/* Adapted from corr_and_reg/reg/reg.sas (Educational-Disparity-Analysis_sas).
   The original reads regression.xlsx via PROC IMPORT from a local path
   (/home/u63574852/...). That PROC IMPORT is replaced below with an inline
   DATALINES step carrying the same four columns and all 11 years of data
   from the workbook (Hong Kong enrolment vs. crude birth rate / population
   growth rate, 2011-2021); the PROC REG / PROC SGPLOT logic is untouched. */

data dataset2;
input Year Enrolment Birthrate_12 population_growth_rate;
datalines;
2011 64262 7.8 0.7
2012 64758 8.1 1.1
2013 59883 7.2 0.4
2014 57151 7.1 0.7
2015 54975 7.0 0.9
2016 54479 7.3 0.6
2017 55845 8.4 0.8
2018 58140 9.6 0.8
2019 61554 10.2 0.7
2020 60945 11.3 -0.4
2021 58960 11.8 -0.9
;
run;

proc print data = dataset2;
run;

ODS GRAPHICS ON;

proc reg data = dataset2 PLOTS = (ALL) alpha=0.1;
model Enrolment = Birthrate_12 population_growth_rate;
OUTPUT OUT=reg_results PREDICTED=predicted_values;
title 'Regression Analysis: Enrolment with Crude birth rate and Population growth rate';
run;

proc print data = reg_results NOOBS LABEL;
LABEL Birthrate_12 = 'Crude Birth Rate';
LABEL population_growth_rate = 'Population growth rate';
LABEL predicted_values = 'The predicted value of Enrolment';
TITLE 'Multiple Linear Regression Result';
run;

PROC SGPLOT DATA=reg_results;
REG X=Birthrate_12 Y=Enrolment / LINEATTRS=(THICKNESS = 3 COLOR = 'BLUE');
LOESS X=Birthrate_12 Y=Enrolment / NOMARKERS;
REFLINE 1 / TRANSPARENCY= 0.1;
XAXIS LABEL='Crude Birth Rate' VALUEATTRS=(SIZE = 12pt) LABELATTRS=(SIZE = 12pt STYLE = ITALIC WEIGHT = BOLD);
YAXIS LABEL='Enrolment' VALUEATTRS=(SIZE = 12pt) LABELATTRS=(SIZE = 12pt STYLE = ITALIC WEIGHT = BOLD);
TITLE 'Regression Analysis: Crude birth rate with Enrolment';
RUN;

PROC SGPLOT DATA=reg_results;
REG X=population_growth_rate Y=Enrolment / LINEATTRS=(THICKNESS = 3 COLOR = 'BLUE');
LOESS X=population_growth_rate Y=Enrolment / NOMARKERS;
REFLINE 1 / TRANSPARENCY= 0.1;
XAXIS LABEL='Population growth rate' VALUEATTRS=(SIZE = 12pt) LABELATTRS=(SIZE = 12pt STYLE = ITALIC WEIGHT = BOLD);
YAXIS LABEL='Enrolment' VALUEATTRS=(SIZE = 12pt) LABELATTRS=(SIZE = 12pt STYLE = ITALIC WEIGHT = BOLD);
TITLE 'Regression Analysis: Population growth rate with Enrolment';
RUN;
