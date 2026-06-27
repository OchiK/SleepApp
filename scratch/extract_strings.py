import os
import re
import json

app_dir = "/Users/ken/antigravity/sleep app/SleepApp"
strings = set()

# Regex to match Text("..."), Button("..."), Toggle("..."), Label("...", etc.
# We will match "..."
patterns = [
    r'Text\(\s*"([^"]+)"',
    r'Button\(\s*"([^"]+)"',
    r'Toggle\(\s*"([^"]+)"',
    r'Label\(\s*"([^"]+)"',
    r'\.navigationTitle\(\s*"([^"]+)"',
    r'Section\(\s*"([^"]+)"'
]

for root, _, files in os.walk(app_dir):
    for f in files:
        if f.endswith('.swift'):
            path = os.path.join(root, f)
            with open(path, 'r', encoding='utf-8') as file:
                content = file.read()
                for p in patterns:
                    matches = re.findall(p, content)
                    for m in matches:
                        strings.add(m)

print(f"Found {len(strings)} unique strings.")
with open("/Users/ken/antigravity/sleep app/scratch/extracted_strings.json", "w", encoding='utf-8') as f:
    json.dump(list(strings), f, indent=2, ensure_ascii=False)
