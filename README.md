# SDD-BDD-TDD Harness

A starting point for building software with Claude Code, where you agree what to build before any code is written, and tests prove it works.

It is a template. It has no app in it. You add your own.

## What it does

The harness joins three ways of working into one loop:

| Layer | Question it answers | Tool |
| --- | --- | --- |
| SDD (spec driven) | What are we building, and why? | OpenSpec |
| BDD (behavior driven) | How should it behave? | Given / When / Then scenarios, run by cucumber-js (JavaScript) or behave (Python) |
| TDD (test driven) | Does each small piece work? | Unit tests, written before the code |

The loop looks like this:

```
You describe a feature
  -> Claude writes the proposal, specs, design and tasks     (SDD)
  -> you review them, then commit
  -> pick one step from a scenario
       -> its acceptance test fails                          (BDD)
            -> unit test fails, write code, it passes        (TDD, repeat)
       -> the step passes, commit
  -> the whole scenario passes, review and security scan
  -> all scenarios pass, archive the change
```

## What you need

Install these once on your machine:

| Tool | Why | Install (macOS) |
| --- | --- | --- |
| [Claude Code](https://claude.com/claude-code) | Does the work | See the link |
| [OpenSpec](https://github.com/Fission-AI/OpenSpec) | Manages specs and changes | `curl -fsSL https://openspec.dev/cli/install.sh \| sh` |
| Node.js 22 or later | Runs the tests for JavaScript projects, and checks scenario wording for every project | [nodejs.org](https://nodejs.org) |
| Python 3 (only if you choose Python) | Runs the tests for Python projects | [python.org](https://www.python.org) |
| jq | Used by the spec and code guard | `brew install jq` |
| [Betterleaks](https://github.com/betterleaks/betterleaks) | Stops secrets being committed | `brew install betterleaks` |
| [Opengrep](https://github.com/opengrep/opengrep) | Scans code for security problems | `curl -fsSL https://raw.githubusercontent.com/opengrep/opengrep/main/install.sh \| bash` |

The commands here are for macOS. On Windows, check that the links in `.claude/skills/` work, and run the hooks from Git Bash.

## Setup

1. On GitHub, click **Use this template** to create your own repo, or clone this one.
2. Turn on the Git hooks. You need to do this once in every clone:

   ```bash
   git config core.hooksPath .githooks
   ```

3. Choose your language for the acceptance tests. In `openspec/config.yaml`, set `stack:` to `javascript` (the default) or `python`, then commit it.
4. Add a `.gitignore`, then commit it. For JavaScript include `node_modules/`. For Python include `.venv/` and `__pycache__/`.
5. Start Claude Code in the repo folder.

## How to use it

### 1. Plan a feature

```
/openspec-propose "describe your feature here"
```

Start small. One slice of a feature works better than the whole thing.

Claude creates a folder in `openspec/changes/` with four parts. Read them in this order:

1. `proposal.md`: why you are building it
2. `specs/.../spec.md`: what it should do, as Given / When / Then scenarios
3. `design.md`: how to build it, including which parts get unit tests
4. `tasks.md`: the checklist

Check that each rule has a success case and a failure case. This is the best time to change your mind.

### 2. Commit the plan

Ask Claude to commit it. The guard will not allow code edits while spec changes are uncommitted.

### 3. Build it

```
/openspec-apply-change
```

Claude works through one step at a time: failing acceptance test, then unit tests and code, then commit.

The first feature also creates `acceptance-tests/` and the basic app. After that you can run the acceptance tests yourself:

```bash
cd acceptance-tests
npm test                    # JavaScript
python run_acceptance.py    # Python
```

A report is written to `acceptance-tests/reports/`.

### 4. Finish

```
/openspec-archive-change
```

This moves the finished specs into `openspec/specs/`, which describes what your app does today. Commit the result.

### Other commands

| Command | Use it to |
| --- | --- |
| `/openspec-explore` | Think an idea through before planning it |
| `/openspec-update-change` | Change a plan you already made |
| `/openspec-sync-specs` | Copy a change's specs into the main specs without archiving |

## What is checked, and when

| Check | When it runs | Can it block? |
| --- | --- | --- |
| Specs and code are not edited together | When Claude edits a file | Yes |
| Specs and code are not committed together | Every commit | Yes |
| Source code changes come with a test change | Every commit | Yes |
| Opengrep security scan on staged JavaScript, TypeScript and Python | Every commit | Yes |
| Tests pass (runs `npm test` if `package.json` has a test script) | Every commit | Yes |
| No secrets in the commit | Every commit | Yes |
| Commit message follows [Conventional Commits](https://www.conventionalcommits.org) | Every commit | Yes |
| Tests first, one step at a time | While building | No, Claude is asked to do it |

"Claude is asked to" means it is written in the instructions. Claude can still miss it, so keep an eye on the work.

The edit guard only covers Claude's file edits. Shell commands and your own edits skip it, so the commit check catches mixed commits instead. There is no CI yet, so nothing is checked on GitHub after you push.

To run the security scan yourself:

```bash
opengrep scan --error --config security/rules.yaml --exclude=security --exclude=.agents .
```

## Folders explained

```
.
├── .agents/skills/     Instructions Claude follows (the real files)
├── .claude/            Claude Code settings
│   ├── skills/         Links to .agents/skills, so Claude Code finds them
│   ├── hooks/          zone-guard.sh, which keeps spec and code edits apart
│   └── settings.json   Turns the guard on
├── .githooks/          Checks that run when you commit
├── openspec/           The specs
│   ├── config.yaml     Ties SDD, BDD and TDD together
│   ├── specs/          What the app does today
│   ├── changes/        Work in progress, and an archive of finished work
│   └── schemas/        Which documents OpenSpec writes for each change
├── security/           Opengrep rules, and examples that test them
├── CLAUDE.md           Short rules Claude reads at the start of every session
├── LICENSE
└── README.md
```

### Skills in `.agents/skills/`

| Skill | What it teaches Claude | Source |
| --- | --- | --- |
| `openspec`, `openspec-*` | How to propose, build, update and archive changes | OpenSpec |
| `spec-as-source` | Specs come first and drive the code | intent-driven-dev |
| `gherkin-authoring` | How to write good scenarios, including failure cases | intent-driven-dev, with one rule added |
| `acceptance-test-authoring` | How to run scenarios as tests | intent-driven-dev |
| `tdd` | How to write unit tests before code | Matt Pocock |
| `codebase-design` | How to design code that is easy to test | Matt Pocock |
| `opengrep` | How to scan code and write security rules | Opengrep |

### `openspec/config.yaml`

This is the file to edit if you want to change how the loop works.

| Setting | What it does |
| --- | --- |
| `schema` | Which set of documents each change gets |
| `skillsScope` | Keeps the OpenSpec skills inside this repo |
| `stack` | Language for the acceptance tests |
| `context` | Background Claude reads at every step |
| `rules` | How to write each document |
| `operations` | How to build: the loop itself |

Add your project's own details under `context`, such as what the app is and which tools it uses.

### `security/`

`rules.yaml` has five starting rules, each written once for JavaScript and TypeScript and once for Python: predictable random numbers, secrets printed to the console, weak encryption, and user input reaching a shell command or a file path. They are a starting point, not a full security review. Edit them, or add more rules to the same file for your own project's risks. Rules ending in `-py` are for Python, and the others are for JavaScript and TypeScript. For each rule you add, put a bad and a good example in `rules.js` or `rules.py`, then run the test command below.

`rules.js` and `rules.py` hold good and bad examples that test those rules. They are never run. After changing a rule, run:

```bash
opengrep test --config security/rules.yaml security/rules.js security/rules.py
```

## Making it yours

- **Unit test tool:** none is chosen yet. Claude will need one for your first feature, so say which you want.
- **Python instead of JavaScript:** set `stack: python` in `config.yaml`. The acceptance test skill has a Python version that uses behave.
- **Commit rules:** edit `.githooks/commit-msg` and `CLAUDE.md`.

## Credits

This template builds on:

- [OpenSpec](https://github.com/Fission-AI/OpenSpec)
- [intent-driven-dev/skills](https://github.com/intent-driven-dev/skills) and [openspec-schemas](https://github.com/intent-driven-dev/openspec-schemas), MIT
- [mattpocock/skills](https://github.com/mattpocock/skills), MIT
- [opengrep/skills](https://github.com/opengrep/skills), MIT

Copied skills and schemas keep their license files in their own folders. This repo is under the MIT license.
