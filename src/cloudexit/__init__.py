__version__ = "0.1.0"


def health() -> dict[str, str]:
    return {"service": "cloudexit", "edition": "oss-core", "status": "ok"}
