import base64
import glob
import json
import os
import sys

pattern = r'C:\Users\steve\.cursor\browser-logs\cdp-response-Page.captureScreenshot-*.json'
files = sorted(glob.glob(pattern), key=os.path.getmtime)
if not files:
    sys.exit('no screenshot responses found')
path = files[-1]
with open(path, 'r', encoding='utf-8') as fh:
    payload = json.load(fh)

data = payload.get('data') or payload.get('result', {}).get('data')
if not data:
    sys.exit(f'no data field in {path}: keys={list(payload.keys())}')

out = sys.argv[1] if len(sys.argv) > 1 else r'C:\Users\steve\.cursor\projects\h-Mediliv\assets\landing-current.jpg'
with open(out, 'wb') as fh:
    fh.write(base64.b64decode(data))
print('saved', out)
