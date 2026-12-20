# 2.0 plan dashboard

Page: https://claude.ai/artifact/6YvPuUnmv8sGPN7vBaYmEq (private; artifact 2cf2a7ec-84c2-49e6-b5eb-4f0a8b2f0eba, a Data-type dashboard rebuilt 2026-12-20 after the old one was gone).
It reads two files: stages.json and branches.json, both made by make.py.
To update: edit the lists in make.py, run it, then run ../map/make_map.py (fills the ticket counts), upload both files to the artifact (upload_asset),
and point datasets/stages and datasets/branches at the new /_blob urls with a fresh updated.at.
