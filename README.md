# plugins

The list `ai-in-practice`: one address from which the plugins of the ai-in-practice projects are installed. The list
only points to them. Each project stays in its own repository, and you install only the plugins you want.

Status on 2026-12-31: installing from this list has been tried in Claude Code and succeeded. The Claude app, claude.ai
and an update have not been tried yet.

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
