import json, pathlib, re
root = pathlib.Path(__file__).resolve().parents[2]
tools = {}
for line in (root / "manifests/tools.tsv").read_text().splitlines():
    if line.startswith("#"):
        continue
    name, cmd, profile, brew, apt, minimum, required, release = line.split("\t")
    assert name not in tools and cmd and brew and apt, line
    assert profile in ("minimal", "development", "desktop"), line
    assert required in ("yes", "no"), line
    assert minimum == "-" or re.fullmatch(r"\d+(\.\d+)+", minimum), line
    assert release == "-" or re.fullmatch(r"\d+(\.\d+)+", release), line
    tools[name] = cmd
plugins = set()
for line in (root / "manifests/plugins.lock").read_text().splitlines():
    if line.startswith("#"):
        continue
    kind, name, url, commit = line.split("\t")
    assert kind in ("zsh", "tmux") and (kind, name) not in plugins, line
    assert re.fullmatch(r"https://github\.com/[\w.-]+/[\w.-]+", url), line
    assert re.fullmatch(r"[0-9a-f]{40}", commit), line
    plugins.add((kind, name))
languages = json.loads((root / "manifests/languages.json").read_text())
assert set(languages) == {"lsp", "mason", "parsers", "formatters", "runner", "runtime", "test"}
assert len(set(languages["parsers"])) == len(languages["parsers"])
for server, package in languages["lsp"].items():
    assert package is None or package in languages["mason"], server
for name, version in languages["mason"].items():
    assert isinstance(version, str) and version, name
lock = json.loads((root / "home/dot_config/nvim/lazy-lock.json").read_text())
for name, item in lock.items():
    assert re.fullmatch(r"[0-9a-f]{40}", item["commit"]), name
print("Manifest validation passed")
