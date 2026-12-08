clear
set more off

use "/Users/kmpiekarski/Sites/GSR708/marriage-income.dta"

// describe

/*

DV: HAPMAR categorical
IV: CONRINC continuous
CV: SATFIN categorical
*/
/*
// summarize raw data
su HAPMAR CONRINC SATFIN SEX RACE DEGREE AGE YEAR
su CONRINC, detail
su AGE, detail

// observe and note high-earning outliers
tab CONRINC

// observe age
tab AGE

*/

// restriced results by filtering out earners over $200k to evaluate change in skewness
su CONRINC if CONRINC < 200000, detail

// creates new variable for restricted results and labels it
gen adj_CONRINC = CONRINC if CONRINC < 200000
label variable adj_CONRINC "respondent income less than 200000"

// check if weighting worked
su adj_CONRINC, detail

/*
	set alias to filter missing data
	and selects only respondents who report being married
	and applies income restriction
*/
gen filterData = !missing(HAPMAR, adj_CONRINC, SATFIN, SEX, RACE, DEGREE, AGE, YEAR) & MARITAL==1

// clean data
keep if filterData

recode SEX (2=0 "Female") (1=1 "Male"), gen(sexRecode)
label variable sexRecode "satisfied with financial situation"

recode SATFIN (3=0 "No") (1 2=1 "Yes"), gen(satfinBi)
label variable satfinBi "satisfied with financial situation"

recode RACE (1=0 "White") (2 3=1 "Non-White"), gen(raceBi)
label variable raceBi "respondent race"

// save-update cleaned data
save "/Users/kmpiekarski/Sites/GSR708/marriage-income_clean.dta", replace

// use cleaned data for remainder of session rather than memory
use "/Users/kmpiekarski/Sites/GSR708/marriage-income_clean.dta", clear

**** Table 1: Descriptive Statistics

dtable AGE i.satfinBi CONRINC i.sexRecode i.raceBi i.DEGREE, ///
	by(HAPMAR) ///
	sample(, statistics(freq) place(seplabels)) ///
	sformat("(N=%s)" frequency) ///
	sformat("(%s)" iqr) ///
	continuous(AGE, stat(mean sd)) ///
	continuous(CONRINC, stat(median iqr)) ///
	nformat(%9.1f mean sd) ///
	nformat(%12.0fc median iqr) ///
	nformat(%6.1f fvpercent) ///
	title("Table 1. Summary Statistics of Marital Happiness, Respondent Income, and Control Variables") ///
	note("Note: Mean (SD) reported for age; median (IQR) reported for continuous variables; n (%) reported for categorical variables. Sample restricted to married respondents with non-missing values across all variables; respondent income (in constant dollars) is adjusted to account for inflation; respondent income is restricted to include earners of less than $200,000.")
// 	export(table1.xlsx, replace)

**** Table 2:  Pairwise Correlation

pwcorr HAPMAR CONRINC satfinBi sexRecode, obs sig star(0.05)

**** Table 3: Regression (binary required – Model1, multi-variable linear regression models – optional)

reg HAPMAR CONRINC satfinBi SEX


**** Optional: t-test; ANOVA test
/*
** t-test
ttest CONRINC, by(satfinBi)

** ANOVA test
oneway CONRINC HAPMAR, bonferroni
oneway CONRINC SATFIN, bonferroni
*/
