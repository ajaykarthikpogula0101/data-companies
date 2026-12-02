"""Backfill the new 'Department' column into the live delivery CSV.

Recomputes the department from the delivered job title using the same
criteria rules the scraper uses, removes stray header lines written by
earlier resumes, and rewrites the file with the new 23-column header.
"""
import csv
import io
import os
import sys

ROOT = os.path.dirname(os.path.abspath(__file__))
if ROOT not in sys.path:
    sys.path.insert(0, ROOT)

from job_scraper.criteria import Criteria  # noqa: E402

criteria = Criteria()
PATH = os.path.join(ROOT, "hiring_new9k_CVD_delivery.csv")
COLUMNS = None
rows = []
with open(PATH, "r", encoding="utf-8-sig", newline="") as handle:
    reader = csv.DictReader(handle)
    COLUMNS = list(reader.fieldnames or [])
    for rec in reader:
        if (rec.get("Seniority Level1") or "") == "Seniority Level1":
            continue
        rows.append(rec)

if "Department" not in COLUMNS:
    COLUMNS.insert(COLUMNS.index("Title_Department") + 1, "Department")
for rec in rows:
    title = rec.get("Job Title", "") or ""
    rec["Department"] = criteria.classify_department(title, "")

with open(PATH, "w", encoding="utf-8-sig", newline="") as handle:
    writer = csv.DictWriter(handle, fieldnames=COLUMNS, extrasaction="ignore")
    writer.writeheader()
    writer.writerows(rows)

print("backfilled %d rows | columns: %s" % (len(rows), ", ".join(COLUMNS)))