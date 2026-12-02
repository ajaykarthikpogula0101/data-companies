@echo off
set PYTHONIOENCODING=utf-8
cd /d C:\Users\nayar\OneDrive\Desktop\Hiring\data-companies
echo resumed %date% %time% >> run_cvd.log
python run_cvd_hiring.py --input "Hiring_new_9k_12-10-2026.xlsx" --output hiring_new9k_CVD_delivery.csv --workers 12 >> run_cvd.log 2>&1
echo finished %date% %time% >> run_cvd.log