import os, glob, re, json

html_dir = os.path.join(os.environ['USERPROFILE'], 'Documents', 'bloom-ritual', 'html')
files = sorted(glob.glob(os.path.join(html_dir, '*.html')))

summary = {}
all_urls = set()

for f in files:
    name = os.path.basename(f)
    content = open(f, 'r', encoding='utf-8').read()
    
    img_srcs = [s for s in re.findall(r'src=["\']([^"\']+)["\']', content) if not s.endswith('.js')]
    bg_urls = re.findall(r'url\(["\']?([^"\'\)]+)["\']?\)', content.replace('&quot;', '"'))
    bg_urls = [u for u in bg_urls if not u.startswith('#')]
    
    # Also find all SVGs
    svgs = re.findall(r'<svg[^>]*>.*?</svg>', content, re.DOTALL)
    
    summary[name] = {
        'images': img_srcs,
        'bg_urls': bg_urls,
        'svg_count': len(svgs)
    }
    for u in img_srcs + bg_urls:
        all_urls.add(u)

out_file = os.path.join(os.environ['USERPROFILE'], 'Documents', 'bloom_ritual_app', 'html_assets.json')
with open(out_file, 'w', encoding='utf-8') as out:
    json.dump({'files': summary, 'all_urls': list(all_urls)}, out, indent=2)

print(f"Total unique asset URLs across all 13 screens: {len(all_urls)}")
for u in sorted(all_urls):
    print("  ", u[:120])
