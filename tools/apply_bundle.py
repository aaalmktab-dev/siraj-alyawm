import json
import os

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
