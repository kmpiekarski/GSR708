clear
set more off


use "/Users/kmpiekarski/Sites/GSR708/marriage-income.dta"



describe

/*
DV: HAPMAR categorical
IV: CONRINC continuous
CV: SATFIN categorical
*/

// summarize raw data
su HAPMAR CONRINC SATFIN SEX RACE DEGREE YEAR

su CONRINC, detail

// observe and note high-earning outliers
tab CONRINC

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
gen filterData = !missing(HAPMAR, adj_CONRINC, SATFIN, SEX, RACE, DEGREE, YEAR) & MARITAL==1

// clean data
keep if filterData

// save/update cleaned data
save "/Users/kmpiekarski/Sites/GSR708/marriage-income_clean.dta", replace

// use cleaned data for remainder of session rather than memory
use "/Users/kmpiekarski/Sites/GSR708/marriage-income_clean.dta", clear

**** Table 1: Descriptive Statistics

dtable AGE i.SATFIN CONRINC i.SEX i.RACE i.DEGREE, ///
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
	note("Note: Median (IQR) reported for continuous variables; n (%) reported for categorical variables. Sample restricted to married respondents with non-missing values across all variables; respondent income is restricted to include earners of less than $200,000.") ///
	export(table1.xlsx, replace)

**** Table 2:  Pairwise Correlation

pwcorr CONRINC HAPMAR SATFIN, obs sig


**** Table 3: Regression (binary required – Model1, multi-variable linear regression models – optional)

reg CONRINC HAPMAR SATFIN

**** Optional: t-test; ANOVA test

** t-test
ttest CONRINC, by(SEX)

** ANOVA test
oneway CONRINC HAPMAR, bonferroni
oneway CONRINC SATFIN, bonferroni
