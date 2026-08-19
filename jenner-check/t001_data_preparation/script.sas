* Adapted from STAT6250-02_s17-team-3_project2_data_preparation.sas;
* Original script downloads the three raw datasets over the wire with
  PROC HTTP + PROC IMPORT from GitHub-hosted .xlsx files. That network
  fetch is replaced below with small inline DATALINES blocks that match
  the exact column layout of Grads1314.xlsx, Grads1415.xlsx and
  GradRates.xlsx (same field names/order as the real workbooks: CDS_CODE
  COUNTY DISTRICT SCHOOL <race columns> TOTAL YEAR, and CDS_CODE COUNTY
  DISTRICT SCHOOL D9 D10 D11 D12 GRADS GRADRATE YEAR). Everything from
  the sort/dedup step onward is the team's original logic, unmodified.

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
1100170130419	Fresno	Fresno Unified	Fresno High	15	16	21	37	0	2	0	3	21	11	76	1314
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
1100170130419	Fresno	Fresno Unified	Fresno High	16	17	23	40	1	2	0	3	22	12	80	1415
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
1100170130419	Fresno	Fresno Unified	Fresno High	6	7	8	12	76	68.3	910
;
run;

* sort and check raw datasets for duplicates with respect to their unique ids,
  removing blank rows, if needed;

proc sort
        nodupkey
        data=Grads1314_raw
        dupout=Grads1314_raw_dups
        out=Grads1314_raw_sorted
    ;
    by
        CDS_CODE
    ;
run;

proc sort
        nodupkey
        data=Grads1415_raw
        dupout=Grads1415_raw_dups
        out=Grads1415_raw_sorted
    ;
    by
        CDS_CODE
    ;
run;

proc sort
        nodupkey
        data=GradRates_raw
        dupout=GradRates_raw_dups
        out=GradRates_raw_sorted
    ;
    by
        CDS_CODE
    ;
run;

* combine Grads1314 and Grads1415 data vertically and convert CDS_Code column to character;

data Grads1315_Vert;
    retain
        CDS_CODE
    ;
    length
        CDS_CODE $14.
    ;
    set
        Grads1314_raw_sorted(rename=(CDS_Code=CDS_Codenum))
        Grads1415_raw_sorted(rename=(CDS_Code=CDS_Codenum))
	;
	CDS_Code=put(CDS_Codenum, z14.)
	;
	drop CDS_Codenum
    ;
run;

* Sort Grads1315_Vert by CDS_Code;

proc sort
        nodupkey
        data=Grads1315_Vert
        dupout=Grads1315_vert_dups
        out=Grads1315_Vert_sorted
    ;
    by
        CDS_CODE
    ;
run;
* Convert CDS_Code column to character for Gradrates_raw_sorted;

data Gradrates_raw_sorted;
retain
        CDS_CODE
    ;
    length
        CDS_CODE $14.
    ;
    set
        Gradrates_raw_sorted(rename=(CDS_Code=CDS_Codenum))
	;
	CDS_Code=put(CDS_Codenum, z14.)
	;
	drop CDS_Codenum
    ;
run;

* build analytic dataset from raw datasets to address research questions in
corresponding data-analysis files;

data Graduates_analytic_file;
    retain
        CDS_CODE
        COUNTY
        DISTRICT
        SCHOOL
        HISPANIC
        AM_IND
        ASIAN
        PAC_ISLD
        FILIPINO
        AFRICAN_AM
        WHITE
        TWO_MORE_RACES
        NOT_REPORTED
        TOTAL
        D9
        D10
        D11
        D12
        GRADS
        GRADRATE
    ;
    keep
        CDS_CODE
        COUNTY
        DISTRICT
        SCHOOL
        HISPANIC
        AM_IND
        ASIAN
        PAC_ISLD
        FILIPINO
        AFRICAN_AM
        WHITE
        TWO_MORE_RACES
        NOT_REPORTED
        TOTAL
        D9
        D10
        D11
        D12
        GRADS
        GRADRATE
    ;
    merge
        Grads1315_Vert_sorted
        GradRates_raw_sorted
    ;
    by
        CDS_Code
    ;
run;

*
Use PROC SORT to create a temporary sorted table in descending order by
Total and output the results to a temporary
dataset which will be used as part of data analysis by DL.
;

proc sort
        data=Graduates_analytic_file
        out=Graduates_analytic_file_Total
    ;
    by
        descending TOTAL;
run;

*
Use PROC SORT to create a temporary sorted table in descending order by
GRADRATE and output the results to a temporary dataset which will be
used as part of data analysis by DL.
;

proc sort
        data=Graduates_analytic_file
        out=Graduates_analytic_file_GradRate
    ;
    by
        descending GRADRATE;
run;

proc print data=Graduates_analytic_file;
    id CDS_CODE;
    var COUNTY DISTRICT SCHOOL TOTAL GRADS GRADRATE;
run;
