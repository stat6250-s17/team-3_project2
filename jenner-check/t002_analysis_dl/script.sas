* Adapted from STAT6250-02_s17-team-3_project2_data_analysis_by_DL.sas;
* Original script relocates to its own directory with an
  X "cd ...SAS_EXECFILEPATH..." OS command, then
  %include's STAT6250-02_s17-team-3_project2_data_preparation.sas to build
  Graduates_analytic_file. Neither the OS shell-out nor the sibling %include
  is available in a hosted single-script run, so the same prep pipeline
  (proc sort/dedup, vertical stack, merge) is inlined here against a small
  DATALINES sample matching the CDE workbook layout, then DL's three
  research-question PROC PRINT / PROC MEANS steps run unmodified below.
;

data Grads1314_raw;
    infile datalines dsd dlm='09'x;
    input CDS_Code COUNTY :$20. DISTRICT :$40. SCHOOL :$60.
          HISPANIC AM_IND ASIAN PAC_ISLD FILIPINO AFRICAN_AM WHITE
          TWO_MORE_RACES NOT_REPORTED TOTAL YEAR;
    datalines;
1100170109835	Alameda	Alameda County Office of Education	FAME Public Charter	15	16	17	9	0	10	1	1	3	39	1314
1100170112607	Alameda	Alameda County Office of Education	Envision Academy	15	16	18	18	1	0	0	0	21	0	41	1314
1100170118489	Alameda	Alameda Unified	Alameda High	15	16	19	28	0	1	0	2	13	0	44	1314
1100170130401	Alameda	Alameda Unified	Encinal High	15	16	20	6	0	0	0	0	9	0	17	1314
1900170130419	Los Angeles	Los Angeles Unified	Fresno High	120	16	21	137	0	2	0	3	21	11	276	1314
1900170140419	Los Angeles	Los Angeles Unified	Roosevelt High	95	10	15	60	1	4	2	6	40	3	206	1314
1900170150419	Los Angeles	Los Angeles Unified	Garfield High	80	8	12	40	0	3	1	2	35	2	164	1314
3000170160419	Orange	Santa Ana Unified	Santa Ana High	60	6	9	30	0	2	1	1	25	1	124	1314
3300170170419	Riverside	Riverside Unified	Riverside High	55	5	8	25	0	1	0	1	20	0	105	1314
0700170180419	San Diego	San Diego Unified	Point Loma High	45	4	7	22	0	1	0	1	18	0	91	1314
;
run;

data Grads1415_raw;
    infile datalines dsd dlm='09'x;
    input CDS_Code COUNTY :$20. DISTRICT :$40. SCHOOL :$60.
          HISPANIC AM_IND ASIAN PAC_ISLD FILIPINO AFRICAN_AM WHITE
          TWO_MORE_RACES NOT_REPORTED TOTAL YEAR;
    datalines;
1100170109835	Alameda	Alameda County Office of Education	FAME Public Charter	18	17	19	10	1	11	2	1	4	43	1415
1100170112607	Alameda	Alameda County Office of Education	Envision Academy	16	17	20	20	1	1	0	0	23	0	45	1415
1100170118489	Alameda	Alameda Unified	Alameda High	17	18	21	30	0	2	0	3	15	0	48	1415
1100170130401	Alameda	Alameda Unified	Encinal High	16	17	21	7	0	1	0	0	10	0	19	1415
1900170130419	Los Angeles	Los Angeles Unified	Fresno High	125	17	22	140	0	2	0	3	23	12	282	1415
1900170140419	Los Angeles	Los Angeles Unified	Roosevelt High	98	11	16	62	1	4	2	6	42	3	212	1415
1900170150419	Los Angeles	Los Angeles Unified	Garfield High	83	9	13	41	0	3	1	2	36	2	168	1415
3000170160419	Orange	Santa Ana Unified	Santa Ana High	62	6	9	31	0	2	1	1	26	1	128	1415
3300170170419	Riverside	Riverside Unified	Riverside High	57	5	8	26	0	1	0	1	21	0	109	1415
0700170180419	San Diego	San Diego Unified	Point Loma High	46	4	7	23	0	1	0	1	19	0	94	1415
;
run;

data GradRates_raw;
    infile datalines dsd dlm='09'x;
    input CDS_Code COUNTY :$20. DISTRICT :$40. SCHOOL :$60.
          D9 D10 D11 D12 GRADS GRADRATE YEAR;
    datalines;
1100170109835	Alameda	Alameda County Office of Education	FAME Public Charter	2	3	4	5	39	80.5	910
1100170112607	Alameda	Alameda County Office of Education	Envision Academy	1	2	2	3	41	85.1	910
1100170118489	Alameda	Alameda Unified	Alameda High	4	5	6	9	44	69.4	910
1100170130401	Alameda	Alameda Unified	Encinal High	1	1	2	3	17	75.0	910
1900170130419	Los Angeles	Los Angeles Unified	Fresno High	18	22	25	30	276	91.2	910
1900170140419	Los Angeles	Los Angeles Unified	Roosevelt High	12	15	20	28	206	78.9	910
1900170150419	Los Angeles	Los Angeles Unified	Garfield High	10	12	14	20	164	82.0	910
3000170160419	Orange	Santa Ana Unified	Santa Ana High	8	9	11	15	124	88.6	910
3300170170419	Riverside	Riverside Unified	Riverside High	6	7	9	12	105	90.1	910
0700170180419	San Diego	San Diego Unified	Point Loma High	5	6	8	10	91	86.4	910
;
run;

proc sort nodupkey data=Grads1314_raw dupout=Grads1314_raw_dups out=Grads1314_raw_sorted;
    by CDS_CODE;
run;

proc sort nodupkey data=Grads1415_raw dupout=Grads1415_raw_dups out=Grads1415_raw_sorted;
    by CDS_CODE;
run;

proc sort nodupkey data=GradRates_raw dupout=GradRates_raw_dups out=GradRates_raw_sorted;
    by CDS_CODE;
run;

data Grads1315_Vert;
    retain CDS_CODE;
    length CDS_CODE $14.;
    set
        Grads1314_raw_sorted(rename=(CDS_Code=CDS_Codenum))
        Grads1415_raw_sorted(rename=(CDS_Code=CDS_Codenum))
    ;
    CDS_Code=put(CDS_Codenum, z14.);
    drop CDS_Codenum;
run;

proc sort nodupkey data=Grads1315_Vert dupout=Grads1315_vert_dups out=Grads1315_Vert_sorted;
    by CDS_CODE;
run;

data Gradrates_raw_sorted;
    retain CDS_CODE;
    length CDS_CODE $14.;
    set
        Gradrates_raw_sorted(rename=(CDS_Code=CDS_Codenum))
    ;
    CDS_Code=put(CDS_Codenum, z14.);
    drop CDS_Codenum;
run;

data Graduates_analytic_file;
    retain
        CDS_CODE COUNTY DISTRICT SCHOOL
        HISPANIC AM_IND ASIAN PAC_ISLD FILIPINO AFRICAN_AM WHITE
        TWO_MORE_RACES NOT_REPORTED TOTAL D9 D10 D11 D12 GRADS GRADRATE
    ;
    keep
        CDS_CODE COUNTY DISTRICT SCHOOL
        HISPANIC AM_IND ASIAN PAC_ISLD FILIPINO AFRICAN_AM WHITE
        TWO_MORE_RACES NOT_REPORTED TOTAL D9 D10 D11 D12 GRADS GRADRATE
    ;
    merge
        Grads1315_Vert_sorted
        GradRates_raw_sorted
    ;
    by CDS_Code;
run;

proc sort data=Graduates_analytic_file out=Graduates_analytic_file_Total;
    by descending TOTAL;
run;

proc sort data=Graduates_analytic_file out=Graduates_analytic_file_GradRate;
    by descending GRADRATE;
run;

*******************************************************************************;
* Research Question Analysis Starting Point;
*******************************************************************************;

title1
'Research Question: What are the counties of the top 20 California High Schools that had the highest number of total high school graduates?'
;

title2
'Rationale: This would show which counties have the highest populations in California.'
;

footnote1
'Most of the counties found in the top 20 are from Southern California, specifically Los Angeles, Orange, and Riverside.'
;

footnote2
'This demonstrates that these counties have the highest populations since they have the highest total numbers of graduates while also having high graduate rates. And this makes sense since Los Angeles is one of the most populous cities in the nation.'
;

proc print
        data=Graduates_analytic_file_Total(obs=20)
    ;
    id
        CDS_CODE
    ;
    var
        SCHOOL COUNTY GRADRATE TOTAL
    ;
run;
title;
footnote;

*******************************************************************************;
* Research Question Analysis Starting Point;
*******************************************************************************;

title1
'Research Question: What are the top 20 schools with the highest graduation rate?'
;

title2
'Rationale: These schools would be interesting to research to see why they have the highest graduation rate.'
;

footnote1
'These schools have extremely high graduation rates, very close to 100%. These schools are the best at making sure their students graduate.'
;

footnote2
'They should be researched to see if they use any interesting stratagies to make this happen and it could be a good idea to try out some of their teaching techniques on other schools that do not have as high of a graduation rate.'
;

proc print
        data=Graduates_analytic_file_GradRate(obs=20)
    ;
    id
        CDS_CODE
    ;
    var
        SCHOOL GRADRATE
    ;
run;
title;
footnote;

*******************************************************************************;
* Research Question Analysis Starting Point;
*******************************************************************************;

title1
'Research Question: Which grade has the highest number of dropouts?'
;

title2
'Rationale: This is important to know since then we would know which grade to target the most with counseling or help from teachers.'
;

footnote1
'The grade with the highest number of dropouts was grade 12.'
;

footnote2
'This shows that seniors are most likely to drop out of any high school grade. It is surprising that the grade so close to graduating is the one with the most drop outs. Schools might need to target this grade with extra counseling to ensure that they graduate.'
;

proc means
        data=Graduates_analytic_file
        sum
    ;
    id
        CDS_CODE
    ;
    var
        D9 D10 D11 D12
    ;
run;
title;
footnote;
