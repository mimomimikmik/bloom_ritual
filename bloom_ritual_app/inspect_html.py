import os, glob, re

html_dir = os.path.join(os.environ['USERPROFILE'], 'Documents', 'bloom-ritual', 'html')
files = sorted(glob.glob(os.path.join(html_dir, '*.html')))

for f in files:
    name = os.path.basename(f)
    content = open(f, 'r', encoding='utf-8').read()
    # Find all img src, background-image urls
    img_srcs = re.findall(r'src=["\']([^"\']+)["\']', content)
    bg_urls = re.findall(r'url\([^)]+\)', content)
    # Find titles / headers
    h1s = re.findall(r'<h[1-4][^>]*>(.*?)</h[1-4]>', content, re.DOTALL)
    print(f'=== {name} ===')
    print('Length:', len(content))
    print('Images:', len(img_srcs))
    for s in img_srcs[:4]:
        print('  img:', s[:100])
    print('Bg URLs:', len(bg_urls))
    for b in bg_urls[:2]:
        print('  bg:', b[:100])
    print('Headings:', [re.sub(r'<[^>]+>', '', h).strip() for h in h1s[:5]])
    print()
