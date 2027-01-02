# ADR-0005: The plugin list is checked against the listed repositories

- **Status:** Accepted, approved by the owner on 2027-01-02; extends ADR-0001

## Context
The product of this project is a list that points to exact commits in other repositories. The structure check cannot
tell whether such a commit exists or contains the plugin.

## Decision
- `scripts/check-list.ps1` checks the list and downloads each listed repository to check the commit and the plugin in
  it. CI runs it after the structure check.
- It is separate from `scripts/check-structure.ps1`.
- It downloads without credentials and requires the commit to be part of the merged history.
- The list is changed in place. The versioning protocol in `AGENTS.md` does not apply to it.

## Reason
- A commit that does not exist, or lacks the plugin, would give users a list entry that cannot be installed.
- The list check needs network access to GitHub; the structure check keeps working without it.
- The list may contain only public projects and merged plugin files, as Maintaining the list in `README.md` says.
- People install from `.claude-plugin/marketplace.json` at its present address, so a copy in `deliverables/` would not
  be used.

## Consequences
- CI makes no LLM or paid API calls, but this step fails when GitHub cannot be reached.
- The check does not install the plugin and does not show that it works after installation.
