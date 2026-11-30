import json, os, pathlib, sys
home = pathlib.Path.home()
data = pathlib.Path(os.environ.get("XDG_DATA_HOME", home / ".local/share")) / "nvim"
conf = pathlib.Path(os.environ.get("XDG_CONFIG_HOME", home / ".config")) / "dotfiles"
spec = json.loads((conf / "languages.json").read_text())
failed = False
for name, version in spec["mason"].items():
    path = data / "mason/packages" / name / "mason-receipt.json"
    try:
        receipt = json.loads(path.read_text())
        actual = receipt["source"]["id"].rsplit("@", 1)[1]
        for executable in receipt.get("links", {}).get("bin", {}):
            if not os.access(data / "mason/bin" / executable, os.X_OK):
                failed = True
                print("Missing Mason executable:", executable)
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
