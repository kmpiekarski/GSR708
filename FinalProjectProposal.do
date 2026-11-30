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

// set alias to filter missing data and selects only respondents who report being married
gen filterData = !missing(HAPMAR, CONRINC, SATFIN, SEX, RACE, DEGREE, YEAR) & MARITAL==1

// preview summary the filtered results
su HAPMAR CONRINC SATFIN SEX RACE DEGREE YEAR if filterData

// clean data
keep if filterData

// summarize data and note Obs (should be 21,587)
su

// save/update cleaned data
save "/Users/kmpiekarski/Sites/GSR708/marriage-income_clean.dta", replace

// use cleaned data for remainder of session rather than memory
use "/Users/kmpiekarski/Sites/GSR708/marriage-income_clean.dta", clear

**** Table 1: Descriptive Statistics

su CONRINC, detail
tab HAPMAR
tab SATFIN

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
