@echo off
set PYTHONIOENCODING=utf-8
set JOB_SCRAPER_COMPANY_BUDGET=180
cd /d C:\Users\nayar\OneDrive\Desktop\Hiring\data-companies
echo started %date% %time% >> run_full.log
python run_hiring.py --input "C:\Users\nayar\OneDrive\Desktop\Hiring\Copy of Hiring_OCT2026_Links.xlsx" --workers 25 >> run_full.log 2>&1
echo finished %date% %time% >> run_full.log