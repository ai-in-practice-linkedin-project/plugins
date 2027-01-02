# ADR-0004: Git and GitHub work is done only by the AI Delivery Orchestrator

- **Status:** Accepted, ordered by the owner on 2027-01-02; amends ADR-0002

## Context
Each project carried its own copy of the shared Git procedure and of the GitHub agent, with a lock file and a script
that updated them. The AI Delivery Orchestrator applies its own procedure to a project that has no copy. A project with
its own copy keeps using that copy.

## Decision
- `deliverables/git-github.md`, `agents/github-agent.md`, `orchestrator.lock` and `scripts/sync-orchestrator.ps1` are
  removed from the blueprint and from what new projects receive, with the check and the CI step that compared them.
- The instructions for installing a delivered project from a ZIP are removed from `AGENTS.md`, the README and what new
  projects receive.
- Git and GitHub work is done only by the AI Delivery Orchestrator, under the procedure in its repository:
  https://github.com/ai-in-practice-linkedin-project/ai-delivery-orchestrator-blueprint.

## Reason
- The owner's words (translated from Polish): "The orchestrator is only to run that procedure itself, and nobody else."
  And: "From every project and every ZIP, except of course the orchestrator and the guard, delete the guard and the
  GitHub agent."
- While a project had its own copy, that copy applied there instead of the procedure of the orchestrator.
- The ZIP instructions told the assistant to follow the removed files, and let it make the first commit and publish.
  Asked whether to remove them or to point them to the orchestrator, the owner chose to remove them.

## Consequences
- The secret scan and the other checks in CI stay. They are tests, not the procedure.
- The blueprint keeps one agent definition, its project generator agent. New projects receive none, so they have no
  `agents/` folder.
- There are no instructions for installing a project from a ZIP. `/release/`, where such archives were kept, stays
  ignored by Git.
