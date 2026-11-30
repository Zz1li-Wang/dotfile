import json, os, pathlib, sys
home = pathlib.Path.home()
data = pathlib.Path(os.environ.get("XDG_DATA_HOME", home / ".local/share")) / "nvim"
conf = pathlib.Path(os.environ.get("XDG_CONFIG_HOME", home / ".config")) / "dotfiles"
spec = json.loads((conf / "languages.json").read_text())
failed = False
for name, version in spec["mason"].items():
    path = data / "mason/packages" / name / "mason-receipt.json"
    try:
        actual = json.loads(path.read_text())["source"]["id"].rsplit("@", 1)[1]
    except (OSError, ValueError, KeyError, IndexError):
        actual = None
    if actual != version:
        failed = True
        print(f"Missing/mismatched Mason: {name} @{version} (actual {actual})")
for parser in spec["parsers"]:
    if not (data / "site/parser" / (parser + ".so")).is_file():
        failed = True
        print("Missing parser:", parser)
sys.exit(failed)
