with open(r'c:\Users\user\Desktop\KAFE\frontend\src\index.css', 'r', encoding='utf-8') as f:
    content = f.read()

# Fix the specific corrupted part
old = """.item-qty {
  width: 40px;
  text-align: center;
 .receipt-divider {"""

new = """.item-qty {
  width: 40px;
  text-align: center;
}
.receipt-divider {"""

if old in content:
    content = content.replace(old, new)
    with open(r'c:\Users\user\Desktop\KAFE\frontend\src\index.css', 'w', encoding='utf-8') as f:
        f.write(content)
    print("FIXED")
else:
    print("OLD STRING NOT FOUND")
    # Let's try to find it with spaces
    import re
    res = re.search(r'\.item-qty\s*\{\s*width:\s*40px;\s*text-align:\s*center;\s*\.receipt-divider\s*\{', content)
    if res:
        print("FOUND WITH REGEX")
        start, end = res.span()
        # Find the line
        print(f"DEBUG: '{content[start:end]}'")
