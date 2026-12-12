# Git & GitHub Complete Commands Guide (With Examples & Expected Outcomes)

This guide covers the essential **Git** commands used in daily DevOps and software development — from first-time setup to branching, merging, syncing, and undoing mistakes — with **real examples** and the **exact expected outcome** for each command.

---

## 1. Git Workflow at a Glance

```text
Working Directory  ──(git add)──▶  Staging Area  ──(git commit)──▶  Local Repo  ──(git push)──▶  GitHub (Remote)
  (Edited files)                   (Ready to save)                 (Saved history)               (Shared backup)
```

---

## 2. Installing Git

### 2.1 Windows
* **Option A — Using `winget` (Fastest):**
  ```powershell
  winget install --id Git.Git -e --source winget
  ```
* **Option B — Official Installer:**
  1. Download **Git for Windows** from `https://git-scm.com/download/win`.
  2. Run the `.exe` installer and keep the recommended defaults:
     * Default editor: **Visual Studio Code** (or **Nano**)
     * PATH environment: **Git from the command line and also from 3rd-party software**
     * Line ending conversions: **Checkout Windows-style, commit Unix-style line endings**
  3. Close and reopen **PowerShell** (or **Git Bash**).
* **Expected Outcome:** Installer completes cleanly with no errors.

### 2.2 macOS & Ubuntu Linux
* **macOS:**
  ```bash
  brew install git
  ```
* **Ubuntu / Debian:**
  ```bash
  sudo apt update && sudo apt install -y git
  ```

---

## 3. First-Time Setup & Verification

### 3.1 Check Git Installation
* **Command:** `git --version`
* **Example:**
  ```powershell
  git --version
  ```
* **Expected Outcome:**
  ```text
  git version 2.47.1.windows.1
  ```
  *(Confirms Git is installed and available in your terminal.)*

### 3.2 Configure Your Name & Email
* **Command:** `git config --global`
* **Example:**
  ```powershell
  git config --global user.name "Chari Kajana"
  git config --global user.email "chari@example.com"
  git config --global --list
  ```
* **Expected Outcome:**
  ```text
  user.name=Chari Kajana
  user.email=chari@example.com
  ```
  *(Every commit you make will be stamped with this name and email.)*

### 3.3 Generate & Test SSH Key for GitHub
* **Command:** `ssh-keygen` & `ssh -T git@github.com`
* **Example:**
  ```powershell
  ssh-keygen -t ed25519 -C "chari@example.com"
  Get-Content "$env:USERPROFILE\.ssh\id_ed25519.pub"
  # Paste the output into GitHub -> Settings -> SSH and GPG keys -> New SSH key
  ssh -T git@github.com
  ```
* **Expected Outcome:**
  ```text
  Hi charikajana! You've successfully authenticated, but GitHub does not provide shell access.
  ```

---

## 4. Starting or Cloning a Repository

### 4.1 Initialize a New Local Repository
* **Command:** `git init`
* **Example:**
  ```powershell
  mkdir my-project
  cd my-project
  git init -b main
  ```
* **Expected Outcome:**
  ```text
  Initialized empty Git repository in C:/Chari_Local/my-project/.git/
  ```
  *(Creates a hidden `.git` folder and sets the default branch to `main`.)*

### 4.2 Clone an Existing GitHub Repository
* **Command:** `git clone <repo-url>`
* **Example:**
  ```powershell
  git clone https://github.com/charikajana/DevOpsTraining.git
  ```
* **Expected Outcome:**
  ```text
  Cloning into 'DevOpsTraining'...
  remote: Enumerating objects: 120, done.
  Receiving objects: 100% (120/120), done.
  ```
  *(Downloads the full repository and automatically sets `origin` as the remote.)*

---

## 5. Daily Workflow: Check → Stage → Commit → Push

### 5.1 Check Current Status
* **Command:** `git status` (or short view `git status -sb`)
* **Example:**
  ```powershell
  git status -sb
  ```
* **Expected Outcome:**
  ```text
  ## main...origin/main
   M README.md
  ?? notes.txt
  ```
  * `M` = Modified (tracked file changed)
  * `??` = Untracked (brand-new file not yet added to Git)
  * `A` = Staged (ready to be committed)

### 5.2 View Line-by-Line Changes Before Staging
* **Command:** `git diff`
* **Example:**
  ```powershell
  git diff README.md
  ```
* **Expected Outcome:**
  Shows `+` (green) for added lines and `-` (red) for removed lines in `README.md`.

### 5.3 Stage Files for Commit
* **Command:** `git add <file>` or `git add -A` (all changes)
* **Example:**
  ```powershell
  git add README.md
  # Or stage all modified, new, and deleted files:
  git add -A
  ```
* **Expected Outcome:**
  No error output; running `git status -sb` now shows `A` or `M` in green (staged for commit).

### 5.4 Commit Staged Changes
* **Command:** `git commit -m "<clear message>"`
* **Example:**
  ```powershell
  git commit -m "Add login page and WAR packaging"
  ```
* **Expected Outcome:**
  ```text
  [main 22855bc] Add login page and WAR packaging
   3 files changed, 45 insertions(+), 2 deletions(-)
  ```
  *(Saves a permanent snapshot with commit ID `22855bc` in your local Git history.)*

### 5.5 Push Commits to GitHub
* **Command:** `git push <remote> <branch>`
* **Example:**
  ```powershell
  git push origin main
  ```
* **Expected Outcome:**
  ```text
  To https://github.com/charikajana/DevOpsTraining.git
     c2c81fa..22855bc  main -> main
  ```
  *(Uploads your local commits to GitHub so teammates and GitHub Actions can see them.)*

---

## 6. Branching & Merging (`feature/*` → `dev` → `main`)

### 6.1 List Branches
* **Command:** `git branch` (add `-a` to include remote branches)
* **Example:**
  ```powershell
  git branch -a
  ```
* **Expected Outcome:**
  ```text
  * main
    dev
    remotes/origin/main
  ```
  *(The `*` marks the branch you are currently on.)*

### 6.2 Create & Switch to a New Branch
* **Command:** `git switch -c <branch-name>` *(modern)* or `git checkout -b <branch-name>`
* **Example:**
  ```powershell
  git switch -c feature/login-page
  ```
* **Expected Outcome:**
  ```text
  Switched to a new branch 'feature/login-page'
  ```

### 6.3 Switch Between Existing Branches
* **Command:** `git switch <branch-name>` (or `git checkout <branch-name>`)
* **Example:**
  ```powershell
  git switch dev
  ```
* **Expected Outcome:**
  ```text
  Switched to branch 'dev'
  ```

### 6.4 Merge a Feature Branch into `dev`
* **Command:** `git merge <source-branch>`
* **Example:**
  ```powershell
  git switch dev
  git merge feature/login-page
  ```
* **Expected Outcome:**
  ```text
  Updating a1b2c3d..e4f5g6h
  Fast-forward
   LoginController.java | 28 ++++++++++++++++++++++++++++
  ```
  *(Brings all commits from `feature/login-page` into `dev`.)*

### 6.5 Delete a Merged Branch
* **Command:** `git branch -d <branch-name>`
* **Example:**
  ```powershell
  git branch -d feature/login-page
  ```
* **Expected Outcome:**
  ```text
  Deleted branch feature/login-page (was e4f5g6h).
  ```

---

## 7. Syncing & Checking Remotes

### 7.1 Check Connected Remote URLs
* **Command:** `git remote -v`
* **Example:**
  ```powershell
  git remote -v
  ```
* **Expected Outcome:**
  ```text
  origin  https://github.com/charikajana/DevOpsTraining.git (fetch)
  origin  https://github.com/charikajana/DevOpsTraining.git (push)
  ```

### 7.2 Fetch Remote Info Without Changing Local Files
* **Command:** `git fetch origin`
* **Example:**
  ```powershell
  git fetch origin
  ```
* **Expected Outcome:**
  Downloads new branch/commit metadata from GitHub without modifying your working files.

### 7.3 Pull Latest Changes from GitHub
* **Command:** `git pull origin <branch>`
* **Example:**
  ```powershell
  git pull origin main
  ```
* **Expected Outcome:**
  ```text
  Already up to date.
  ```
  *(Or downloads and merges any new commits pushed by teammates.)*

---

## 8. Viewing Commit History

### 8.1 Compact Commit Log
* **Command:** `git log --oneline -n <count>`
* **Example:**
  ```powershell
  git log --oneline -n 5
  ```
* **Expected Outcome:**
  ```text
  ec705c6 (HEAD -> main, origin/main) Add healthcheck retry in deploy workflow
  8922439 Configure 2-VM stack: Nginx + 2 WebApps + Dozzle
  bc6a625 Add Stage 9 monitoring (Dozzle, Uptime Kuma)
  ```

### 8.2 Inspect a Specific Commit
* **Command:** `git show <commit-sha>`
* **Example:**
  ```powershell
  git show ec705c6 --stat
  ```
* **Expected Outcome:**
  Shows the author, date, commit message, and the exact list of files changed in `ec705c6`.

---

## 9. Undoing Mistakes & Stashing Work

### 9.1 Discard Unstaged Changes in a File
* **Command:** `git restore <file>`
* **Example:**
  ```powershell
  git restore README.md
  ```
* **Expected Outcome:**
  Reverts `README.md` back to the last committed version (local edits in that file are discarded).

### 9.2 Unstage a File (Keep Your Edits)
* **Command:** `git restore --staged <file>`
* **Example:**
  ```powershell
  git restore --staged .env
  ```
* **Expected Outcome:**
  Removes `.env` from the staging area so it won't be committed, while keeping the file on disk.

### 9.3 Safely Undo a Pushed Commit (Creates a New Undo Commit)
* **Command:** `git revert <commit-sha>`
* **Example:**
  ```powershell
  git revert 8922439
  ```
* **Expected Outcome:**
  Opens/creates a new commit that reverses `8922439` without rewriting shared Git history (safe for `main` and `dev`).

### 9.4 Temporarily Save Work Without Committing
* **Command:** `git stash` / `git stash pop`
* **Example:**
  ```powershell
  git stash push -m "WIP login CSS"
  git switch main
  # Later, return and restore your edits:
  git switch feature/login-page
  git stash pop
  ```
* **Expected Outcome:**
  `git stash` saves uncommitted changes and cleans your working tree; `git stash pop` brings them back.

---

## 10. Common Git Errors & Quick Fixes

| Error Message | Cause | Fix |
|---|---|---|
| `fatal: not a git repository` | You are outside the project folder. | `cd` into the folder containing `.git`. |
| `Permission denied (publickey)` | SSH key not added to GitHub or SSH agent. | Add `~/.ssh/id_ed25519.pub` to GitHub SSH Keys and test `ssh -T git@github.com`. |
| `! [rejected] main -> main (non-fast-forward)` | GitHub has commits your laptop doesn't have yet. | Run `git pull --rebase origin main`, then `git push origin main`. |
| `CONFLICT (content): Merge conflict in ...` | Two branches edited the same lines. | Open the file, choose the right code between `<<<<<<<` and `>>>>>>>`, then `git add <file>` and `git commit`. |
| `Please tell me who you are` | `user.name` or `user.email` not set. | Run `git config --global user.name` and `user.email`. |
