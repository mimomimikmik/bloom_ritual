import os, glob, re
from bs4 import BeautifulSoup
import sys

sys.stdout.reconfigure(encoding='utf-8')

html_dir = os.path.join(os.environ['USERPROFILE'], 'Documents', 'bloom-ritual', 'html')
files = sorted(glob.glob(os.path.join(html_dir, '*.html')))

for f in files:
    name = os.path.basename(f)
    html = open(f, 'r', encoding='utf-8').read()
    soup = BeautifulSoup(html, 'html.parser')
    
    main = soup.find('main') or soup.find('body')
    texts = [t.strip() for t in main.stripped_strings if len(t.strip()) > 1]
    
    print(f"================ {name} ================")
    print("ALL TEXTS (count=%d):" % len(texts))
    print(" // ".join(texts[:30]))
    print()
