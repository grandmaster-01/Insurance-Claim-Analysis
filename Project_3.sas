/* Step 1: Import the datasets */
proc import datafile="/home/u64187548/Sas Project/Policy_Master.csv"
    out=policy_master
    dbms=csv
    replace;
    getnames=yes;
run;

proc import datafile="/home/u64187548/Sas Project/Insurance_Claims_History.csv"
    out=claims_history
    dbms=csv
    replace;
    getnames=yes;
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
