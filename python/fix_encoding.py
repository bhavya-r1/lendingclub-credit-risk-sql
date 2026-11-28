import csv

src = "data/accepted_clean.csv"
dst = "data/accepted_utf8.csv"

with open(src, "r", encoding="utf-8", errors="replace", newline="") as f_in:
    with open(dst, "w", encoding="utf-8", newline="") as f_out:
        reader = csv.reader(f_in)
        writer = csv.writer(f_out)

        for row in reader:
            writer.writerow(row)

print("Encoding correction completed.")