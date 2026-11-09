import json, base64, os

step_file = os.path.join(os.environ['USERPROFILE'], '.gemini', 'antigravity', 'brain', '6b878d68-d1f6-46ba-9991-e60eea7126cc', '.system_generated', 'steps', '352', 'output.txt')
data = json.load(open(step_file, 'r', encoding='utf-8'))

img_bytes = base64.b64decode(data['image'])
dest = os.path.join(os.environ['USERPROFILE'], 'Documents', 'bloom_ritual_app', 'assets', 'images', 'sanctuary_bg.png')
with open(dest, 'wb') as f:
    f.write(img_bytes)

print(f"Saved sanctuary_bg.png: {round(len(img_bytes)/1024, 1)} KB")
