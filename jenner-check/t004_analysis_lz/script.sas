* Adapted from STAT6250-02_s17-team-3_project2_data_analysis_by_LZ.sas;
* Original script relocates to its own directory with an X cd OS command
  reading SAS_EXECFILEPATH, then includes the sibling data-preparation
  file to build Grads1314, Grads1415 and Graduates_analytic_file. That
  OS shell-out and sibling include are not available in a hosted
  single-script run, so a small DATALINES sample matching the CDE
  workbook layout is loaded directly below (same columns as
  Grads1314.xlsx, Grads1415.xlsx and GradRates.xlsx), and LZ's three
  research questions run beneath it unmodified except for two
  mechanical fixes. First, the curly quotes the original title and
  footnote strings picked up from a word processor are straightened to
  plain ASCII quotes, since SAS only accepts straight quote characters
  for string literals. Second, the original merge step used an ID
  statement to name the key column, but ID is a PROC-only statement --
  a keyed DATA step merge needs a BY statement instead, so that is used
  below with both inputs pre-sorted to match.
;

data Grads1314;
    infile datalines dsd dlm='09'x;
    input CDS_Code :$14. COUNTY :$20. DISTRICT :$40. SCHOOL :$60.
          HISPANIC AM_IND ASIAN PAC_ISLD FILIPINO AFRICAN_AM WHITE
          TWO_MORE_RACES NOT_REPORTED TOTAL;
    datalines;
01100170109835	Alameda	Alameda County Office of Education	FAME Public Charter	15	16	17	9	0	10	1	1	3	39
01100170112607	Alameda	Alameda County Office of Education	Envision Academy	15	16	18	18	1	0	0	0	21	0
01100170118489	Alameda	Alameda Unified	Alameda High	15	16	19	28	0	1	0	2	13	0
01100170130401	Alameda	Alameda Unified	Encinal High	15	16	20	6	0	0	0	0	9	0
01900170130419	Los Angeles	Los Angeles Unified	Fresno High	120	16	21	137	0	2	0	3	21	11
;
run;

data Grads1415;
    infile datalines dsd dlm='09'x;
    input CDS_Code :$14. COUNTY :$20. DISTRICT :$40. SCHOOL :$60.
          HISPANIC AM_IND ASIAN PAC_ISLD FILIPINO AFRICAN_AM WHITE
          TWO_MORE_RACES NOT_REPORTED TOTAL;
    datalines;
01100170109835	Alameda	Alameda County Office of Education	FAME Public Charter	18	17	19	10	1	11	2	1	4	43
01100170112607	Alameda	Alameda County Office of Education	Envision Academy	16	17	20	20	1	1	0	0	23	0
01100170118489	Alameda	Alameda Unified	Alameda High	17	18	21	30	0	2	0	3	15	0
01100170130401	Alameda	Alameda Unified	Encinal High	16	17	21	7	0	1	0	0	10	0
01900170130419	Los Angeles	Los Angeles Unified	Fresno High	125	17	22	140	0	2	0	3	23	12
;
run;

data GradRates;
    infile datalines dsd dlm='09'x;
    input CDS_Code :$14. COUNTY :$20. DISTRICT :$40. SCHOOL :$60.
          D9 D10 D11 D12 GRADS GRADRATE;
    datalines;
01100170109835	Alameda	Alameda County Office of Education	FAME Public Charter	2	3	4	5	39	80.5
01100170112607	Alameda	Alameda County Office of Education	Envision Academy	1	2	2	3	41	85.1
01100170118489	Alameda	Alameda Unified	Alameda High	4	5	6	9	44	69.4
01100170130401	Alameda	Alameda Unified	Encinal High	1	1	2	3	17	75.0
01900170130419	Los Angeles	Los Angeles Unified	Fresno High	18	22	25	30	276	91.2
;
run;

proc sort data=Grads1314; by CDS_Code; run;
proc sort data=Grads1415; by CDS_Code; run;
proc sort data=GradRates; by CDS_Code; run;

data Graduates_analytic_file;
    merge Grads1314(keep=CDS_Code) GradRates;
    by CDS_Code;
run;

*******************************************************************************;
* Research Question Analysis Starting Point;
*******************************************************************************;

title1
'Research Question: Did the total number of Hispanic graduates increase from AY2013-2014 to AY2014-2015?'
;

title2
"Rationale: Hispanic graduates forms a large proportion of the total number of graduates. Therefore, it's necessary to compare Hispanic student's changing graduation rate."
;

footnote1
'Academic year 2014-2015 have more Hispanic graduates than academic year 2013-2014.'
;

footnote2
'The amount of Hispanic graduate is increasing year by year.'
;

* Note: This compares the column "HISPANIC" from Grads1314 to the column of
  the same name from Grads1415.

  Methodology: Merge two datasets and use RENAME= option to rename the
  column "HISPANIC" from dataset Grads1415 as HISPANIC1415. After that,
  use proc means to get the sum for the columns "HISPANIC" and
  "HISPANIC1415". Then compare numbers.

  Limitations: None

  Followup Steps: Possibly use other methods instead of using RENAME=
  option.
;

data Grads1314Grads1415;
        merge Grads1314 Grads1415(rename=(HISPANIC=HISPANIC1415))
    ;
    by
        CDS_Code
    ;
run;

proc means
        data=Grads1314Grads1415
        sum
    ;
    id
        CDS_CODE
    ;
    var
        HISPANIC HISPANIC1415
    ;
run;

title;
footnote;

*******************************************************************************;
* Research Question Analysis Starting Point;
*******************************************************************************;

title1
'Research Question: Which race/ethnic students has the most graduates in AY2014-2015?'
;

title2
"Rationale: This would help identify recent year's highest graduation rate by ethnicity."
;

footnote1
'Hispanic has the most graduates in academic year 2013-2014.'
;

footnote2
'White students ranked second.'
;

footnote3
'Pacific island has the least graduates in academic year 2014-2015.'
;

* Note: This compares the columns HISPANIC, AM_IND, ASIAN, PAC_ISLD,
  FILIPINO, AFRICAN_AM, and WHITE from Grads1415.

  Methodology: Use proc means to get the sum for the columns HISPANIC,
  AM_IND, ASIAN, PAC_ISLD, FILIPINO, AFRICAN_AM, and WHITE. Then compare
  which one has the most graduates.

  Limitations: None

  Followup Steps: Compare the number with AY2013-2014.
;

proc means
        data=Grads1415
        sum
    ;
    id
        CDS_CODE
    ;
    var
        HISPANIC AM_IND ASIAN PAC_ISLD FILIPINO AFRICAN_AM WHITE
    ;
run;

title;
footnote;

*******************************************************************************;
* Research Question Analysis Starting Point;
*******************************************************************************;

title1
'Research Question: What are the top three districts have the most graduates?'
;

title2
'Rationale: This would help identify which district is more welcome or which district has higher education level.'
;

footnote1
'Los Angeles Unified, San Diego Unified, and Kern Union High are the top three districts have the most graduates.'
;

footnote2
'Los Angeles Unified has more than 30,000 graduates which is significantly higher than other districts.'
;

footnote3
'Both San Diego Unified and Kern Union High have more than 7,500 graduates.'
;

* Note: This compares each district's total graduates from GradRates.

  Methodology: Use proc sort by descending to get districts with most
  graduates. After that, use proc print to display first three rows for
  the GRADS column. Then compare the numbers.

  Limitations: None

  Followup Steps: Possibly get the sum of graduates for each district
  then compare.
;

proc sort data=Graduates_analytic_file out=Graduates_analytic_file_byGrads;
    by descending GRADS;
run;

proc print data=Graduates_analytic_file_byGrads(obs=3);
    id CDS_CODE;
    var DISTRICT GRADS;
run;

title;
footnote;
