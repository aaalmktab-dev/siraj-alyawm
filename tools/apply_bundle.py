import glob
import json
import os
import shutil

data = json.load(open('bundle_150.json', encoding='utf-8'))
for path, content in data.items():
    if content is None:
        if os.path.exists(path):
            os.remove(path)
            print('deleted', path)
    else:
        os.makedirs(os.path.dirname(path) or '.', exist_ok=True)
        with open(path, 'w', encoding='utf-8') as f:
            f.write(content)
        print('wrote', path, len(content))

targets = []
for slug in ('yusuf', 'ibrahim', 'nuh', 'ayyub'):
    targets.append((f'story_{slug}.webp', f'assets/images/story_{slug}.webp'))
    targets.append((f'story_{slug}.mp3', f'assets/audio/story_{slug}.mp3'))

for src, dst in targets:
    if not os.path.exists(src):
        candidates = sorted(glob.glob(src.replace('.', ' (*).', 1)))
        if candidates:
            src = candidates[0]
    if os.path.exists(src):
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        shutil.move(src, dst)
        print('moved', src, '->', dst)
    else:
        print('missing', dst)
