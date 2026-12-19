# 2.0 plan dashboard

Page: https://claude.ai/artifact/Y7cMeyNdh9jQkVqNEXBYKK (private; artifact fbf78cd0-b9ea-4565-a44b-c3d68c15e352).
It reads two files: stages.json and branches.json, both made by make.py.
To update: edit the lists in make.py, run it, then run ../map/make_map.py (fills the ticket counts), upload both files to the artifact (upload_asset),
and point datasets/stages and datasets/branches at the new /_blob urls with a fresh updated.at.
