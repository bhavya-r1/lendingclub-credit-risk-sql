import csv
import re
import sys

src, table, output = sys.argv[1], sys.argv[2], sys.argv[3]

with open(src, newline='', encoding='utf-8') as f:
    header = next(csv.reader(f))

cols = [
    re.sub(r'\W+', '_', h.strip().lower()).strip('_')
    for h in header
]

sql = (
    "CREATE TABLE " + table + " (" +
    ", ".join('"' + c + '" TEXT' for c in cols) +
    ");"
)

with open(output, 'w', encoding='utf-8', newline='') as f:
    f.write(sql)

print("SQL file created:", output)