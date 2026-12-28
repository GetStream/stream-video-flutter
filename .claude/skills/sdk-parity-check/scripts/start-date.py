"""Prints the start date of a parity-check window.

Usage: start-date.py <Nd|Nw|Nm|YYYY-MM-DD>

Weeks are 7 days and months 30. Exits non-zero on anything else.
"""

import datetime
import re
import sys

DAYS_PER_UNIT = {"d": 1, "w": 7, "m": 30}


def main(window: str) -> str:
    match = re.fullmatch(r"(\d+)([dwm])", window)
    if match:
        days = int(match.group(1)) * DAYS_PER_UNIT[match.group(2)]
        return (datetime.date.today() - datetime.timedelta(days=days)).isoformat()
    return datetime.date.fromisoformat(window).isoformat()


if __name__ == "__main__":
    try:
        print(main(sys.argv[1]))
    except (IndexError, ValueError, OverflowError):
        sys.exit(1)
