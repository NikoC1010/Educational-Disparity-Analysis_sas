/* Adapted from report/report.sas (Educational-Disparity-Analysis_sas).
   The original reads report.dat via a hardcoded INFILE path
   (/home/u63574852/.../report.dat). That INFILE is replaced below with an
   inline DATALINES step carrying the same five comma-delimited fields for
   all 21 Hong Kong districts in the file, including the one district
   (Yuen Long) whose S1 value is genuinely missing in the source data -
   which is what the PROC FORMAT MISSDATA branch below is for. The
   PROC FORMAT / PROC REPORT logic is untouched. */

PROC FORMAT;
	VALUE MISSDATA . = 'MISSING DATA';
RUN;

data dataset;
infile datalines dlm=',';
input District:$40. All_Grades1 S1 All_Grades2 S2;
diffvalue = S1 - S2;
pctvalue = S1 / S2;
IF pctvalue > 0.85 THEN TYPE = 'Surplus';
ELSE IF pctvalue = . THEN DO; FORMAT pctvalue MISSDATA.;  TYPE = 'MISSING DATA';END;
ELSE TYPE = 'Deficiency';
datalines;
Hong Kong island,55653,9107,71547,11891
Central & Western,10077,1667,12434,2140
Wan Chai,10431,1890,14501,2367
Easter,19837,3469,25589,4227
Southem,15308,2071,19023,3157
Kowloon,101198,17956,120797,20138
Sham Shui Po,19715,3419,22854,3879
Yau Tsim Mong,12059,2380,14761,2384
Kowlcon City,29015,4960,35602,5869
Wong Tai Sin,15315,2865,18330,3062
Kwun Tong,25094,4332,29250,4944
New Territories,164311,29272,196146,32577
Tsuen Wan,8725,2079,10290,1699
Tuen Mun,21976,3915,26602,4433
Yuen Long,27690,,32389,5298
North,17374,3166,19619,3489
Tai Po,13773,2658,16505,2758
Sha Tin,32217,5075,38475,6196
Sai Kung,16810,2778,21584,3630
Islands,5782,1282,7357,1180
Kwai Tsing,19964,3086,23325,3894
;
run;

data dataset2;
set dataset;
FORMAT pctvalue MISSDATA.;
run;

PROC REPORT DATA = dataset2;
   COLUMN TYPE District S1 S2 diffvalue pctvalue ;
   DEFINE TYPE / GROUP;
   DEFINE S1 / ANALYSIS SUM'Enrolment' FORMAT = MISSDATA.;
   DEFINE S2 / ANALYSIS SUM'Accommodation' FORMAT = MISSDATA.;
   DEFINE diffvalue / ANALYSIS 'Difference Value of Enrolment with Accommodation' FORMAT = MISSDATA.;
   DEFINE pctvalue / DISPLAY 'Percentage of Enrolment/Accommodation';

   /*BREAK AFTER TYPE / SUMMARIZE ol skip;*/
   TITLE  '2022 Accommodation and Enrolment Information';
   FOOTNOTE 'Surplus means observations with Enrolment/Accommodation percentage > 0.85.';
   FOOTNOTE2 'Deficiency means observations with an Enrolment/Accommodation percentage < 0.85.';
RUN;
