---
name: pending
description: Shows how many of the user's packages are pending in Chocolatey's moderation, by status, with the free slots under the limit of 25 and anything that needs attention. Use when the user asks for the pending count, the moderation queue, packages in flight or free slots, and before a merge or a new batch of packages.
argument-hint: "(no arguments)"
allowed-tools: Bash(python3 .claude/skills/pending/pending.py:*)
---

# Pending packages

From the repository's root, run:

```bash
python3 .claude/skills/pending/pending.py
```

Answer with:

1. The first line: how many are pending, how many slots of the 25 are free, and new packages against updates.
2. Whatever is under "Needs a look", with its link. These failed an automated check, wait for the maintainer, or have a
   status that the script doesn't know. Open the package's page to say what is wrong, if it can be read.
3. The counts by status in a small table. List the packages only if the user asks, or if there are few.

- All pending packages count toward the 25, updates too. The limit is soft, so going over it is the user's choice.
- The page doesn't show moderators' comments, so don't say that nobody is waiting for an answer.
- The maintainer's profile page leaves out versions that are still in the automated checks. The script finds those on the
  gallery pages of packages changed on `master` in the last 3 days, so it misses one that is in the checks for longer.
- If the script fails, say so. Never estimate the number, or give one from earlier.
- When only the number is needed, such as in a question to merge a pull request, use `--count`.
