---
name: next-package
description: Suggests the next new Chocolatey packages to make from the backlog Sheet, as many as asked for or as fit in the free moderation slots, after checking that each is still missing from Chocolatey, may be packaged and can be installed silently. Use when the user asks for the next package or packages, what to package next, or a new batch.
argument-hint: "[quantity]"
allowed-tools: Bash(python3 .claude/skills/next-package/candidates.py:*), Bash(python3 .claude/skills/pending/pending.py:*)
---

# Next packages

Quantity asked for: $ARGUMENTS

This ends with a short list for the user to approve. Don't build anything before they do.

## 1. How many

Run `python3 .claude/skills/pending/pending.py --count` from the repository's root.

- **With a quantity:** suggest that many. If they would go past 25 pending, say by how much, and go on.
- **Without one:** suggest as many as there are free slots, but at most 5. With no free slot, say so and stop.

## 2. What is finished already

Run `python3 .claude/skills/next-package/candidates.py --open-prs`. A pull request that doesn't say to wait is a finished
package that only needs a merge, so it comes before new work. Read it to be sure. Those that say to wait need the user to
become a maintainer first.

## 3. Candidates

The backlog is a Claude Sheet. Its link is in the memory `package-backlog`; if that isn't available, ask the user for it.
Read it with the Claude Docs tools (`guide` with `topic.sheets` first).

1. Sheet "Needs a wait": rows with the Status "Granted" can be built now, so they come first. Read only the Status column
   to find them, because the sheet is long. Their gallery page exists, so for them skip the checks for a free name.
2. Sheet "New packages": it is sorted by popularity. Take the rows with the Status "To do" from the top, a hundred rows or
   so at a time.

Take about three times the quantity. Leave out rows whose "Check first" says that the package exists already or that there
is no program to download. "Virus scan flags" needs a good reason, because such packages often get stuck in moderation.

The Status column lags behind, so check every candidate, with its full name after the `=`:

```bash
python3 .claude/skills/next-package/candidates.py duckduckgo "arc=Arc browser"
```

- **TAKEN:** drop it, and note what it is for step 5.
- **A leftover branch:** look for its pull request and in memory. The package may have been dropped on purpose.
- **Search results:** decide whether one of them is the same software under another id. Moderators turn those down. Search
  for its other names too, such as an older name or the publisher's.
- **NOT CHECKED:** the package isn't cleared. Say so if it stays in the list.

## 4. Check what is left

Stop once enough candidates pass. For each, look at the project's own pages, not only at winget or Scoop:

- **Terms:** may it be downloaded and installed by a script? Note if it is paid, a trial, or needs an account.
- **Silent install:** a zip, a single exe or an MSI is fine. `https://api.winstall.app/apps/<winget id>` gives the installer
  type and link from winget, but not the switches; its version can be old. An installer without a silent mode is possible
  with AutoHotkey (see `automatic/the-semware-editor-tse`), but is more work, so say that.
- **Download:** a direct link from the publisher that works without a browser, preferably with the version in it.
- **Alive:** the newest version and its date. Skip software that is abandoned or replaced.
- **Windows:** a real Windows version. Say if it needs a graphics card, special hardware, or Windows 11, because then the
  test can't show that it works.

If this environment's network blocks the publisher's site, ask once to allow the hosts of the best candidate, not of all.

What can't be settled without building is "not checked", not a pass.

## 5. Answer

Give a table: package id, what it is, popularity, license, install type, and anything to know. Below it:

- the pending count now, and what it would be with these
- candidates that were dropped, one line with the reasons
- rows whose Status in the Sheet is wrong

End with one question: whether to build these. In the same question, offer to correct the Sheet if rows are wrong.
Change the Sheet only after a yes: "Building" for the ones to build, "Skip" with the reason in "Check first" for those that
can't be packaged, and the real status for wrong rows. Read the cells right before writing them.

After a yes, follow the `new-package` skill for each package.
