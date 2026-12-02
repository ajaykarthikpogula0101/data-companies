@echo off
set PYTHONIOENCODING=utf-8
set JOB_SCRAPER_COMPANY_BUDGET=180
cd /d C:\Users\nayar\OneDrive\Desktop\Hiring\data-companies
echo started %date% %time% >> run_cvd.log
python -X utf8 run_cvd_hiring.py --input "Hiring_new_9k_12-10-2026.xlsx" --output hiring_new9k_CVD_delivery.csv --workers 25 >> run_cvd.log 2>&1
echo finished %date% %time% >> run_cvd.log