@echo off
set JOB_SCRAPER_DISABLE_RENDER=1
set JOB_SCRAPER_COMPANY_BUDGET=45
set JOB_SCRAPER_SEARCH_TIMEOUT=5
set JOB_SCRAPER_SEARCH_ATTEMPTS=1
set JOB_SCRAPER_SEARCH_BUDGET=1
set JOB_SCRAPER_SEARCH_BUDGET_NO_SITE=2
set PYTHONIOENCODING=utf-8
cd /d C:\Users\nayar\OneDrive\Desktop\Hiring\data-companies
echo started %date% %time% >> run_10nov_last1600.log
python run_cvd_hiring.py --input "NewCompanies_Hiring_10Nov.xlsx" --output "hiring_10Nov_CVDH_last1600.csv" --workers 25 --one-per-level-company --offset 3341 --limit 1600 >> run_10nov_last1600.log 2>&1
echo finished %date% %time% >> run_10nov_last1600.log
