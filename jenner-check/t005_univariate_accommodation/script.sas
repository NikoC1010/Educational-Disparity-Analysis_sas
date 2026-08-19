/* Adapted from summary statistic/5 number stat.sas
   (Educational-Disparity-Analysis_sas). The original reads two sheets of
   data.xlsx via PROC IMPORT from a local path (/home/u63574852/...). Those
   two PROC IMPORT calls are replaced below with inline DATALINES steps
   carrying the same three columns (District, All Grades, S1/S2) for all 21
   Hong Kong districts in the workbook; the PROC SORT / MERGE / PROC
   UNIVARIATE / PROC SGPLOT logic is untouched. (The original's
   sortseq=linguistic sort key was over the Chinese district names in
   column 1 of the workbook; here the District values are the workbook's
   English name suffixes, so a plain ascending BY sort achieves the same
   "sort both datasets the same way before merging" purpose.) */

data Enrolment;
input District & $40. All_Grades S1;
datalines;
Hong Kong island  55653 9107
Central & Western  10077 1667
Wan Chai  10431 1890
Easter  19837 3469
Southem  15308 2071
Kowloon  101198 17956
Sham Shui Po  19715 3419
Yau Tsim Mong  12059 2380
Kowlcon City  29015 4960
Wong Tai Sin  15315 2865
Kwun Tong  25094 4332
New Territories  164311 29272
Tsuen Wan  8725 2079
Tuen Mun  21976 3915
Yuen Long  27690 5233
North  17374 3166
Tai Po  13773 2658
Sha Tin  32217 5075
Sai Kung  16810 2778
Islands  5782 1282
Kwai Tsing  19964 3086
;
run;

data Accommodation;
input District & $40. All_Grades S2;
datalines;
Hong Kong island  71547 11891
Central & Western  12434 2140
Wan Chai  14501 2367
Easter  25589 4227
Southem  19023 3157
Kowloon  120797 20138
Sham Shui Po  22854 3879
Yau Tsim Mong  14761 2384
Kowlcon City  35602 5869
Wong Tai Sin  18330 3062
Kwun Tong  29250 4944
New Territories  196146 32577
Tsuen Wan  10290 1699
Tuen Mun  26602 4433
Yuen Long  32389 5298
North  19619 3489
Tai Po  16505 2758
Sha Tin  38475 6196
Sai Kung  21584 3630
Islands  7357 1180
Kwai Tsing  23325 3894
;
run;

proc sort data=Enrolment;
   by District;
run;
proc sort data= Accommodation;
   by District;
run;
data merged_dataset1;
   merge Enrolment Accommodation;
   by District;
run;

data newdataset;
set merged_dataset1;
diffvalue = S2 - S1;
Percentage = Enrolment/Accommodation;

proc UNIVARIATE data = newdataset;
VAR diffvalue;
HISTOGRAM diffvalue/NORMAL;
PROBPLOT diffvalue;
title;
RUN;


PROC SGPLOT DATA = newdataset;
HISTOGRAM diffvalue / SHOWBINS;
DENSITY diffvalue;
DENSITY diffvalue / TYPE = KERNEL;
XAXIS LABEL = 'Difference in value' VALUES=(-500 TO 4000 BY 50) VALUEATTRS=(SIZE = 12pt) LABELATTRS=(SIZE = 12pt STYLE = ITALIC WEIGHT = BOLD);
YAXIS LABEL = 'Percentage' VALUES=(0 TO 100 BY 20) VALUEATTRS=(SIZE = 12pt) LABELATTRS=(SIZE = 12pt STYLE = ITALIC WEIGHT = BOLD);
TITLE 'Accommodation in Secondary Day Schools by District';
run;

*Extreme values affect the results;
PROC SGPLOT DATA = newdataset;
HBOX diffvalue;
XAXIS LABEL = 'Difference in value' VALUES=(-500 TO 4000 BY 200) VALUEATTRS=(SIZE = 12pt) LABELATTRS=(SIZE = 12pt STYLE = ITALIC WEIGHT = BOLD);
TITLE 'Difference between the number of Accommodation and the number of students by district in Hong Kong';
RUN;
