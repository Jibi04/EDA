from pathlib import Path

def path_exists(p) -> bool:
    return Path(p).expanduser().resolve().exists()

def resolve_path(p) -> Path | None:
    path = Path(p).expanduser().resolve()
    if not path_exists(path):
        return None
    return path
