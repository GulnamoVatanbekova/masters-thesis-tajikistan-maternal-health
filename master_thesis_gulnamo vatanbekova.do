
*******************************************************
* The Impact of Family Planning Programs on the
* Utilization of Maternal Healthcare Services
* in Tajikistan
*
* Master's Thesis — University of Passau
*
* Author: Gulnamo Vatanbekova
* © 2026 Gulnamo Vatanbekova. All rights reserved.
*
* The underlying DHS datasets are not included in
* this repository.
*******************************************************

////////Master Thesis////////
clear
*set maxvar 10000

* Load the first dataset (DHS 2012)
"PATH_TO_DHS_DATA/DHS_2012_TJ.DTA", clear

* Create common variables to be merged later
gen year = 2012
* Recode and create variables for DHS 2012 dataset 

*find out how many women had children of their own or currently pregnant, to see who prom the sample is eligible for Maternal Healthcare Services
tab v201, missing
gen anc_eligible = v201 > 0
label define yesno 0 "Not eligible" 1 "Eligible"
label values anc_eligible yesno
tab anc_eligible


tab v208 if anc_eligible == 1

gen recent_birth = v208 > 0 if anc_eligible == 1
label define rb 0 "No birth in last 5 yrs" 1 "Birth in last 5 yrs"
label values recent_birth rb
tab recent_birth
tab recent_birth, nolabel
*Delete all observations that take value 0 for recent_birth

keep if recent_birth == 1


* Recode and create variables for DHS 2012 dataset 

*dependent variable: ANC


*Continuous number of anc visits
tab m14_1, missing // 9 missing + 24 idk
tab m14_1, nolabel
gen num_visits = 0
replace num_visits = m14_1
replace num_visits= . if m14_1 == 98
tab num_visits
tab num_visits, missing // 33 missing

*Binary variable for early anc visit in the first 3 months
tab m13_1, missing // 685 missing + 23 idk
tab m13_1, nolabel
gen early_anc = .
replace early_anc= . if m13_1 == 98 
replace early_anc = 1 if m13_1 <= 3
replace early_anc = 0 if m13_1 > 3 & m13_1 < . & m13_1 != 98
tab early_anc
tab early_anc, missing //708 missing


* Continuous variable for timing of the first antenatal check-up
tab m13_1, missing // 685 missing + 23 idk
tab m13_1, nolabel
gen timing_anc = .
replace timing_anc = . if m13_1 == 98 
replace timing_anc = m13_1 if m13_1 >= 0 & m13_1 <= 11
label variable timing_anc "Timing of first antenatal check-up (months)"
tab timing_anc
tab timing_anc, missing //708 missing

* Binary variable for at least four antenatal visits
tab m14_1, missing // 9 missing + 24 idk
tab m14_1, nolabel
gen four_anc = .
replace four_anc = 1 if inrange(m14_1, 4, 97)
replace four_anc = 0 if inrange(m14_1, 0, 3)
label variable four_anc "At least four antenatal visits"
label define four_anc_labels 0 "No" 1 "Yes"
label values four_anc four_anc_labels
tab four_anc
tab four_anc, missing // 33 missing

****************************************************************
*dependent varialbe: natal care

*Binary variable: place of delivery
* Create the binary outcome variable: delivery in healthcare facility
tab m15_1, missing // 15 missing
tab m15_1, nolabel
gen delivery_hospital = .
replace delivery_hospital = 0 if m15_1 == 11 | m15_1 == 12
replace delivery_hospital = 1 if m15_1 == 21 | m15_1 == 22 | m15_1 == 23 | m15_1 == 31
label define delivery_hospital_labels 0 "Home or other location" 1 "Public health facility"
label values delivery_hospital delivery_hospital_labels
label variable delivery_hospital "Delivery at the healthcare facility"
tab delivery_hospital
tab delivery_hospital, missing // 15 missing

*Binary variable: skilled assitance
*Create a binary variable equal to 1 if the woman delivered a birth with the assistance of an obstetrician/gynaecologist, family doctor, other doctor, nurse and/or midwife
tab m3a_1, missing
tab m3a_1, nolabel
tab m3b_1, missing
tab m3b_1, nolabel
tab m3c_1, missing
tab m3c_1, nolabel
tab m3d_1, missing
tab m3d_1, nolabel
tab m3g_1, missing
tab m3g_1, nolabel
tab m3h_1, missing
tab m3h_1, nolabel
tab m3k_1, missing
tab m3k_1, nolabel
gen miss_m3a = missing(m3a_1)
gen miss_m3b = missing(m3b_1)
gen miss_m3c = missing(m3c_1)
gen miss_m3d = missing(m3d_1)
gen miss_m3g = missing(m3g_1)
gen miss_m3h = missing(m3h_1)
gen miss_m3k = missing(m3k_1)
*check if all indicators are the same
gen same_missing = (miss_m3a == miss_m3b) & (miss_m3a == miss_m3c) & (miss_m3a == miss_m3d) & ///
                   (miss_m3a == miss_m3g) & (miss_m3a == miss_m3h) & (miss_m3a == miss_m3k)
tab same_missing

gen skilled_assist = .
replace skilled_assist = 1 if m3a_1 == 1 | m3b_1 == 1 | m3c_1 == 1
replace skilled_assist = 0 if m3a_1 == 0 & m3b_1 == 0 & m3c_1 == 0
label variable skilled_assist "Delivery with skilled assiatance"
label define skilled_assist_labels 0 "No" 1 "Yes"
label values skilled_assist skilled_assist_labels
tab skilled_assist, missing 





****************************************************************

*dependent variable: postnatal care

*Binary variable of early postnatal care
tab m71_1, nolabel 
tab m71_1, missing //904 missing + 23 idk
tab m72_1, nolabel
tab m72_1, missing //903 missing 
gen miss71 = missing(m71_1) 
gen miss72 = missing(m72_1)
tab miss71 miss72 // missings in these two vars is aligned


* Set early_postnatal_care to 1 if checkup was by skilled provider within 2 days
// Skilled providers: 11 (Family doctor), 12 (nurse/midwife), 14 (other doctor))
// Timing within 2 days: 100-116, 145, 199, 201, 202
gen early_pnc = 0
replace early_pnc = 1 if inlist(m72_1, 11, 12, 14) & inlist(m71_1, 100, 101, 102, 103, 104, 105, 106, 107, 108, 109, 110, 111, 112, 115, 116, 145, 199, 201, 202) 
replace early_pnc = . if inlist(m71_1, . , 998) | inlist(m72_1, .)
label define early_pnc_labels 1 "Within 2 days/Skilled provider" 0 "After 2 days/Never attended/Unskilled provider"
label values early_pnc early_pnc_labels
label variable early_pnc "Early postnatal care attendence"
tab early_pnc
tab early_pnc, missing // 929 missing


*Binary variable of post-delivery check-up for the child

* 1 if received check-up, 0 if no check-up, and . if don't know (missing values)
tab m70_1, nolabel
tab m70_1, missing // 17 missing + 21 idk
gen child_pnc = .
replace child_pnc = 1 if m70_1 == 1   // received check-up
replace child_pnc = 0 if m70_1 == 0   // did not receive check-up
replace child_pnc = . if m70_1 == 8   // don't know
label define child_pnc_labels 1 "Check-up withtin 2 months" 0 "No check-up within 2 months"
label values child_pnc child_pnc_labels
label variable child_pnc "Post-delivery check-up of the child"
tab child_pnc, missing // 38 missing




***********************************************************************



*X
*Channel 1: Family Planning messages on TV 
tab v384b, missing // there are 10 missing. they are the same for the other two X
tab v384b, nolabel
gen tv_fp_exposure = .
replace tv_fp_exposure = 1 if v384b == 1
replace tv_fp_exposure = 0 if v384b == 0
tab tv_fp_exposure, missing // 10 missing

*Channel 2: Family Planning messsages on Radio
tab v384a, missing
tab v384a, nolabel
gen radio_fp_exposure = .
replace radio_fp_exposure = 1 if v384a == 1
replace radio_fp_exposure = 0 if v384a == 0
tab radio_fp_exposure, missing // 10 missing



*Channel 3: Family Planning messages on Newspaper/Magazine
tab v384c, missing
tab v384c, nolabel
gen print_fp_exposure = .
replace print_fp_exposure = 1 if v384c == 1
replace print_fp_exposure = 0 if v384c == 0
tab print_fp_exposure, missing // 10 missing





*Covariates
tab v012, nolabel
tab v012, missing
gen age = v012
label variable age "Respondent's current age"
tab age, missing

tab v106, nolabel
tab v106, missing
gen education = v106
label define education_labels 0 "no education" 1 "primary" 2 "secondary" 3 "higher"
label values education education_labels
label variable education "Highest educational level"
tab education, missing

tab v190, nolabel
tab v190, missing
gen wealth = v190
label define wealth_labels 1 "poorest" 2 "poorer" 3 "middle" 4 "richer" 5 "richest"
label values wealth wealth_labels
label variable wealth "Wealth Index"
tab wealth, missing


tab v025, nolabel
tab v025, missing
gen rural = .
replace rural = 1 if v025 == 2
replace rural = 0 if v025 == 1
label define rural_labels 0 "urban" 1 "rural" 
label values rural rural_labels
label variable rural "Rural Index"
tab rural, missing


tab bord_01, missing
gen birth_order = bord_01
label variable birth_order "Birth order number"
tab birth_order, missing


tab v367, nolabel
tab v367, missing //23 missing
gen desired_child = .  
replace desired_child = 1 if v367 == 1  // Assign 1 for "wanted" when v367 is 1
replace desired_child = 0 if inlist(v367, 2, 3)  // Assign 0 for "mistimed/unwanted" when v367 is 2 or 3
label define desired_child_labels 1 "wanted" 0 "mistimed/unwanted"  
label values desired_child desired_child_labels 
label variable desired_child "Wanted last child"
tab desired_child, missing // 23 missing


tab v501, missing
tab v501, nolabel
gen married = 0
replace married = 1 if v501 == 1
label define married_labels 1 "married" 0 "not married"  
label values married married_labels 
label variable married "Current marital status"
tab married


tab v701, missing //6 missing
tab v701, nolabel
gen partner_edu = v701 if inlist(v701, 0, 1, 2, 3)
label define partner_edu_labels 0 "no education" 1 "primary" 2 "secondary" 3 "higher"
label values partner_edu partner_edu_labels
label variable partner_edu "Partner's education level"
tab partner_edu, missing // 6 missing

tab v730, missing //122 missing
gen partner_age = v730
label variable partner_age "Partner's age"
tab partner_age, missing // 122 missing


tab v151, missing
tab v151, nolabel
gen hh_head_male = .
replace hh_head_male = 0 if v151 == 2
replace hh_head_male = 1 if v151 == 1
label define hh_head_male_labels 0 "female" 1 "male"
label values hh_head_male hh_head_male_labels
label variable hh_head_male "Sex of household head"
tab hh_head_male


tab v024, missing
tab v024, nolabel
gen region = v024
label define region_labels 1 "Dushanbe" 2 "GBAO" 3 "Sughd" 4 "DRS" 5 "Khatlon"
label values region region_labels
label variable region "Region"
tab region


tab v467d, missing
tab v467d, nolabel
gen distance_healthf = .
replace distance_healthf = 0 if v467d == 2
replace distance_healthf = 1 if v467d == 1
label define distance_healthf_labels 0 "not a big problem" 1 "big problem"
label values distance_healthf distance_healthf_labels
label variable distance_healthf "Distance to health facility"
tab distance_healthf
tab distance_healthf, nolabel


tab v467c, missing
tab v467c, nolabel
gen money_treatment = .
replace money_treatment = 0 if v467c == 2
replace money_treatment = 1 if v467c == 1
label define money_treatment_labels 0 "not a big problem" 1 "big problem"
label values money_treatment money_treatment_labels
label variable money_treatment "Getting money needed for treament"
tab money_treatment
tab money_treatment, nolabel

tab v467b, missing
tab v467b, nolabel
gen permission_healthf = .
replace permission_healthf = 0 if v467b == 2
replace permission_healthf = 1 if v467b == 1
label define permission_healthf_labels 0 "not a big problem" 1 "big problem"
label values permission_healthf permission_healthf_labels
label variable permission_healthf "Getting money needed for treament"
tab permission_healthf
tab permission_healthf, nolabel
 




*Women Empowerment: 
tab v743a, missing //115 missing
tab v743a, nolabel
gen healthcare_decision = .
replace healthcare_decision = 1 if inlist(v743a, 1, 2)  // "respondent has a say"
replace healthcare_decision = 0 if inlist(v743a, 4, 5, 6)  // "respondent has no say"
label define healthcare_decision_lbl 0 "respondent has no say" 1 "respondent has a say"
label values healthcare_decision healthcare_decision_lbl
tab healthcare_decision, missing //115 missing

tab v743b, missing //117 missing
tab v743b, nolabel
gen purchase_decision = .
replace purchase_decision = 1 if inlist(v743b, 1, 2)  // "respondent has a say"
replace purchase_decision = 0 if inlist(v743b, 4, 5, 6)  // "respondent has no say"
label define purchase_decision_lbl 0 "respondent has no say" 1 "respondent has a say"
label values purchase_decision purchase_decision_lbl
tab purchase_decision, missing // 117 missing

tab v743f, missing //123 missing
tab v743f, nolabel
gen husband_money_decision = .
replace husband_money_decision = 1 if inlist(v743f, 1, 2)  // "respondent has a say"
replace husband_money_decision = 0 if inlist(v743f, 4, 6, 7)  // "respondent has no say"
label define husband_money_decision_lbl 0 "respondent has no say" 1 "respondent has a say"
label values husband_money_decision husband_money_decision_lbl
tab husband_money_decision, missing // 123 missing

tab v743d, missing //118 missing
tab v743d, nolabel
gen family_visits_decision = .
replace family_visits_decision = 1 if inlist(v743d, 1, 2)  // "respondent has a say"
replace family_visits_decision = 0 if inlist(v743d, 4, 5, 6)  // "respondent has no say"
label define family_visits_decision_lbl 0 "respondent has no say" 1 "respondent has a say"
label values family_visits_decision family_visits_decision_lbl
tab family_visits_decision, missing //118 missing




tab v744a, missing //4 missing + 171 idk
tab v744a, nolabel
tab v744b, missing // 4 missing + 156 idk
tab v744b, nolabel
tab v744c, missing // 5 missing +219 idk
tab v744c, nolabel
tab v744d, missing // 6 missing + 339 idk
tab v744d, nolabel
tab v744e, missing // 4 missing + 229 idk
tab v744e, nolabel


gen partner_violence_justified = .
replace partner_violence_justified = 1 if ///
    v744a == 0 & v744b == 0 & v744c == 0 & v744d == 0 & v744e == 0
replace partner_violence_justified = 0 if ///
    (v744a == 1 | v744b == 1 | v744c == 1 | v744d == 1 | v744e == 1) & ///
    inlist(v744a, 0, 1) & inlist(v744b, 0, 1) & inlist(v744c, 0, 1) & inlist(v744d, 0, 1) & inlist(v744e, 0, 1)
label define partner_violence_justified_lbl 0 "partner is justified in hitting/beating his wife" 1 "partner is not justified in hitting/beating his wife"
label values partner_violence_justified partner_violence_justified_lbl
tab partner_violence_justified, nolabel
tab partner_violence_justified, missing //508 missing


tab v745a, missing // 8 missing
tab v745a, nolabel
gen owns_house = .
replace owns_house = 1 if inlist(v745a, 1, 2, 3)  // "respondent owns a house alone/jointly"
replace owns_house = 0 if inlist(v745a, 0)  // "respondent doesn't own a house"
label define owns_house_lbl 0 "respondent doesn't own a house" 1 "respondent owns a house alone/jointly"
label values owns_house owns_house_lbl
tab owns_house, missing // 8 missing







tab b4_01, missing
tab b4_01, nolabel
gen male_child = .
replace male_child = 1 if b4_01 == 1
replace male_child = 0 if b4_01 == 2
tab  male_child

*the variable below is extremely unbalanced
tab b0_01, missing
tab b0_01, nolabel
gen multiple_births = .
replace multiple_births = 1 if b0_01 == 2 | b0_01 == 3
replace multiple_births = 0 if b0_01 == 0
tab multiple_births






*More Covariates for the model with outcome var Early Postnatal Care
tab m18_1, missing // 13 missing + 243 idk
tab m18_1, nolabel
gen baby_size = .
replace baby_size = 1 if m18_1 == 1 | m18_1 == 2                   // Large: very large or larger than average
replace baby_size = 2 if m18_1 == 3                                // Average
replace baby_size = 3 if m18_1 == 4 | m18_1 == 5                   // Small: smaller than average or very small
replace baby_size = . if m18_1 == 8
label define baby_size_labels 1 "Large" 2 "Average" 3 "Small"
label values baby_size baby_size_labels
label variable baby_size "Perception of baby's size at birth"
tab baby_size, missing // 256 missing


tab m15_1, missing // 15 missing
tab m15_1, nolabel
gen delivery_place = .
replace delivery_place = 0 if m15_1 == 11 | m15_1 == 12
replace delivery_place = 1 if m15_1 == 21 | m15_1 == 22 | m15_1 == 23 | m15_1 == 31
label define place_of_delivery_labels 0 "Home or other location" 1 "Public health facility"
label values delivery_place place_of_delivery_labels
label variable delivery_place "Place of Delivery"
tab delivery_place, missing // 15 missing

tab m14_1, missing // 9 missing + 24 idk
tab m14_1, nolabel
gen anc_visits = m14_1
replace anc_visits = . if m14_1 == 98
tab anc_visits, missing // 33 missing


*age education wealth rural birth_order desired_child married partener_educ partner_age hh_head_sex region distance_healthf money_treatment permission_healthf healthcare_decision purchase_decision male_child multiple_births baby_size delivery_place anc_visits

**************************************************************************


*IVs
tab v159, missing // 8 missing
tab v159, nolabel
gen tv_freq = .
replace tv_freq = 1 if v159 == 2 
replace tv_freq = 0 if v159 == 0 | v159 == 1
tab tv_freq, missing
tab tv_freq, nolabel // 8 missing 


egen com_tv_fp = mean(tv_fp_exposure), by(v001)

tab v158, missing
tab v158, nolabel
gen radio_freq = .
replace radio_freq = 1 if v158 == 2 
replace radio_freq = 0 if v158 == 0 | v158 == 1
tab radio_freq, missing
tab radio_freq, nolabel

egen com_radio_fp = mean(radio_fp_exposure), by(v001)

tab v157, missing // 1 missing
tab v157, nolabel
gen print_freq = .
replace print_freq = 1 if v157 == 2 
replace print_freq = 0 if v157 == 0 | v157 == 1
tab print_freq, missing
tab print_freq, nolabel // 1 missing

egen com_print_fp = mean(print_fp_exposure), by(v001)



save "H:\DHS\DHS_2012_cleaned.dta", replace
*** there are 3482 observations in the above data set


/////////////////////////////////////////////////////////////////////////



















* Load the second dataset (DHS 2017)
"PATH_TO_DHS_DATA/DHS_2012_TJ.DTA", clear

* Create common variables to be merged later
gen year = 2017


*dependent variable: ANC

* Recode and create variables for DHS 2017 dataset 

*find out how many women had children of their own or currently pregnant, to see who prom the sample is eligible for Maternal Healthcare Services
gen anc_eligible = v201 > 0
label define yesno 0 "Not eligible" 1 "Eligible"
label values anc_eligible yesno
tab anc_eligible


tab v208 if anc_eligible == 1

gen recent_birth = v208 > 0 if anc_eligible == 1
label define rb 0 "No birth in last 5 yrs" 1 "Birth in last 5 yrs"
label values recent_birth rb
tab recent_birth
tab recent_birth, nolabel
*Delete all observations that take value 0 for recent_birth

keep if recent_birth == 1


* Recode and create variables for DHS 2012 dataset 

*dependent variable: ANC


*Continuous number of anc visits
tab m14_1, missing //24 idk
tab m14_1, nolabel
gen num_visits = 0
replace num_visits = m14_1
replace num_visits= . if m14_1 == 98
tab num_visits
tab num_visits, missing // 24 missing

*Binary variable for early anc visit in the first 3 months
tab m13_1, missing // 305 missing + 17 idk
tab m13_1, nolabel
gen early_anc = .
replace early_anc= . if m13_1 == 98 
replace early_anc = 1 if m13_1 <= 3
replace early_anc = 0 if m13_1 > 3 & m13_1 < . & m13_1 != 98
tab early_anc
tab early_anc, missing //322 missing


* Continuous variable for timing of the first antenatal check-up
tab m13_1, missing // 305 missing + 17 idk
tab m13_1, nolabel
gen timing_anc = .
replace timing_anc = . if m13_1 == 98 
replace timing_anc = m13_1 if m13_1 >= 0 & m13_1 <= 11
label variable timing_anc "Timing of first antenatal check-up (months)"
tab timing_anc
tab timing_anc, missing //322 missing

* Binary variable for at least four antenatal visits
tab m14_1, missing // 24 idk
tab m14_1, nolabel
gen four_anc = .
replace four_anc = 1 if inrange(m14_1, 4, 97)
replace four_anc = 0 if inrange(m14_1, 0, 3)
label variable four_anc "At least four antenatal visits"
label define four_anc_labels 0 "No" 1 "Yes"
label values four_anc four_anc_labels
tab four_anc
tab four_anc, missing // 24 missing

****************************************************************
*dependent varialbe: natal care

*Binary variable: place of delivery
* Create the binary outcome variable: delivery in healthcare facility
tab m15_1, missing
tab m15_1, nolabel
gen delivery_hospital = .
replace delivery_hospital = 0 if m15_1 == 11 | m15_1 == 12 | m15_1 == 96
replace delivery_hospital = 1 if m15_1 == 21 | m15_1 == 22 | m15_1 == 23 | m15_1 == 24  | m15_1 == 26 | m15_1 == 31 | m15_1 == 36
label define delivery_hospital_labels 0 "Home or other location" 1 "Public health facility"
label values delivery_hospital delivery_hospital_labels
label variable delivery_hospital "Delivery at the healthcare facility"
tab delivery_hospital
tab delivery_hospital, missing 

*Binary variable: skilled assitance
*Create a binary variable equal to 1 if the woman delivered a birth with the assistance of an obstetrician/gynaecologist, family doctor, other doctor, nurse and/or midwife
tab m3a_1, missing
tab m3a_1, nolabel
tab m3b_1, missing
tab m3b_1, nolabel
tab m3c_1, missing
tab m3c_1, nolabel
tab m3d_1, missing
tab m3d_1, nolabel
tab m3g_1, missing
tab m3g_1, nolabel
tab m3h_1, missing
tab m3h_1, nolabel
tab m3k_1, missing
tab m3k_1, nolabel
gen miss_m3a = missing(m3a_1)
gen miss_m3b = missing(m3b_1)
gen miss_m3c = missing(m3c_1)
gen miss_m3d = missing(m3d_1)
gen miss_m3g = missing(m3g_1)
gen miss_m3h = missing(m3h_1)
gen miss_m3k = missing(m3k_1)
*check if all indicators are the same
gen same_missing = (miss_m3a == miss_m3b) & (miss_m3a == miss_m3c) & (miss_m3a == miss_m3d) & ///
                   (miss_m3a == miss_m3g) & (miss_m3a == miss_m3h) & (miss_m3a == miss_m3k)
tab same_missing

gen skilled_assist = .
replace skilled_assist = 1 if m3a_1 == 1 | m3b_1 == 1 | m3c_1 == 1
replace skilled_assist = 0 if m3a_1 == 0 & m3b_1 == 0 & m3c_1 == 0
label variable skilled_assist "Delivery with skilled assiatance"
label define skilled_assist_labels 0 "No" 1 "Yes"
label values skilled_assist skilled_assist_labels
tab skilled_assist, missing 






****************************************************************

*dependent variable: postnatal care


*Binary variable of early postnatal care
tab m71_1, nolabel 
tab m71_1, missing //1594 missing + 63 idk
tab m72_1, nolabel
tab m72_1, missing //1594 missing + 2 other
gen miss71 = missing(m71_1) 
gen miss72 = missing(m72_1)
tab miss71 miss72 // missings in these two vars is aligned


* Set early_postnatal_care to 1 if checkup was by skilled provider within 2 days
//Skilled providers: 11 (Family doctor), 12 (nurse/midwife), 13 (other doctor). 14 (nurse)
// Timing within 2 days: ...., 201, 202
gen early_pnc = 0
replace early_pnc = 1 if inlist(m72_1, 11, 12, 13, 14) & inlist(m71_1, 100, 101, 102. 103, 104, 105, 107, 112, 113, 201, 202)
replace early_pnc = . if inlist(m71_1, . , 998) | inlist(m72_1, .)
label define early_pnc_labels 1 "Within 2 days/Skilled provider" 0 "After 2 days/Never attended/Unskilled provider"
label values early_pnc early_pnc_labels
label variable early_pnc "Early postnatal care attendence"
tab early_pnc
tab early_pnc, missing // 1657 missing


*Binary variable of post-delivery check-up for the child

* 1 if received check-up, 0 if no check-up, and . if don't know (missing values)
tab m70_1, nolabel
tab m70_1, missing // 22 idk
gen child_pnc = .
replace child_pnc = 1 if m70_1 == 1   // received check-up
replace child_pnc = 0 if m70_1 == 0   // did not receive check-up
replace child_pnc = . if m70_1 == 8   // don't know
label define child_pnc_labels 1 "Check-up withtin 2 months" 0 "No check-up within 2 months"
label values child_pnc child_pnc_labels
label variable child_pnc "Post-delivery check-up of the child"
tab child_pnc, missing // 22 missing




***********************************************************************



*X
*Channel 1: Family Planning messages on TV 
tab v384b, missing 
tab v384b, nolabel
gen tv_fp_exposure = .
replace tv_fp_exposure = 1 if v384b == 1
replace tv_fp_exposure = 0 if v384b == 0
tab tv_fp_exposure, missing 

*Channel 2: Family Planning messsages on Radio
tab v384a, missing
tab v384a, nolabel
gen radio_fp_exposure = .
replace radio_fp_exposure = 1 if v384a == 1
replace radio_fp_exposure = 0 if v384a == 0
tab radio_fp_exposure, missing 



*Channel 3: Family Planning messages on Newspaper/Magazine
tab v384c, missing
tab v384c, nolabel
gen print_fp_exposure = .
replace print_fp_exposure = 1 if v384c == 1
replace print_fp_exposure = 0 if v384c == 0
tab print_fp_exposure, missing 




*Covariates
tab v012, nolabel
tab v012, missing
gen age = v012
label variable age "Respondent's current age"
tab age, missing

tab v106, nolabel
tab v106, missing
gen education = v106
label define education_labels 0 "no education" 1 "primary" 2 "secondary" 3 "higher"
label values education education_labels
label variable education "Highest educational level"
tab education, missing

tab v190, nolabel
tab v190, missing
gen wealth = v190
label define wealth_labels 1 "poorest" 2 "poorer" 3 "middle" 4 "richer" 5 "richest"
label values wealth wealth_labels
label variable wealth "Wealth Index"
tab wealth, missing


tab v025, nolabel
tab v025, missing
gen rural = .
replace rural = 1 if v025 == 2
replace rural = 0 if v025 == 1
label define rural_labels 0 "urban" 1 "rural" 
label values rural rural_labels
label variable rural "Rural Index"
tab rural, missing


tab bord_01, missing
gen birth_order = bord_01
label variable birth_order "Birth order number"
tab birth_order, missing


tab v367, nolabel
tab v367, missing
gen desired_child = .  
replace desired_child = 1 if v367 == 1  // Assign 1 for "wanted" when v367 is 1
replace desired_child = 0 if inlist(v367, 2, 3)  // Assign 0 for "mistimed/unwanted" when v367 is 2 or 3
label define desired_child_labels 1 "wanted" 0 "mistimed/unwanted"  
label values desired_child desired_child_labels 
label variable desired_child "Wanted last child"
tab desired_child, missing 


tab v501, missing
tab v501, nolabel
gen married = 0
replace married = 1 if v501 == 1
label define married_labels 1 "married" 0 "not married"  
label values married married_labels 
label variable married "Current marital status"
tab married


tab v701, missing // 142 missing & 7 idk
tab v701, nolabel
gen partner_edu = v701 if inlist(v701, 0, 1, 2, 3)
label define partner_edu_labels 0 "no education" 1 "primary" 2 "secondary" 3 "higher"
label values partner_edu partner_edu_labels
label variable partner_edu "Partner's education level"
tab partner_edu, missing // 149 missing

tab v730, missing //142 missing
gen partner_age = v730
label variable partner_age "Partner's age"
tab partner_age, missing // 142 missing


tab v151, missing
tab v151, nolabel
gen hh_head_male = .
replace hh_head_male = 0 if v151 == 2
replace hh_head_male = 1 if v151 == 1
label define hh_head_male_labels 0 "female" 1 "male"
label values hh_head_male hh_head_male_labels
label variable hh_head_male "Sex of household head"
tab hh_head_male


tab v024, missing
tab v024, nolabel
gen region = v024
label define region_labels 1 "Dushanbe" 2 "GBAO" 3 "Sughd" 4 "DRS" 5 "Khatlon"
label values region region_labels
label variable region "Region"
tab region


tab v467d, missing
tab v467d, nolabel
gen distance_healthf = .
replace distance_healthf = 0 if v467d == 2
replace distance_healthf = 1 if v467d == 1
label define distance_healthf_labels 0 "not a big problem" 1 "big problem"
label values distance_healthf distance_healthf_labels
label variable distance_healthf "Distance to health facility"
tab distance_healthf
tab distance_healthf, nolabel


tab v467c, missing
tab v467c, nolabel
gen money_treatment = .
replace money_treatment = 0 if v467c == 2
replace money_treatment = 1 if v467c == 1
label define money_treatment_labels 0 "not a big problem" 1 "big problem"
label values money_treatment money_treatment_labels
label variable money_treatment "Getting money needed for treament"
tab money_treatment
tab money_treatment, nolabel

tab v467b, missing
tab v467b, nolabel
gen permission_healthf = .
replace permission_healthf = 0 if v467b == 2
replace permission_healthf = 1 if v467b == 1
label define permission_healthf_labels 0 "not a big problem" 1 "big problem"
label values permission_healthf permission_healthf_labels
label variable permission_healthf "Getting money needed for treament"
tab permission_healthf
tab permission_healthf, nolabel
 




*Women Empowerment vars: 
tab v743a, missing // 142 missing
tab v743a, nolabel
gen healthcare_decision = .
replace healthcare_decision = 1 if inlist(v743a, 1, 2)  // "respondent has a say"
replace healthcare_decision = 0 if inlist(v743a, 4, 5, 6)  // "respondent has no say"
label define healthcare_decision_lbl 0 "respondent has no say" 1 "respondent has a say"
label values healthcare_decision healthcare_decision_lbl
tab healthcare_decision, missing //142 missing

tab v743b, missing //142 missing
tab v743b, nolabel
gen purchase_decision = .
replace purchase_decision = 1 if inlist(v743b, 1, 2)  // "respondent has a say"
replace purchase_decision = 0 if inlist(v743b, 4, 5, 6)  // "respondent has no say"
label define purchase_decision_lbl 0 "respondent has no say" 1 "respondent has a say"
label values purchase_decision purchase_decision_lbl
tab purchase_decision, missing // 142 missing

tab v743f, missing //168 missing
tab v743f, nolabel
gen husband_money_decision = .
replace husband_money_decision = 1 if inlist(v743f, 1, 2)  // "respondent has a say"
replace husband_money_decision = 0 if inlist(v743f, 4, 6, 7)  // "respondent has no say"
label define husband_money_decision_lbl 0 "respondent has no say" 1 "respondent has a say"
label values husband_money_decision husband_money_decision_lbl
tab husband_money_decision, missing // 168 missing

tab v743d, missing // 142missing
tab v743d, nolabel
gen family_visits_decision = .
replace family_visits_decision = 1 if inlist(v743d, 1, 2)  // "respondent has a say"
replace family_visits_decision = 0 if inlist(v743d, 4, 5, 6)  // "respondent has no say"
label define family_visits_decision_lbl 0 "respondent has no say" 1 "respondent has a say"
label values family_visits_decision family_visits_decision_lbl
tab family_visits_decision, missing //142 missing


tab v744a, missing // 126 idk
tab v744a, nolabel
tab v744b, missing // 108 idk
tab v744b, nolabel
tab v744c, missing // 137 idk
tab v744c, nolabel
tab v744d, missing // 247 idk
tab v744d, nolabel
tab v744e, missing // 137 idk
tab v744e, nolabel




gen partner_violence_justified = .
replace partner_violence_justified = 1 if ///
    v744a == 0 & v744b == 0 & v744c == 0 & v744d == 0 & v744e == 0
replace partner_violence_justified = 0 if ///
    (v744a == 1 | v744b == 1 | v744c == 1 | v744d == 1 | v744e == 1) & ///
    inlist(v744a, 0, 1) & inlist(v744b, 0, 1) & inlist(v744c, 0, 1) & inlist(v744d, 0, 1) & inlist(v744e, 0, 1)
label define partner_violence_justified_lbl 0 "partner is justified in hitting/beating his wife" 1 "partner is not justified in hitting/beating his wife"
label values partner_violence_justified partner_violence_justified_lbl
tab partner_violence_justified, nolabel
tab partner_violence_justified, missing //389 missing


tab v745a, missing 
tab v745a, nolabel
gen owns_house = .
replace owns_house = 1 if inlist(v745a, 1, 2, 3)  // "respondent owns a house alone/jointly"
replace owns_house = 0 if inlist(v745a, 0)  // "respondent doesn't own a house"
label define owns_house_lbl 0 "respondent doesn't own a house" 1 "respondent owns a house alone/jointly"
label values owns_house owns_house_lbl
tab owns_house, missing 


tab b4_01, missing
tab b4_01, nolabel
gen male_child = .
replace male_child = 1 if b4_01 == 1
replace male_child = 0 if b4_01 == 2
tab  male_child

*the variable below is  unbalanced
tab b0_01, missing
tab b0_01, nolabel
gen multiple_births = .
replace multiple_births = 1 if b0_01 == 2 | b0_01 == 3
replace multiple_births = 0 if b0_01 == 0
tab multiple_births






*More covariates for the model with outcome var Early Postnatal Care
tab m18_1, missing // 169 idk
tab m18_1, nolabel
gen baby_size = .
replace baby_size = 1 if m18_1 == 1 | m18_1 == 2                   // Large: very large or larger than average
replace baby_size = 2 if m18_1 == 3                                // Average
replace baby_size = 3 if m18_1 == 4 | m18_1 == 5                   // Small: smaller than average or very small
replace baby_size = . if m18_1 == 8
label define baby_size_labels 1 "Large" 2 "Average" 3 "Small"
label values baby_size baby_size_labels
label variable baby_size "Perception of baby's size at birth"
tab baby_size, missing // 169 missing


tab m15_1, missing
tab m15_1, nolabel
gen delivery_place = .
replace delivery_place = 0 if m15_1 == 11 | m15_1 == 12 | m15_1 == 96
replace delivery_place = 1 if m15_1 == 21 | m15_1 == 22 | m15_1 == 23 | m15_1 == 24  | m15_1 == 26 | m15_1 == 31 | m15_1 == 36
label define delivery_place_labels 0 "Home or other location" 1 "Public health facility"
label values delivery_place delivery_place_labels
label variable delivery_place "Delivery at the healthcare facility"
tab delivery_place
tab delivery_place, missing 

tab m14_1, missing // 24 idk
tab m14_1, nolabel
gen anc_visits = m14_1
replace anc_visits = . if m14_1 == 98
tab anc_visits, missing // 24 missing



**************************************************************************


*IVs
tab v159, missing 
tab v159, nolabel
gen tv_freq = .
replace tv_freq = 1 if v159 == 2 
replace tv_freq = 0 if v159 == 0 | v159 == 1
tab tv_freq, missing
tab tv_freq, nolabel 


egen com_tv_fp = mean(tv_fp_exposure), by(v001)

tab v158, missing
tab v158, nolabel
gen radio_freq = .
replace radio_freq = 1 if v158 == 2 
replace radio_freq = 0 if v158 == 0 | v158 == 1
tab radio_freq, missing
tab radio_freq, nolabel

egen com_radio_fp = mean(radio_fp_exposure), by(v001)

tab v157, missing 
tab v157, nolabel
gen print_freq = .
replace print_freq = 1 if v157 == 2 
replace print_freq = 0 if v157 == 0 | v157 == 1
tab print_freq, missing
tab print_freq, nolabel 

egen com_print_fp = mean(print_fp_exposure), by(v001)



save "H:\DHS\DHS_2017_cleaned.dta", replace


* Append the two datasets together
use "PATH_TO_DHS_DATA/DHS_2012_TJ.DTA", clear
append using "H:\DHS\DHS_2017_cleaned.dta"

* analysis on the combined data




*The hypothesis is that the effect of the FP on MHU is influenced by women empowerment.
*Enpowered women are more likely to attend maternal health activities after being exposed to FP messages. 


****Generate Empowerment index:*****
gen empowerment = 0
* Add values of each relevant decision-making and media exposure variable to the empowerment index
replace empowerment = empowerment + healthcare_decision
replace empowerment = empowerment + purchase_decision
replace empowerment = empowerment + husband_money_decision 
replace empowerment = empowerment + family_visits_decision
replace empowerment = empowerment + partner_violence_justified 
replace empowerment = empowerment + owns_house 
label variable empowerment "Women's Empowerment Index (0-6)"
tab empowerment, missing
summarize empowerment

tab healthcare_decision
tab purchase_decision
tab husband_money_decision
tab family_visits_decision
tab partner_violence_justified
tab owns_house
















*-------------------------------BREAK LINE----------------------------------------------------------
















**************************************
* Missing values 
local vars age num_visits timing_anc tv_fp_exposure radio_fp_exposure ///
    print_fp_exposure empowerment early_anc four_anc delivery_hospital ///
    skilled_assist early_pnc child_pnc education wealth rural ///
    birth_order desired_child married hh_head_male region distance_healthf ///
    money_treatment permission_healthf male_child multiple_births year ///
    healthcare_decision purchase_decision husband_money_decision ///
    family_visits_decision partner_violence_justified owns_house ///
    baby_size delivery_place anc_visits

*info about missings
display as text "----------------------------------------------------"
display as text "VARIABLE     Missing  Non-Missing   Total     % Missing"
display as text "----------------------------------------------------"

foreach var of local vars {
    quietly count if missing(`var')
    local miss = r(N)
    
    quietly count if !missing(`var')
    local nomiss = r(N)

    local total = `miss' + `nomiss'
    local percent = round((`miss' / `total') * 100, 0.1)

    display as result "`var'" _col(15) %6.0f `miss' _col(27) %6.0f `nomiss' ///
        _col(41) %6.0f `total' _col(52) %6.1f `percent'
}

display as text "----------------------------------------------------"

		
			
*******************************************************
* Summary Statistics*


*** general summary stats for all vars*
* ----- 1. Continuous variable -----

summarize age

* ----- 2. Discrete (count) variables -----
summarize num_visits timing_anc birth_order

* Export 
sysdir set PLUS "C:\Users\vatanb01\ado\plus"
!mkdir C:\Users\vatanb01\ado\plus
ssc install asdoc
*
local file "discrete_outcomes.doc"

asdoc summarize num_visits timing_anc, save(primary_stats.doc) replace title(Table 1: Summary Statistics for Discrete Outcome Variables)



* ----- 3. Binary variables (use tabulate for proportions/frequencies) -----
foreach var in early_anc four_anc delivery_hospital skilled_assist early_pnc child_pnc ///
    tv_fp_exposure radio_fp_exposure print_fp_exposure rural desired_child married ///
    hh_head_male distance_healthf money_treatment permission_healthf male_child ///
    multiple_births year healthcare_decision purchase_decision husband_money_decision ///
    family_visits_decision partner_violence_justified owns_house {
    tabulate `var'
}

* ----- 4. Categorical (Nominal) variable -----
tabulate region

* ----- 5. Categorical (Ordinal) variables -----
tabulate education
tabulate wealth
tabulate baby_size
asdoc tab empowerment, append (primary_stats.doc) title(Table 1: Summary Statistics for Empowerment Index)
summarize age num_visits anc_visits timing_anc birth_order
		
tabstat age num_visits anc_visits timing_anc birth_order, statistics(mean sd min max)
			
		
		


***************************************************************************************



/////////////////////////////////////////////



* * * * Survey design * * * * 
capture drop wt psu_id strata_id
gen wt = v005/1e6                       // v005 has 6 implied decimals
egen psu_id    = group(year v021)       // make PSU unique by year
egen strata_id = group(year v022)       // make strata unique by year
svyset psu_id [pweight = wt], strata(strata_id) vce(linearized) singleunit(centered)

* ALL the controls
global controls age i.education i.wealth rural birth_order desired_child married ///
                hh_head_male i.region distance_healthf male_child multiple_births i.year
////////////////////////////////////////////////////////////////////
				
				
				
				
				
			
/////THE ORIGINSL MODELS

* Continuous outcome

svy: regress timing_anc tv_fp_exposure $controls


*Count outcome

*svy: glm num_visits i.tv_fp_exposure $controls, family(poisson) link(log) eform(IRR)
svy: poisson num_visits tv_fp_exposure $controls
nlcom (pct_tv: 100*(exp(_b[tv_fp_exposure]) - 1))


*Binary outcomes 

local bin_outcomes early_anc four_anc delivery_hospital skilled_assist early_pnc child_pnc
*local bin_outcomes early_anc four_anc early_pnc 
foreach y of local bin_outcomes {
	svy: logit `y' tv_fp_exposure $controls
	margins, dydx(tv_fp_exposure) predict(pr) post
}
*
///////////////////////////////////////////////////////////////////////////////////

///////////IV MODELS                                            



*IV for continuous outcome 


*MAIN 
svy: ivregress 2sls timing_anc ///
    (tv_fp_exposure = tv_freq com_tv_fp) ///
    $controls

*FIRST STAGE (relevance) 
svy: regress tv_fp_exposure tv_freq com_tv_fp $controls
test tv_freq com_tv_fp   // Adjusted Wald F on excluded instruments

*vslifity
*ssc install ivreg2, replace
*ssc install ranktest
ivreg2 timing_anc (tv_fp_exposure = tv_freq com_tv_fp) ///
      $controls [pweight = wt], cluster(psu_id) first
  


*IV for count outcome 

* MAIN 
ivpoisson gmm num_visits $controls ///
    (tv_fp_exposure = tv_freq com_tv_fp) ///
	[pweight = wt], vce(cluster psu_id)
	
nlcom (pct_tv: 100*(exp(_b[tv_fp_exposure]) - 1))



*FIRST STAGE (relevance)
svy: regress tv_fp_exposure tv_freq com_tv_fp $controls
test tv_freq com_tv_fp

*valididty
ivregress 2sls num_visits (tv_fp_exposure = tv_freq com_tv_fp) $controls
estat firststage
capture noisily estat overid	  
	  
	    

**IV for binary outcomes 


* MAIN 
*local bin_outcomes early_anc four_anc delivery_hospital skilled_assist early_pnc child_pnc
local bin_outcomes early_anc four_anc early_pnc 

foreach y of local bin_outcomes {
    svy: ivprobit `y' (tv_fp_exposure = tv_freq com_tv_fp) $controls
    margins, dydx(tv_fp_exposure) predict(pr) post
}

*FIRST STAGE (relevance)
svy: regress tv_fp_exposure tv_freq com_tv_fp $controls
test tv_freq com_tv_fp   // Adjusted Wald F on excluded instruments

* Validity
*local bin_outcomes early_anc four_anc delivery_hospital skilled_assist early_pnc child_pnc
local bin_outcomes early_anc four_anc early_pnc 


foreach y of local bin_outcomes {
    ivregress 2sls `y' (tv_fp_exposure = tv_freq com_tv_fp) $controls
    estat firststage
    capture noisily estat overid

    ivreg2 `y' (tv_fp_exposure = tv_freq com_tv_fp) ///
          $controls [pweight = wt], cluster(psu_id) first
}
*







/////////////////////////////////////////////////////////////////////////////////////////

*
////Mediation analysis/////

*Mediation for the continuous outcome var
svy: gsem ///
    (empowerment <- tv_fp_exposure $controls, oprobit) ///
    (timing_anc  <- tv_fp_exposure empowerment $controls)

gen byte gsem_sample = e(sample)

*Path tests:

* a-path
test [empowerment]tv_fp_exposure = 0

*b-path:
test [timing_anc]empowerment = 0

*c'-path
test [timing_anc]tv_fp_exposure = 0


* Indirect, direct and total effects:

nlcom ///
    (ab: _b[timing_anc:empowerment] * _b[empowerment:tv_fp_exposure]) ///
    (de: _b[timing_anc:tv_fp_exposure]) ///
    (te: _b[timing_anc:tv_fp_exposure] + ///
         _b[timing_anc:empowerment]*_b[empowerment:tv_fp_exposure])




******************


* Mediation for the count outcome var

svy: gsem ///
    (empowerment <- tv_fp_exposure $controls, oprobit) ///
    (num_visits  <- tv_fp_exposure empowerment $controls, ///
        family(poisson) link(log))

nlcom ///
    (ab_log: _b[num_visits:empowerment] * _b[empowerment:tv_fp_exposure]) ///
    (de_log: _b[num_visits:tv_fp_exposure]) ///
    (te_log: _b[num_visits:tv_fp_exposure] + ///
             _b[num_visits:empowerment]*_b[empowerment:tv_fp_exposure]) ///
    (IRR_indirect: exp( _b[num_visits:empowerment]*_b[empowerment:tv_fp_exposure] )) ///
    (IRR_direct  : exp( _b[num_visits:tv_fp_exposure] )) ///
    (IRR_total   : exp( _b[num_visits:tv_fp_exposure] + ///
                        _b[num_visits:empowerment]*_b[empowerment:tv_fp_exposure] )) ///
    (pct_indirect: 100*( exp( _b[num_visits:empowerment]*_b[empowerment:tv_fp_exposure] ) - 1 )) ///
    (pct_direct  : 100*( exp( _b[num_visits:tv_fp_exposure] ) - 1 )) ///
    (pct_total   : 100*( exp( _b[num_visits:tv_fp_exposure] + ///
                              _b[num_visits:empowerment]*_b[empowerment:tv_fp_exposure] ) - 1 )) ///
    (pm_log: ( _b[num_visits:empowerment]*_b[empowerment:tv_fp_exposure] ) / ///
             ( _b[num_visits:tv_fp_exposure] + ///
               _b[num_visits:empowerment]*_b[empowerment:tv_fp_exposure] ))


************************************


* Binary outcomes 

*local bin_outcomes early_anc four_anc 
*local bin_outcomes delivery_hospital skilled_assist
*local bin_outcomes early_pnc child_pnc
local bin_outcomes early_anc four_anc delivery_hospital skilled_assist early_pnc child_pnc


foreach y of local bin_outcomes {
   
    svy: gsem ///
        (empowerment <- tv_fp_exposure $controls, oprobit) ///
        (`y'         <- tv_fp_exposure empowerment $controls, ///
            family(bernoulli) link(logit))

    * short, auto-unique subpop indicator (avoids name-length issues)
    tempvar sub
    gen byte `sub' = e(sample)

    * ---- Path tests
    test [empowerment]tv_fp_exposure = 0      // a-path
    test [`y']empowerment = 0                   // b-path
    test [`y']tv_fp_exposure = 0              // c'-path

    * ---- Mediation effects: log-odds
    nlcom ///
        (ab_log: _b[`y':empowerment] * _b[empowerment:tv_fp_exposure]) ///
        (de_log: _b[`y':tv_fp_exposure]) ///
        (te_log: _b[`y':tv_fp_exposure] + ///
                 _b[`y':empowerment]*_b[empowerment:tv_fp_exposure]) ///
        (pm_log: ( _b[`y':empowerment]*_b[empowerment:tv_fp_exposure] ) / ///
                 ( _b[`y':tv_fp_exposure] + ///
                   _b[`y':empowerment]*_b[empowerment:tv_fp_exposure] ))

    * ---- Mediation effects: odds ratios + % changes
    nlcom ///
        (OR_indirect: exp( _b[`y':empowerment]*_b[empowerment:tv_fp_exposure] )) ///
        (OR_direct  : exp( _b[`y':tv_fp_exposure] )) ///
        (OR_total   : exp( _b[`y':tv_fp_exposure] + ///
                           _b[`y':empowerment]*_b[empowerment:tv_fp_exposure] )) ///
        (pctOR_indirect: 100*( exp( _b[`y':empowerment]*_b[empowerment:tv_fp_exposure] ) - 1 )) ///
        (pctOR_direct  : 100*( exp( _b[`y':tv_fp_exposure] ) - 1 )) ///
        (pctOR_total   : 100*( exp( _b[`y':tv_fp_exposure] + ///
                                    _b[`y':empowerment]*_b[empowerment:tv_fp_exposure] ) - 1 ))

    
}


* 



******************************************/////////////////////////////////////////////
 






/////////////////////////////////////////////////////////////////////////////	


/// Correlation test////


regress timing_anc tv_fp_exposure $controls
estat vif          
regress num_visits tv_fp_exposure $controls
estat vif

regress early_anc tv_fp_exposure $controls
estat vif

regress four_anc tv_fp_exposure $controls
estat vif

regress early_pnc tv_fp_exposure $controls
estat vif
	
///////////////////////////////////////////////////////////////////////////////	
	
	

	
	









///////////////////////////////////////////////////////////////////////////////////////
*****EXTRACTING IV TABLES******************

cap which esttab
if _rc ssc install estout, replace

eststo clear


*Continuous outcome models

svy: regress timing_anc tv_fp_exposure $controls
eststo OLS

svy: ivregress 2sls timing_anc ///
    (tv_fp_exposure = tv_freq com_tv_fp) ///
    $controls
eststo IV


* Count outcome models

* Survey-weighted Poisson
svy: poisson num_visits tv_fp_exposure $controls
eststo POIS
scalar pct_tv = 100*(exp(_b[tv_fp_exposure]) - 1)
estadd scalar pct_tv, replace

*IVPoisson 
ivpoisson gmm num_visits $controls ///
    (tv_fp_exposure = tv_freq com_tv_fp) ///
    [pweight = wt], vce(cluster psu_id)
eststo IVPOIS
scalar pct_tv = 100*(exp(_b[tv_fp_exposure]) - 1)
estadd scalar pct_tv, replace


*Four-column table 

esttab OLS IV POIS IVPOIS, ///
    mtitles("OLS" "2SLS (IV)" "Poisson" "IV-Poisson") ///
    b(%9.3f) se(%9.3f) ///
    star(* 0.10 ** 0.05 *** 0.01) ///
    label compress noomitted nobaselevels ///
    stats(N pct_tv, fmt(0 1) label("N" "Exposure to FP on TV (%)"))


* Export RTF

esttab OLS IV POIS IVPOIS using "timing_anc_and_numvisits.rtf", replace ///
    mtitles("OLS" "2SLS (IV)" "Poisson" "IV-Poisson") ///
    b(%9.3f) se(%9.3f) ///
    star(* 0.10 ** 0.05 *** 0.01) ///
    label compress noomitted nobaselevels ///
    stats(N pct_tv, fmt(0 1) label("N" "Exposure to FP on TV (%)"))





* Binary outcomes (significant): AMEs for ALL covariates

cap which esttab
if _rc ssc install estout, replace

eststo clear

* Only the three outcomes you kept
local bin_sig early_anc four_anc early_pnc

*Logit AME
foreach y of local bin_sig {
    svy: logit `y' tv_fp_exposure $controls
    margins, dydx(_all) predict(pr) post
    eststo LOGIT_`y'
}

*IV-Probit AME
foreach y of local bin_sig {
    svy: ivprobit `y' (tv_fp_exposure = tv_freq com_tv_fp) $controls
    margins, dydx(_all) predict(pr) post
    eststo IVP_`y'
}

*
local mt_sig "Early ANC" "4+ ANC" "Early PNC"
local pat "1 0 0 1 0 0"


esttab ///
    LOGIT_early_anc LOGIT_four_anc LOGIT_early_pnc ///
    IVP_early_anc   IVP_four_anc   IVP_early_pnc, ///
    mtitles(`mt_sig' `mt_sig') ///
    mgroups("Logit AME" "IV-Probit AME", pattern(`pat') span) ///
    b(%9.3f) se(%9.3f) ///
    star(* 0.10 ** 0.05 *** 0.01) ///
    label compress noomitted nobaselevels varwidth(32) ///
    stats(N, fmt(0) label("Observations")) ///
    title("Binary outcomes (significant) — AMEs of ALL covariates on Pr(Y=1)")


*Export new file

esttab ///
    LOGIT_early_anc LOGIT_four_anc LOGIT_early_pnc ///
    IVP_early_anc   IVP_four_anc   IVP_early_pnc ///
    using "binary_sig_outcomes_allcov_AME.rtf", replace ///
    mtitles(`mt_sig' `mt_sig') ///
    mgroups("Logit AME" "IV-Probit AME", pattern(`pat') span) ///
    b(%9.3f) se(%9.3f) ///
    star(* 0.10 ** 0.05 *** 0.01) ///
    label compress noomitted nobaselevels varwidth(32) ///
    stats(N, fmt(0) label("Observations")) ///
    title("Binary outcomes (significant) — AMEs of ALL covariates on Pr(Y=1)")


//////////////////////////////////////////////////////////////////////////////////////////

	
	
	




		
*************************************************************************************
* EXTRACT SUMMARY STATS




*Education (0 = no education, 1 = primary, 2 = secondary, 3 = higher)

generate no_education = (education==0)
label var no_education "No education"

generate primary = (education==1)
label var primary "Primary education"

generate secondary = (education==2)
label var secondary "Secondary education"

generate higher = (education==3)
label var higher "Higher education"

*******************************************************
*wealth (1 = poorest, 2 = poorer, 3 = middle, 4 = richer, 5 = richest)

generate poorest = (wealth==1)
label var poorest "Poorest"

generate poorer = (wealth==2)
label var poorer "Poorer"

generate middle = (wealth==3)
label var middle "Middle"

generate richer = (wealth==4)
label var richer "Richer"

generate richest = (wealth==5)
label var richest "Richest"

********************************
*region (1= Dushanbe 2 =GBAO 3=Sughd 4=DRS 5 = Khatlon)

generate dushanbe = (region==1)
label var dushanbe "Dushanbe"

generate gbao = (region==2)
label var gbao "GBAO"

generate sughd = (region==3)
label var sughd "Sughd"

generate drs = (region==4)
label var drs "DRS"

generate khatlon = (region==5)
label var khatlon "Khatlon"

*Year
generate year_2017 = (year==2017)




*-------------------------------
*******Define variable groups
* Outcomes
local outcomes_cont timing_anc num_visits
local outcomes_bin  early_anc four_anc delivery_hospital skilled_assist early_pnc child_pnc

**predictor
local predictor_bin tv_fp_exposure

*covariates
local cov_cont      age birth_order
* categorical 
local cov_cat_bins  no_education primary secondary higher ///
                    poorest poorer middle richer richest ///
                    dushanbe gbao sughd drs khatlon
* Binary
local cov_bin       rural desired_child married hh_head_male distance_healthf male_child multiple_births year_2017

*IVs
local ivs_bin       tv_freq
local ivs_cont      com_tv_fp

*-------------------------------
 
tempfile results
capture postclose _tbl
postfile _tbl int seq str14 role str60 variable long N ///
               double No_pct double Yes_pct double Mean double StdDev ///
               double Min double Max ///
               using `results', replace

capture program drop _post_bin
program define _post_bin
    syntax varname, Role(string) SEQ(integer)
    quietly count if !missing(`varlist')
    local N = r(N)
    if (`N'==0) exit

    quietly count if `varlist'==0
    local No = r(N)
    quietly count if `varlist'==1
    local Yes = r(N)

    local No_pct  = 100*`No'/`N'
    local Yes_pct = 100*`Yes'/`N'

    local vlabel : variable label `varlist'
    if "`vlabel'"=="" local vlabel "`varlist'"

    post _tbl (`seq') ("`role'") ("`vlabel'") (`N') (`No_pct') (`Yes_pct') (.) (.) (.) (.)
end

capture program drop _post_cont
program define _post_cont
    syntax varname, Role(string) SEQ(integer)
    quietly summarize `varlist'
    local N    = r(N)
    if (`N'==0) exit
    local Mean = r(mean)
    local SD   = r(sd)
    local Min  = r(min)
    local Max  = r(max)

    
    if (`N' < 2) local SD = 0

    local vlabel : variable label `varlist'
    if "`vlabel'"=="" local vlabel "`varlist'"

    post _tbl (`seq') ("`role'") ("`vlabel'") (`N') (.) (.) (`Mean') (`SD') (`Min') (`Max')
end

*-------------------------------
*Build rows 

local seq = 0

*Continuous
foreach v of local outcomes_cont {
    local ++seq
    quietly _post_cont `v', role("Outcome") seq(`seq')
}

* Binary
foreach v of local outcomes_bin {
    local ++seq
    quietly _post_bin `v', role("Outcome") seq(`seq')
}

*predictor
foreach v of local predictor_bin {
    local ++seq
    quietly _post_bin `v', role("Predictor") seq(`seq')
}

*Covariates: continuous
foreach v of local cov_cont {
    local ++seq
    quietly _post_cont `v', role("Covariate") seq(`seq')
}

* Covariates: categorical
foreach v of local cov_cat_bins {
    local ++seq
    quietly _post_bin `v', role("Covariate") seq(`seq')
}

*Covariates:binary
foreach v of local cov_bin {
    local ++seq
    quietly _post_bin `v', role("Covariate") seq(`seq')
}

*IVs:binary
foreach v of local ivs_bin {
    local ++seq
    quietly _post_bin `v', role("IV") seq(`seq')
}

*IVs:continuous
foreach v of local ivs_cont {
    local ++seq
    quietly _post_cont `v', role("IV") seq(`seq')
}

postclose _tbl

*-------------------------------
*EXPORT

use `results', clear
order seq role variable N No_pct Yes_pct Mean StdDev Min Max
sort seq
drop seq

format No_pct Yes_pct %9.2f
format Mean StdDev Min Max %9.3f

*check
list, noobs sepby(role) abbrev(40)

export excel using "combined_no_yes_continuous_minmax.xlsx", firstrow(variables) replace









# Author
Gulnamo Vatanbekova

Master's Thesis — University of Passau

© 2026 Gulnamo Vatanbekova. All rights reserved.

This repository contains original research code and documentation developed
as part of my master's thesis. The underlying DHS datasets are not included
and are subject to The DHS Program's data access and usage requirements.

The code is published for academic and portfolio purposes. Reproduction,
redistribution, or use of substantial portions of this work without
attribution and permission is not permitted.














