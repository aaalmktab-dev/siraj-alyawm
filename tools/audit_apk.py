import sys, zipfile, hashlib

z = zipfile.ZipFile(sys.argv[1])
names = z.namelist()
quran = sorted(n for n in names if '/assets/data/quran/surah_' in n and n.endswith('.json'))
print('quran files in apk:', len(quran))
rows = {n.rsplit('/', 1)[1]: hashlib.sha256(z.read(n)).hexdigest() for n in quran}
try:
    ref = {}
    for line in open('audit/quran_sha256.txt', encoding='utf-8'):
        parts = line.split()
        if len(parts) >= 2 and parts[0].startswith('surah_'):
            ref[parts[0]] = parts[1]
    same = all(rows.get(k) == v for k, v in ref.items()) and len(ref) == len(rows)
    print('quran identical to 1.4.7 baseline:', 'YES' if same else 'NO', '(baseline', len(ref), 'files)')
except FileNotFoundError:
    print('quran baseline file missing')
print('story images in apk:', len([n for n in names if 'story_' in n and n.endswith('.webp')]))
print('story audio in apk:', len([n for n in names if 'story_' in n and n.endswith('.mp3')]))
for n in sorted(n for n in names if 'story_' in n)[:12]:
    print('  asset:', n)
lib = z.read('lib/arm64-v8a/libapp.so')
for s in ['قصص الأنبياء', 'استماع للقصة', 'مصادر المحتوى', 'يرجى اختيار مدينتك', 'مشاركة كصورة']:
    print('utf16 %r count:' % s, lib.count(s.encode('utf-16-le')))
