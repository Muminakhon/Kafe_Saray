import os

path = r'c:\Users\user\Desktop\KAFE\frontend\src\index.css'
with open(path, 'rb') as f:
    data = f.read()

# Look for the broken part in bytes to avoid encoding/newline issues
broken_part = b'.item-qty {\n  width: 40px;\n  text-align: center;\n .receipt-divider {'
fixed_part = b'.item-qty {\n  width: 40px;\n  text-align: center;\n}\n.receipt-divider {'

# Try with \r\n too
broken_part_win = b'.item-qty {\r\n  width: 40px;\r\n  text-align: center;\r\n .receipt-divider {'
fixed_part_win = b'.item-qty {\r\n  width: 40px;\r\n  text-align: center;\r\n}\r\n.receipt-divider {'

if broken_part in data:
    print("Found unix newlines")
    data = data.replace(broken_part, fixed_part)
elif broken_part_win in data:
    print("Found windows newlines")
    data = data.replace(broken_part_win, fixed_part_win)
else:
    print("Not found in bytes. Printing surrounding data around line 3523...")
    lines = data.splitlines()
    for i in range(max(0, 3520), min(len(lines), 3530)):
        print(f"{i+1}: {lines[i]}")

with open(path, 'wb') as f:
    f.write(data)
