* Adapted from STAT6250-02_s17-team-3_project2_data_analysis_by_MC.sas;
* Original script relocates to its own directory with an
  X "cd ...SAS_EXECFILEPATH..." OS command, then includes the sibling
  data-preparation file to build Graduates_analytic_file_MC1/MC2/MC3.
  Neither the OS shell-out nor the sibling include is available in a
  hosted single-script run, so the same sort-and-subset logic is
  inlined here against a small DATALINES sample matching the CDE
  workbook layout, and MC's three PROC PRINT research questions run
  unmodified below.
;

data Graduates_analytic_file;
    infile datalines dsd dlm='09'x;
    input CDS_CODE :$14. COUNTY :$20. DISTRICT :$40. SCHOOL :$60.
          D9 D10 D11 D12 GRADS GRADRATE;
    datalines;
01100170109835	Alameda	Alameda County Office of Education	FAME Public Charter	2	3	4	5	39	80.5
01100170112607	Alameda	Alameda County Office of Education	Envision Academy	1	2	2	3	41	85.1
01100170118489	Alameda	Alameda Unified	Alameda High	4	5	6	9	44	69.4
01100170130401	Alameda	Alameda Unified	Encinal High	1	1	2	3	17	75.0
01900170130419	Los Angeles	Los Angeles Unified	Fresno High	18	22	25	30	276	91.2
01900170140419	Los Angeles	Los Angeles Unified	Roosevelt High	12	15	20	28	206	78.9
01900170150419	Los Angeles	Los Angeles Unified	Garfield High	10	12	14	20	164	82.0
03000170160419	Orange	Santa Ana Unified	Santa Ana High	8	9	11	15	124	88.6
03300170170419	Riverside	Riverside Unified	Riverside High	6	7	9	12	105	90.1
00700170180419	San Diego	San Diego Unified	Point Loma High	5	6	8	10	91	86.4
06100170190419	Sacramento	Sacramento City Unified	Sacramento High	9	11	13	16	140	83.2
19647330134700	Los Angeles	Palos Verdes Peninsula Unified	Palos Verdes High	1	1	1	1	310	99.8
19647330134800	Orange	Poway Unified	Poway High	1	1	1	1	295	99.7
07617800135900	Contra Costa	Acalanes Union High	Acalanes High	1	1	2	2	180	98.9
30734920136000	Orange	Capistrano Unified	Capistrano Valley High	2	2	3	3	250	98.4
;
run;

proc sort data=Graduates_analytic_file out=Graduates_analytic_file_MC1;
    by descending Grads;
run;

proc sort data=Graduates_analytic_file out=Graduates_analytic_file_MC2;
    by descending Gradrate;
run;

proc sort data=Graduates_analytic_file out=Graduates_analytic_file_MC3;
    by descending Grads;
run;

*******************************************************************************;
* Research Question Analysis Starting Point;
*******************************************************************************;

title1
'Research Question: How do the top 30 school areas of California in total graduate students compare to their dropout student numbers.'
;

title2
'Rationale:  It would be intriguing to see if the areas with the highest number of graduates would also be among the highest number of dropouts.'
;

footnote1
'Though it is not entirely clear, each county or school district total has about a 20-30% dropout rate when compared to total graduates.'
;

footnote2
'The county/school district with the highest number of graduates, Los Angeles county, has about a 30% dropout rate.'
;

proc print data=Graduates_analytic_file_MC1(obs=31);
	var County District School D9 D10 D11 D12 Grads;
run;

title;
footnote;

*******************************************************************************;
* Research Question Analysis Starting Point;
*******************************************************************************;

title1
'Research Question:  What are the top four school districts that have the highest percentage of graduate students?'
;

title2
'Rationale: Knowing which areas of California succeed the highest in education is a major factor to be looked at because it can determine what school district parents would want to send their children to school at.  Though each school within a district is different, indicating the school district that has the hihest graduataion rate is what will be looked at by parents as well as the California department of education.'
;

footnote1
'Palos Verdes Peninsula Unified and Poway Unified had the highest gradrate of all school districts in California at 99.8%.'
;

footnote2
'Acalanes and Capistrano are the other school districts among the top four highest gradrates.'
;

proc print data=Graduates_analytic_file_MC2(obs=4);
		var District Gradrate;
run;

title;
footnote;

*******************************************************************************;
* Research Question Analysis Starting Point;
*******************************************************************************;

title1
'How do the top 10 counties with the highest number of graduates compare to their graduation rate percentage and how does it compare to the overall graduation percentage in California.'
;

title2
'Rationale: It should be interesting to see whether the schools with the highest number of graduates are at the top of list because of their graduation rate, or if it is just because they have a much larger number of students.'
;

footnote1
'Orange county has the highest gradrate among the top 10 schools in terms of graduates at 87.5%.  Fresno county has the lowest at 70.4%.'
;

footnote2
'It appears as though all of the gradrates for the top counties have a relatviely similar percentage to the state percentage of 80.5%.'
;

proc print data=Graduates_analytic_file_MC3(obs=12);
		var County Grads Gradrate;
run;

title;
footnote;
