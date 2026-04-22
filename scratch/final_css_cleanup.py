import os

path = r'c:\Users\user\Desktop\KAFE\frontend\src\index.css'
with open(path, 'r', encoding='utf-8') as f:
    lines = f.readlines()

# We want to remove everything from line 3480 to just before line 3609
# (using 0-based indexing: line 3480 is index 3479, line 3609 is index 3608)
start_index = 3479
end_index = 3608

new_lines = lines[:start_index] + lines[end_index:]

with open(path, 'w', encoding='utf-8') as f:
    f.writelines(new_lines)

print(f"Removed {end_index - start_index} lines.")
