/* Project_3.sas — Insurance Claim Analysis pipeline (steps 2-10, unmodified).

   The upstream Step 1 reads two CSVs (Policy_Master.csv,
   Insurance_Claims_History.csv) from a local path. Those files are not in
   the repo, so this bundle substitutes two small inline DATA steps that
   build the same-named datasets (policy_master, claims_history) with the
   documented columns. Everything from Step 2 onward is the author's code. */

/* --- stand-in for Step 1 (proc import): same datasets, same columns --- */
data policy_master;
    infile datalines dsd truncover;
    input Customer_ID :$8. Age Policy_Type :$12.;
    datalines;
C001,34,Individual
C002,52,Family
C003,45,Individual
C004,29,Family
C005,61,Senior
C006,38,Individual
C007,47,Family
C008,55,Senior
C009,41,Individual
C010,33,Family
;
run;

data claims_history;
    infile datalines dsd truncover;
    input Customer_ID :$8. Claim_Amount Claim_Date :date9. Claim_Status :$12. Hospital_ID :$8. Diagnosis_Code :$8.;
    format Claim_Date date9.;
    datalines;
C001,12000,05JAN2024,Approved,H01,D100
C001,8500,18MAR2024,Approved,H02,D200
C002,4300,22FEB2024,Rejected,H01,D100
C002,15000,09APR2024,Approved,H03,D300
C002,6200,15MAY2024,Approved,H02,D200
C002,9800,30JUN2024,Rejected,H01,D400
C003,5000,11JAN2024,Approved,H02,D200
C004,22000,07FEB2024,Approved,H03,D300
C004,3100,19FEB2024,Rejected,H01,D100
C005,7600,25MAR2024,Approved,H02,D500
C005,4900,02APR2024,Approved,H03,D300
C006,18000,14APR2024,Rejected,H01,D400
C006,2500,21APR2024,Approved,H02,D200
C006,6700,03MAY2024,Approved,H03,D300
C006,9100,17MAY2024,Approved,H01,D100
C007,11200,28MAY2024,Approved,H02,D500
C008,3400,06JUN2024,Rejected,H03,D300
C009,8800,12JUN2024,Approved,H01,D200
C010,14500,24JUN2024,Approved,H02,D400
C010,5300,29JUN2024,Rejected,H03,D300
;
run;

/* Step 2: Sort before merge */
proc sort data=policy_master; by Customer_ID; run;
proc sort data=claims_history; by Customer_ID; run;

/* Step 3: Merge both datasets */
data merged_data;
    merge policy_master(in=a) claims_history(in=b);
    by Customer_ID;
    if a and b;
run;

/* Step 4: Total and average claims per customer */
proc sql;
    create table customer_claims_summary as
    select Customer_ID,
           count(*) as Total_Claims,
           mean(Claim_Amount) as Avg_Claim_Amount
    from merged_data
    group by Customer_ID;
quit;

/* Step 5: Flag high-risk customers */
data customer_risk;
    set customer_claims_summary;
    if Total_Claims > 3 then Risk_Level = "High";
    else Risk_Level = "Low";
run;

/* Step 6: Analyze claim amount by Age and Policy_Type */
proc means data=merged_data noprint;
    class Age Policy_Type;
    var Claim_Amount;
    output out=claim_analysis mean=Avg_Claim_Amount;
run;

/* Step 7: Top 5 hospitals by claim amount */
proc sql;
    create table top_hospitals as
    select Hospital_ID,
           sum(Claim_Amount) as Total_Claim_Amount
    from merged_data
    group by Hospital_ID
    order by Total_Claim_Amount desc;
quit;

data top_5_hospitals;
    set top_hospitals(obs=5);
run;

/* Step 8: Correlation between Age, claim frequency, and amount */
proc sql;
    create table claim_freq as
    select Customer_ID, Age,
           count(*) as Claim_Count,
           sum(Claim_Amount) as Total_Claim_Amount
    from merged_data
    group by Customer_ID, Age;
quit;

proc corr data=claim_freq;
    var Age Claim_Count Total_Claim_Amount;
run;

/* Step 9: Logistic regression (fraud proxy = Claim_Status = 'Rejected') */
data merged_data_log;
    set merged_data;
    if Claim_Status = 'Rejected' then Fraud_Flag = 1;
    else Fraud_Flag = 0;
run;

proc logistic data=merged_data_log descending;
    class Hospital_ID Diagnosis_Code / param=ref;
    model Fraud_Flag = Claim_Amount Hospital_ID Diagnosis_Code;
run;

/* Step 10: Transpose claims for timeline */
proc transpose data=merged_data out=claims_transposed prefix=Claim_;
    by Customer_ID;
    id Claim_Date;
    var Claim_Amount;
run;
