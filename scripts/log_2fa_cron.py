#!/usr/bin/env python3

import os
import sys
from datetime import datetime, timezone

from main import generate_totp, load_seed_from_path, SEED_PATH  # reuse your code


def main():
    # 1. Read hex seed from /data/seed.txt
    try:
        seed_hex = load_seed_from_path(SEED_PATH)
    except Exception as e:
        # If seed missing, log a helpful message
        print(f"{datetime.now(timezone.utc).isoformat()} - ERROR: could not read seed: {e}")
        return

    # 2. Generate current TOTP code (same function as API)
    try:
        code = generate_totp(seed_hex)
    except Exception as e:
        print(f"{datetime.now(timezone.utc).isoformat()} - ERROR: could not generate code: {e}")
        return

    # 3. Get current UTC timestamp (critical)
    now_utc = datetime.now(timezone.utc)
    timestamp = now_utc.strftime("%Y-%m-%d %H:%M:%S")

    # 4. Output formatted line
    print(f"{timestamp} - 2FA Code: {code}")


if __name__ == "__main__":
    main()