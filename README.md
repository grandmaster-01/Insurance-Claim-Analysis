# Insurance Claim Analysis

## 📋 Project Overview
This project provides a comprehensive analysis of insurance claims data using SAS (Statistical Analysis System). It combines policy master data with insurance claims history to identify patterns, assess risks, detect potential fraud, and generate actionable insights for insurance companies.

## 🎯 Objectives
- Analyze insurance claim patterns and trends
- Identify high-risk customers based on claim frequency
- Evaluate claim amounts across different demographics and policy types
- Identify top hospitals by total claim amounts
- Detect potential fraudulent claims using logistic regression
- Understand correlations between age, claim frequency, and claim amounts

## 📊 Dataset Information
The analysis uses two primary datasets:
1. **Policy_Master.csv** - Contains customer policy information including Customer_ID, Age, and Policy_Type
2. **Insurance_Claims_History.csv** - Contains historical claims data including Customer_ID, Claim_Amount, Claim_Date, Claim_Status, Hospital_ID, and Diagnosis_Code

## 🔧 Technologies Used
- **SAS (Statistical Analysis System)** - For data processing, statistical analysis, and modeling

## 📁 Project Structure
```
Insurance-Claim-Analysis/
│
├── README.md                                          # Project documentation
├── Project_3.sas                                      # Main SAS analysis script
└── Project 3 insights-Insurance Claims Analysis.pdf   # Analysis insights and findings
```

## 🚀 Key Features & Analysis Steps

### 1. Data Integration
- Imports policy master and claims history datasets
- Merges datasets on Customer_ID to create unified view

### 2. Customer Claims Summary
- Calculates total claims per customer
- Computes average claim amounts per customer

### 3. Risk Assessment
- Flags high-risk customers (>3 claims)
- Categorizes customers into High/Low risk levels

### 4. Demographic Analysis
- Analyzes claim amounts by age groups
- Evaluates claims by policy type
- Identifies trends and patterns

### 5. Hospital Analysis
- Identifies top 5 hospitals by total claim amount
- Helps understand hospital-claim relationships

### 6. Correlation Analysis
- Examines relationships between age, claim frequency, and claim amounts
- Provides insights into risk factors

### 7. Fraud Detection
- Uses logistic regression to identify potential fraudulent claims
- Analyzes rejected claims as proxy for fraud
- Considers claim amount, hospital ID, and diagnosis code as predictors

### 8. Timeline Analysis
- Transposes claims data for temporal analysis
- Enables trend identification over time

## 💻 Usage

### Prerequisites
- SAS software installed (SAS 9.4 or later recommended)
- Access to the required CSV datasets:
  - Policy_Master.csv
  - Insurance_Claims_History.csv

### Running the Analysis
1. Update the file paths in `Project_3.sas` to point to your dataset locations:
   ```sas
   proc import datafile="YOUR_PATH/Policy_Master.csv"
   proc import datafile="YOUR_PATH/Insurance_Claims_History.csv"
   ```

2. Open `Project_3.sas` in SAS
3. Run the entire script or execute steps individually
4. Review the generated outputs and tables

## 📈 Analysis Outputs
The script generates several output tables:
- `customer_claims_summary` - Claims statistics per customer
- `customer_risk` - Risk level categorization
- `claim_analysis` - Claims by age and policy type
- `top_5_hospitals` - Highest claim volume hospitals
- `claim_freq` - Claim frequency analysis
- Correlation matrix for age, claim count, and amounts
- Logistic regression results for fraud detection

## 📄 Documentation
For detailed insights and findings, refer to `Project 3 insights-Insurance Claims Analysis.pdf`

## 🤝 Contributing
Contributions, issues, and feature requests are welcome!

## 📝 License
This project is available for educational and research purposes.

## 👤 Author
**grandmaster-01**

---
*This project demonstrates the application of statistical analysis techniques to insurance claims data for business intelligence and risk management.*