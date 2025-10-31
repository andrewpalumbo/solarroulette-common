from pathlib import Path
from setuptools import setup

ROOT = Path(__file__).parent
VERSION = (ROOT / "VERSION").read_text(encoding="utf-8").strip()

setup(
    name="solarroulette-common",
    version=VERSION,
    description="Common local tools, patches, and miscellaneous configs shared across projects.",
    long_description=(ROOT / "README.md").read_text(encoding="utf-8"),
    long_description_content_type="text/markdown",
    author="",
    url="",
    packages=[],  # no Python package modules; repository provides scripts/patches
    include_package_data=True,
    python_requires=">=3.8",
)