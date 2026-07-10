"""
env_loader.py — loads .env into os.environ so Robot Framework %{VAR} syntax works.
Import this as a Library in any suite that needs credentials from .env.
"""
import os
from pathlib import Path
from dotenv import load_dotenv

# Walk up from this file's location to find the .env at the project root
_project_root = Path(__file__).parent.parent
_env_file = _project_root / ".env"
load_dotenv(dotenv_path=_env_file, override=False)
