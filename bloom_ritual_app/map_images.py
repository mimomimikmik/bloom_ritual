import os, glob, re, json

html_dir = os.path.join(os.environ['USERPROFILE'], 'Documents', 'bloom-ritual', 'html')
files = sorted(glob.glob(os.path.join(html_dir, '*.html')))

mapping = {}

for f in files:
    name = os.path.basename(f)
    content = open(f, 'r', encoding='utf-8').read()
    
    # find each img tag with its alt and src
    imgs = re.findall(r'<img[^>]+>', content)
    for img in imgs:
        src_m = re.search(r'src=["\']([^"\']+)["\']', img)
        alt_m = re.search(r'alt=["\']([^"\']+)["\']', img)
        data_alt_m = re.search(r'data-alt=["\']([^"\']+)["\']', img)
        if src_m and not src_m.group(1).endswith('.js'):
            src = src_m.group(1)
            alt = alt_m.group(1) if alt_m else (data_alt_m.group(1) if data_alt_m else 'no alt')
            if src not in mapping:
                mapping[src] = []
            mapping[src].append((name, alt[:80]))
            
    # bg urls
    bgs = re.findall(r'url\(["\']?([^"\'\)]+)["\']?\)', content.replace('&quot;', '"'))
    for b in bgs:
        if b.startswith('http'):
            if b not in mapping:
                mapping[b] = []
            mapping[b].append((name, 'CSS background-image'))

for src, occurrences in mapping.items():
    print('SRC:', src)
    for fn, desc in occurrences[:3]:
        print(f'   in {fn}: {desc}')
    print()
