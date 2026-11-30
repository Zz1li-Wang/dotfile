"""Back up managed paths before applying; keep both symlinks and resolved content."""
import datetime
import os
from pathlib import Path
import shutil
import subprocess
import sys

home = Path.home()
state = Path(os.environ.get("XDG_STATE_HOME", home / ".local/state")) / "dotfiles"
paths = [".zshrc", ".gitconfig", ".wezterm.lua", ".config/zsh", ".config/nvim",
         ".config/tmux", ".config/tmux-sessionizer", ".config/yazi", ".config/lazygit",
         ".config/git/dotfiles.inc", ".config/dotfiles/languages.json", ".config/dotfiles/profile",
         ".local/bin/tmux-sessionizer"]
profile = os.environ.get("DOTFILES_PROFILE", "development")
if profile == "minimal":
    paths = [p for p in paths if p not in (".config/yazi", ".config/lazygit")]
if profile != "desktop":
    paths.remove(".wezterm.lua")
backup = state / "backups" / datetime.datetime.now().strftime("%Y%m%d-%H%M%S-%f")
backup.mkdir(mode=0o700, parents=True)
for name in paths:
    p = home / name
    if not p.exists() and not p.is_symlink():
        continue
    dest = backup / "original" / name
    dest.parent.mkdir(parents=True, exist_ok=True)
    if p.is_symlink():
        dest.symlink_to(os.readlink(p))
        dest = backup / "resolved" / name
        dest.parent.mkdir(parents=True, exist_ok=True)
    if p.is_dir():
        shutil.copytree(p, dest, symlinks=True, ignore=shutil.ignore_patterns(".git", "plugins") if name == ".config/tmux" else shutil.ignore_patterns(".git"))
    elif p.is_file():
        shutil.copy2(p, dest)
print(backup)
# Chezmoi manages actual files, not legacy directory symlinks. Only unlink
# after successful backup. Original repositories remain untouched.
if "--detach-symlinks" in sys.argv:
    for name in paths:
        p = home / name
        if p.is_symlink():
            if p.is_dir():
                # Old tracked Neovim modules must not survive the directory
                # migration: lazy.nvim would import both old and new specs.
                tracked = []
                if name == ".config/nvim":
                    result = subprocess.run(["git", "-C", str(p.resolve()), "ls-files", "-z"], capture_output=True)
                    if result.returncode == 0:
                        tracked = [os.fsdecode(x) for x in result.stdout.split(b"\0") if x]
                p.unlink()
                shutil.copytree(backup / "resolved" / name, p, symlinks=True)
                for rel in tracked:
                    target = p / rel
                    if target.is_symlink() or target.is_file():
                        target.unlink()

            elif p.is_file():
                p.unlink()
                shutil.copy2(backup / "resolved" / name, p)
            else:
                p.unlink()
