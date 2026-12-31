# Project rules

## Workflow
- For any code change, follow the `spec-as-source` skill. Start with an OpenSpec change, not the code.

## Skills (use them, do not work from memory)
- Writing or reviewing scenarios in a spec: use `gherkin-authoring`.
- Writing step definitions, page objects, or running the acceptance tests: use `acceptance-test-authoring`.
- Writing unit tests or building a step test-first: use `tdd`.
- Designing a module, its interface, or where a test seam goes, before writing the code: use `codebase-design`.
- Scanning for security problems or writing security rules: use `opengrep`.
- Proposing, applying or archiving a change: use the matching `openspec-*` skill.

## Implementation loop (mandatory)
- One scenario step at a time: failing acceptance step, one failing unit test, minimal code, pass, commit.
- Show the failing and passing output, then stop and wait for the user before the next step.
- When a scenario goes green, run the opengrep scan and /code-review before starting another.
- Never skip, batch or reorder these. If one seems unnecessary, ask first.

## Commit messages
- Use Conventional Commits: `type(scope): description`.
- Do not add a Claude co-author line.
