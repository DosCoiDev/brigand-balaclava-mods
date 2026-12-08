# Regression tests

Run on Windows PowerShell 5.1 from a checkout:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\tests\smoke.ps1
python .\scripts\build_release.py --out dist
```

The smoke test creates synthetic original files and a non-executable marker in a fresh temporary directory. No game installation, original assets, network connection, or administrator privileges are required. Distributed mod payloads are verified against the package manifests.

It covers Main in three story profiles, DLC in fifteen profiles, the two-language Panama overlay and standalone cases, repeat installation, exact restoration, protected story boundaries, edited-image and corrupt-backup refusal, interrupted operations, and installation-record recovery after re-extraction.

The release builder validates image headers, payload hashes, package boundaries, privacy-sensitive path patterns, Markdown file links, and every ZIP entry. Release ZIPs are reproducible with fixed entry timestamps.
