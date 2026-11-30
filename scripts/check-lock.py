import json, os, pathlib, subprocess, sys
home = pathlib.Path.home()
config = pathlib.Path(os.environ.get("XDG_CONFIG_HOME", home / ".config"))
data = pathlib.Path(os.environ.get("XDG_DATA_HOME", home / ".local/share"))
lock = json.loads((config / "nvim/lazy-lock.json").read_text())
failed = False
profile = os.environ.get("DOTFILES_PROFILE", "development")
optional = {"neojj", "yazi.nvim"}
core = {"lazy.nvim", "catppuccin", "blink_cmp", "fzf-lua", "undotree", "nvim-surround", "nvim-treesitter"}
for name, entry in lock.items():
    p = subprocess.run(["git", "-C", str(data / "nvim/lazy" / name), "rev-parse", "HEAD"], capture_output=True, text=True)
    if not (data / "nvim/lazy" / name).exists() and (name in optional or (profile == "minimal" and name not in core)):
        continue
    if p.stdout.strip() != entry["commit"]:
        print("Mismatch:", name)
        failed = True
sys.exit(failed)
