@echo off
set PYTHONIOENCODING=utf-8
cd /d C:\Users\nayar\OneDrive\Desktop\Hiring\data-companies
echo started %date% %time% >> run_retry.log
python run_hiring.py --input "C:\Users\nayar\OneDrive\Desktop\Hiring\Copy of Hiring_OCT2026_Links.xlsx" --workers 15 --retry-failures >> run_retry.log 2>&1
echo finished %date% %time% >> run_retry.log