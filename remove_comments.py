import os
import re

def clean_comments():
    lib_dir = os.path.join("d:\\Smart Emergency", "lib")
    for root, dirs, files in os.walk(lib_dir):
        for file in files:
            if file.endswith(".dart"):
                filepath = os.path.join(root, file)
                with open(filepath, "r", encoding="utf-8") as f:
                    content = f.read()

                # Remove full-line comments (including whitespace before them)
                content = re.sub(r'^[ \t]*//.*?\n', '', content, flags=re.MULTILINE)
                
                # Remove inline comments
                content = re.sub(r'[ \t]*//.*$', '', content, flags=re.MULTILINE)

                # Remove multiple consecutive blank lines created by removal
                content = re.sub(r'\n\s*\n\s*\n', '\n\n', content)

                with open(filepath, "w", encoding="utf-8") as f:
                    f.write(content)

if __name__ == "__main__":
    clean_comments()
    print("Comments removed successfully.")
