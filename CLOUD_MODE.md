# CLOUD_MODE.md — Deepsight Cloud-Sandbox to WSL Git-Bundle Shipping Playbook

Customized for **Deepsight** using the confirmed WSL paths:
- **Windows Downloads:** `/mnt/c/users/dell/downloads`
- **Lab Repo:** `~/Projects/deepsight-lab` (`deyoungjohn/deepsight-lab`)
- **Main Code Repo:** `~/Projects/deepsight-lab/deepsight` (`deyoungjohn/deepsight`)
- **PR Worktrees:** `~/Projects/deepsight-lab/worktrees/` (git-excluded inside lab)
- **Applied Bundle State:** `~/.deepsight-applied-bundles.tsv`

---

## One-Time WSL Setup

After applying this bootstrap bundle (or copying `scripts/*.sh`), install both scripts into `~/bin/`:

```bash
mkdir -p ~/bin
cp ~/Projects/deepsight-lab/scripts/fetch-deepsight-bundles.sh ~/bin/
cp ~/Projects/deepsight-lab/scripts/apply-deepsight-bundles.sh ~/bin/
chmod +x ~/bin/fetch-deepsight-bundles.sh ~/bin/apply-deepsight-bundles.sh
grep -qxF 'export PATH="$HOME/bin:$PATH"' ~/.bashrc || echo 'export PATH="$HOME/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc
```

---

## Standard Shipping Loop

1. **Cloud Agent** exports verified `.bundle` files wrapped in `.bundle.zip`:
   - `deepsight-lab-<phase>.bundle.zip` (incremental `main..<branch>`)
   - `deepsight-<phase>.bundle.zip` (`main` for initial bootstrap, then `main..<branch>`)
2. **Human Operator** downloads the `.bundle.zip` file(s) in Windows (landing in `/mnt/c/users/dell/downloads`) and runs in WSL:
   ```bash
   fetch-deepsight-bundles.sh && apply-deepsight-bundles.sh
   ```
3. **Automated Result:**
   - `deepsight-lab` bundle merges cleanly to `main` and pushes to `origin/main`.
   - `deepsight` bundle opens/updates a PR from a temporary worktree inside `~/Projects/deepsight-lab/worktrees/`, polls GitHub Actions checks every 5s (up to 300s), removes the worktree before merging, auto-merges on CI pass, and syncs local `main`.
