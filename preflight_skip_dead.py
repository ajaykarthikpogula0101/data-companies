"""Pre-flight the pending companies: fast-probe every todo domain and mark
obviously-dead ones as done so the scraper stops grinding on them.

Dead = connection error, TLS error, timeout, or HTTP 4xx/5xx from a plain
GET.  A site that answers 2xx/3xx stays in the todo for real scraping.
"""
import sys
import threading
import time
from concurrent.futures import ThreadPoolExecutor, as_completed

import requests

from run_hiring import read_careers_links

INPUT = "newCompanies_Hiring.xlsx"
PROGRESS = "hiring_newCompanies_CVD_delivery.csv.progress"
TIMEOUT = 7

S = requests.Session()
S.headers["User-Agent"] = ("Mozilla/5.0 (Windows NT 10.0; Win64; x64) "
                           "AppleWebKit/537.36 (KHTML, like Gecko) "
                           "Chrome/125.0.0.0 Safari/537.36")
lock = threading.Lock()
stats = {"done_written": 0, "kept": 0}


def probe(url):
    try:
        r = S.get(url, timeout=TIMEOUT, allow_redirects=True,
                  stream=True)
        r.close()
        return r.status_code
    except requests.exceptions.RequestException:
        return 0


def main():
    rows = read_careers_links(INPUT)
    done = set()
    with open(PROGRESS, encoding="utf-8") as fh:
        for line in fh:
            done.add(line.strip())
    todo = [r for r in rows if "%s|%s" % (r[1], r[2]) not in done]
    print("todo companies: %d" % len(todo))

    def mark_done(key):
        with lock:
            stats["done_written"] += 1
            with open(PROGRESS, "a", encoding="utf-8") as fh:
                fh.write(key + "\n")

    def check(row):
        key = "%s|%s" % (row[1], row[2])
        url = "https://" + row[2]
        status = probe(url)
        if status == 0 or status >= 400:
            mark_done(key)
            return key, "DEAD(%s)" % status
        with lock:
            stats["kept"] += 1
        return key, "OK(%s)" % status

    start = time.time()
    with ThreadPoolExecutor(max_workers=25) as ex:
        futures = [ex.submit(check, r) for r in todo]
        for i, fut in enumerate(as_completed(futures), 1):
            try:
                key, verdict = fut.result()
            except Exception as exc:
                print("ERR %s" % exc)
                continue
            if i % 500 == 0:
                print("[%d/%d] %.0fs" % (i, len(todo), time.time() - start),
                      flush=True)

    print("dead/skipped: %d | kept for scraping: %d | %.0fs"
          % (stats["done_written"], stats["kept"], time.time() - start))


if __name__ == "__main__":
    main()