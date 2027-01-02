# plugins

## Project overview

The list `ai-in-practice`: one address from which the plugins of the ai-in-practice projects are installed. The list
only points to them. Each project stays in its own repository, and you install only the plugins you want.

Status on 2026-12-31: installing from this list has been tried in Claude Code and succeeded. The Claude app, claude.ai
and an update have not been tried yet.

The structure of this project comes from AI Chat Blueprint 0.4.0.

## Plugins

| Plugin | What it does | Project |
|---|---|---|
| `logic-auditor` | Examination by a real Designer, Logic Agent and Audit Agent | [logic-auditor](https://github.com/ai-in-practice-linkedin-project/logic-auditor) |

## Installation

Choose one way, not both.

- **Claude app or claude.ai:** Plugins, Add, Add marketplace, enter `ai-in-practice-linkedin-project/plugins`, open the
  plugin and add it. It is then available in chat, in Cowork and in Claude Code signed in to the same account.
- **Claude Code only, version 2.1.275 or newer:**
  `/plugin install logic-auditor --marketplace ai-in-practice-linkedin-project/plugins`
- **Claude Code only, older version:** `/plugin marketplace add ai-in-practice-linkedin-project/plugins`, then
  `/plugin install logic-auditor@ai-in-practice`

What a plugin can do in each place is described in the README of its project.

## Updates

- **Claude app or claude.ai:** select "Check for updates" at this list, then update the plugin. Do not rely on "Sync
  automatically" alone.
- **Claude Code:** `claude plugin update logic-auditor@ai-in-practice`

## Maintaining the list

- A project is listed when it is public, has an approved version and has a skill that a stranger can use.
- The plugin of a project is its subfolder `plugin/`.
- `sha` in `.claude-plugin/marketplace.json` is the full 40-character commit of the project with the merged plugin
  files. Change it after every merge that changes the plugin.
- Do not change the name of the list or of a published plugin: installations are recorded under these names.
- Before publishing, run `claude plugin validate .` in this folder.

## Target LLM compatibility

This project depends on no particular model or vendor. If your AI assistant does not load
`AGENTS.md` automatically, ask it to read that file first. The list is made for Claude: installing from it has been
tried only as the status above says. Which models a plugin was tested with is stated in the README of its project.

## Usage guide

- To use a plugin, follow [Installation](#installation).
- To add a plugin or enter a new commit, follow [Maintaining the list](#maintaining-the-list), then run the checks
  under [Development](#development).

For a text document of this project:

1. Add raw inputs to `sources/` and index them in `SOURCES.md`.
2. Draft in `drafts/`, starting from `templates/SPEC_TEMPLATE.md`.
3. After your approval, freeze the version in `versions/`, update `CHANGELOG.md` and copy the
   documents to `deliverables/`.

## Supported assistants

The rules are in `AGENTS.md`. Codex reads it directly; `CLAUDE.md` imports it for Claude Code and
`.gemini/settings.json` points Gemini CLI to it. With any other assistant, ask it to read `AGENTS.md` first.

## Git and GitHub work

Git and GitHub work in this project, including saving a copy to GitHub, is done only by the
[AI Delivery Orchestrator](https://github.com/ai-in-practice-linkedin-project/ai-delivery-orchestrator-blueprint),
under its own procedure. This project holds no copy of it.

## Development

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/check-structure.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/check-list.ps1
```

See `AGENTS.md` for the rules AI assistants follow in this repository.

## Directory map

```text
.claude-plugin/   marketplace.json, the plugin list
.gemini/          points Gemini CLI to AGENTS.md
.github/          CI (secret scan, checks) and pull request template
docs/adr/         decision records
templates/        SPEC_TEMPLATE.md, VERSION_NOTES.md
sources/          raw inputs, never edited
drafts/           working drafts of the next version
versions/         frozen vX.Y snapshots with notes
deliverables/     current approved documents
examples/         verified outputs
scripts/          check-structure.ps1, check-list.ps1
AGENTS.md  CLAUDE.md  README.md  CHANGELOG.md  SOURCES.md  LICENSE  TEMPLATE_VERSION
```
