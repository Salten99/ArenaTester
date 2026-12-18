from setuptools import setup, find_namespace_packages

setup(
    name="cli-anything-arena",
    version="1.0.0",
    packages=find_namespace_packages(include=["cli_anything.*"]),
    package_data={"cli_anything.arena": ["skills/*.md"]},
    install_requires=[
        "click>=8.0.0",
        "prompt-toolkit>=3.0.0",
    ],
    entry_points={
        "console_scripts": [
            "cli-anything-arena=cli_anything.arena.arena_cli:main",
        ],
    },
    python_requires=">=3.10",
)
