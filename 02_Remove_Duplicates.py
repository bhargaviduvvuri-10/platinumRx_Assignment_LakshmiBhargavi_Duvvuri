# 02_Remove_Duplicates.py
def remove_duplicate_characters(s: str) -> str:
    seen = set()
    result_chars = []
    for ch in s:
        if ch not in seen:
            seen.add(ch)
            result_chars.append(ch)
    return "".join(result_chars)

if __name__ == "__main__":
    examples = ["banana","aabbcc","Hello, World!",""]
    for ex in examples:
        print(f"'{ex}' -> '{remove_duplicate_characters(ex)}'")
