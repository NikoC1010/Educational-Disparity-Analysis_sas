/* Adapted from TTEST/ttest4.sas (Educational-Disparity-Analysis_sas).
   The original reads population_loss_rate(6).xlsx via PROC IMPORT from a
   local path (/home/u63574852/...). That PROC IMPORT is replaced below with
   an inline DATALINES step carrying the same columns and all 18 Hong Kong
   districts from the workbook (public district-level education/population
   statistics); the PROC TTEST / PROC SGPLOT logic is untouched. */

data dataset3;
  length District $40;
  input District & $40. population_2016 population_2021 population_attrition_rate
        Enrolment_2020_p1 Enrolment_2021_p1 Accommodation_2021_s1 Accommodation_2022_s1;
  datalines;
Central & Western  243266 235953 0.0301 1835 1677 2094 2140
Wan Chai  180123 166695 0.0746 2086 1890 2389 2367
Easter  555034 529603 0.0458 3532 3469 4195 4227
Southem  274994 263278 0.0427 2120 2071 3226 3157
Sham Shui Po  405869 431090 -0.062 2432 3419 3879 3879
Yau Tsim Mong  342970 310647 0.0943 3515 2380 2354 2384
Kowlcon City  418732 410634 0.0193 5392 4960 5922 5869
Wong Tai Sin  425235 406802 0.0434 2973 2865 3095 3062
Kwun Tong  648541 673166 -0.0379 4499 4332 4960 4944
Tsuen Wan  318916 320094 -0.0037 2899 2079 1732 1699
Tuen Mun  489299 506879 -0.0359 5263 3915 4532 4433
Yuen Long  614178 668080 -0.0877 2605 5233 5469 5298
North  315270 309631 0.0179 3142 3166 3417 3489
Tai Po  303926 316470 -0.0412 5348 2658 2877 2758
Sha Tin  659794 692806 -0.0501 4106 5075 6560 6196
Sai Kung  461864 489037 -0.0588 2193 2778 3794 3630
Islands  156801 185282 -0.156 3197 1282 1262 1180
Kwai Tsing  520572 495798 0.0476 1240 3086 3960 3894
;
run;

data final;
set dataset3;
diffvalue = Accommodation_2022_s1 - Enrolment_2021_p1;
Percentage = Enrolment_2021_p1 / Accommodation_2022_s1;
run;

data final1;
set final;
if Percentage > 0.85 then Type = 'b';
else Type = 'l';
run;

proc print data = final1;
run;

proc ttest data = final1 sides = l plots=all alpha=.1;
class Type;
var population_attrition_rate;
run;

proc sgplot data = final1;
vbar District / response=Percentage Group = Type;
refline  0.85 / label = '85%';
XAXIS VALUEATTRS=(SIZE = 12pt) LABELATTRS=(SIZE = 12pt STYLE = ITALIC WEIGHT = BOLD);
YAXIS LABEL='Percentage' VALUEATTRS=(SIZE = 12pt) LABELATTRS=(SIZE = 12pt STYLE = ITALIC WEIGHT = BOLD);
TITLE 'Percentage of Enrolment/Accommodation in various districts of Hong Kong';
run;
