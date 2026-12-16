import os

def is_enterprise_enabled() -> bool:
    return bool(os.getenv("CLOUDEXIT_LICENSE_KEY", "").strip())
