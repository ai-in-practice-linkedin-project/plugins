# Changelog

## Unreleased

### Version delta
- The structure of AI Chat Blueprint 0.4.0 is added to this existing project. The plugin list
  `.claude-plugin/marketplace.json` is unchanged.
- `scripts/check-list.ps1` is new. It checks that the list is valid and that the listed commit of each plugin exists,
  is merged and contains the plugin. `AGENTS.md`, CI and the pull request template name this check.
- `docs/adr/0005-plugin-list-check.md` records the reasons; the owner approved it on 2027-01-02.
- `README.md` keeps its text and gains sections of the blueprint.
- The project holds no copy of the shared Git procedure, of the GitHub agent, of their lock file or of the script that
  updates them, and no instructions for installing a ZIP, as in the blueprint. `AGENTS.md` leaves Git and GitHub work
  to the AI Delivery Orchestrator (ADR-0004).

### Architectural rationale
- The owner wants the project to be an ideal copy of the blueprint. Only what the plugin list needs is added.
- The list check is a separate script because it needs network access to GitHub; the structure check does not.
- The list keeps its path and name because people install from this address.

### Resolved issues
The project had no standard structure, no check scripts and no CI. Nothing checked by itself whether a listed commit exists
and contains the plugin.
