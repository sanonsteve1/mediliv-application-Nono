import io

path = r'h:\Mediliv\frontend\src\app\pages\landing\landing.scss'
with io.open(path, 'r', encoding='utf-8') as fh:
    lines = fh.readlines()

# 1-based inclusive ranges of top-level blocks to drop (services, how, app, store, trust, stars, footer, social)
drop_ranges = [(508, 916)]

keep = []
for idx, line in enumerate(lines, start=1):
    if any(start <= idx <= end for start, end in drop_ranges):
        continue
    keep.append(line)

with io.open(path, 'w', encoding='utf-8', newline='') as fh:
    fh.writelines(keep)

print('lines', len(lines), '->', len(keep))
