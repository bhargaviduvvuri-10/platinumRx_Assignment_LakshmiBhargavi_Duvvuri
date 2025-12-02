# 01_Time_Converter.py
def minutes_to_human(total_minutes: int) -> str:
    if total_minutes < 0:
        raise ValueError("Minutes must be non-negative")
    hours = total_minutes // 60
    minutes = total_minutes % 60

    if hours > 0:
        hours_part = f"{hours} hr" + ("s" if hours != 1 else "")
        mins_part = f"{minutes} minute" + ("s" if minutes != 1 else "")
        return f"{hours_part} {mins_part}"
    else:
        return f"{minutes} minute" + ("s" if minutes != 1 else "")

if __name__ == "__main__":
    examples = [130, 110, 59, 60, 0]
    for m in examples:
        print(f"{m} -> {minutes_to_human(m)}")
