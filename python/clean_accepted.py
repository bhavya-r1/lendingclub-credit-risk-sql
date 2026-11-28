import csv, sys

csv.field_size_limit(10**9)

src, dst = sys.argv[1], sys.argv[2]

kept = dropped = 0

with open(src, newline='', encoding='utf-8', errors='replace') as f_in, \
     open(dst, 'w', newline='', encoding='utf-8') as f_out:

    reader = csv.reader(f_in)
    writer = csv.writer(f_out)

    header = next(reader)
    writer.writerow(header)

    for row in reader:
        if len(row) == len(header) and row[0].isdigit():
            writer.writerow(row)
            kept += 1
        else:
            dropped += 1

print("kept:", kept, "dropped:", dropped)