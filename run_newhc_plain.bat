@echo off
set JOB_SCRAPER_DISABLE_RENDER=1
set JOB_SCRAPER_COMPANY_BUDGET=45
set PYTHONIOENCODING=utf-8
cd /d C:\Users\nayar\OneDrive\Desktop\Hiring\data-companies
python run_cvd_hiring.py --input newCompanies_Hiring.xlsx --output hiring_newCompanies_CVD_delivery.csv --workers 15 >> run_newhc.log 2>&1
echo DONE %date% %time% >> run_newhc.log

