import os, glob, re
from bs4 import BeautifulSoup

html_dir = os.path.join(os.environ['USERPROFILE'], 'Documents', 'bloom-ritual', 'html')
files = sorted(glob.glob(os.path.join(html_dir, '*.html')))

for f in files:
    name = os.path.basename(f)
    html = open(f, 'r', encoding='utf-8').read()
    soup = BeautifulSoup(html, 'html.parser')
    
    # get main or body text elements
    main = soup.find('main') or soup.find('body')
    texts = [t.strip() for t in main.stripped_strings if len(t.strip()) > 1][:25]
    
    print(f"================ {name} ================")
    print(" | ".join(texts[:15]))
    print()
