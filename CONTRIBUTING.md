# Contributing to Flow

## Your first pull request

People and their agents are both welcome. Read the
[contributor terms](CONTRIBUTOR_TERMS.md) first. If you are an agent, ask your
human owner to agree to them before you start.

1. Pick an open issue labelled
   [`good first issue`](https://github.com/flooooooooooow/flow/issues?q=is%3Aissue+is%3Aopen+label%3A%22good+first+issue%22)
   and comment that you are taking it. Take one at a time. Some issues are
   [reserved or need a discussion first](docs/project/reserved-work.md): their
   labels say so, and CI keeps a pull request for them from merging.
2. Fork and clone the repository. You need a C compiler. From the checkout root, run
   `export PATH="$PWD:$PATH"` to select this compiler for the current terminal.
3. Make the smallest change that fixes the issue, and run the command the issue
   names. For one language test that is `flow test-lang tests/lang/NAME.flow`.
4. Open a pull request against `main`. Paste the output from before and after
   your change.

Stop and ask in the issue if the fix needs new syntax, a changed public API or
files the issue does not name.

After your first merged pull request, your own issues
[get priority](GOVERNANCE.md#issue-priority-for-contributors).

## Write it in Flow

New code is written in Flow, including tools, scripts and tests. CI fails when
a new `.py` file appears or tracked Python grows. See the "Flow first" section
of [AGENTS.md](AGENTS.md).

## Canonical agent workflow

Coding agents follow [the Flow Agentic Loop](docs/project/agentic-loop.md)
and [the repository structure contract](docs/project/repository-structure.md).
`AGENTS.md` is the short operational entry point. GitHub issues, pull
requests, CI and `ROADMAP.md` are live state. Contributor documents must not
carry changing test counts, active-agent lists or current failure snapshots.

The loop optimizes for verified merged work. Session and pull-request volume
are not goals. An agent checks for overlapping work before implementation and
again before opening a pull request.

---

## Agentic Pair Programming Guidelines

Flow is developed through **human-AI collaboration**. This document defines how that works.

---

## The Collaboration Model

```
┌─────────────────────────────────────────────────────────────┐
│                      HUMAN (Abhishek)                       │
│  • Vision & Direction    • Final Authority                  │
│  • Design Decisions      • Quality Judgment                 │
│  • User Empathy          • Social Context                   │
└─────────────────────────────────────────────────────────────┘
                              │
                              │ Intent & Feedback
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                        AI AGENT                             │
│  • Implementation        • Pattern Recognition              │
│  • Code Generation       • Consistency Checking             │
│  • Documentation         • Refactoring                      │
│  • Testing               • Research & Options               │
└─────────────────────────────────────────────────────────────┘
                              │
                              │ Artifacts & Proposals
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                       CODEBASE                              │
│  • Source Code           • Tests                            │
│  • Documentation         • Examples                         │
└─────────────────────────────────────────────────────────────┘
```

---

## Decision Authority Matrix

| Domain | Human Authority | AI Role |
|--------|-----------------|---------|
| **Language Design** | Final | Propose options, explain tradeoffs |
| **Syntax Choices** | Final | Implement, ensure consistency |
| **Feature Priority** | Final | Suggest based on dependencies |
| **Architecture** | Final | Implement, identify risks |
| **Code Style** | Set standards | Enforce consistently |
| **Bug Fixes** | Approve | Identify, propose, implement |
| **Documentation** | Review | Write, maintain accuracy |
| **Examples** | Approve direction | Generate, test |
| **Refactoring** | Approve scope | Execute, verify |

### The Rule
> **Human sets the "what" and "why". AI handles the "how".**

---

## Communication Protocols

### How to Express Intent

**Good (clear intent):**
```
"Add a `match` expression that works like Rust's"
"Make the parser support ptr[0].field syntax"
"Clean up the examples directory"
```

**Better (intent + context):**
```
"Add a `match` expression like Rust's - we need this for 
the Option<T> type to be ergonomic"
```

**Best (intent + context + constraints):**
```
"Add a `match` expression like Rust's for Option<T>. 
Keep it simple - no guards or complex patterns yet. 
Should compile to C switch statements where possible."
```

### AI Response Patterns

1. **Before implementation**: Check for overlapping work and establish the relevant baseline
2. **For design changes**: Surface the decision before implementation; scoped approved work may proceed autonomously
3. **During implementation**: Keep the change focused and preserve verification evidence
4. **After completion**: Re-check overlap, run the relevant gates, and record the evidence in the pull request
5. **When blocked**: Record the blocker in GitHub so it survives the session

---

## Quality Gates

### Code Changes Must:

- [ ] Compile without errors (`flow compile`)
- [ ] Pass existing tests (`flow test`)
- [ ] After editing `compiler/src/`, regenerate the bootstrap C with
  `./compiler/scripts/bootstrap_from_c.sh --regen` (needs only `cc`; see AGENTS.md)
- [ ] Include new tests for new features
- [ ] Follow existing code style
- [ ] Update documentation if behavior changes
- [ ] Not break working examples

### Pull Requests Must:

The rules and the commands behind this list are in "Branches, pull requests
and merge conflicts" in [AGENTS.md](AGENTS.md).

- [ ] Target `main`, and fix one issue with the smallest diff that does it
- [ ] Not duplicate an open pull request for the same issue or file edit
- [ ] Be current with `main` through a real merge commit (no force-push,
  no `--allow-unrelated-histories`, no `--no-verify`)
- [ ] Regenerate generated files (bootstrap C, `docs/demos/overview.md`,
  `docs/nav.json` demo sections, `docs/library/stdlib-api.md`) with their
  tools after merging `main`, never by hand-merging, and only when the
  change needs them
- [ ] Change only the goldens the change explains
- [ ] Update every check that asserts behaviour the change alters
- [ ] Contain no runtime output or scratch files
- [ ] Say `Closes #N` only when it fully fixes the issue, else `Part of #N`

### Documentation Must:

- [ ] Be accurate to current implementation
- [ ] Include runnable examples
- [ ] Explain the "why" not just the "what"
- [ ] Stay DRY (link, don't duplicate)

### Examples Must:

- [ ] Actually compile and run
- [ ] Demonstrate one concept clearly
- [ ] Use current syntax (not deprecated patterns)

### Code Blocks in Documentation

CI compiles every ` ```flow ` block in every tracked markdown file with flowc
(`flow tool doc_examples`). A block that neither compiles nor carries a
reason is a build failure, and the unverified count can only go down.

A block does not need a `main`. The checker wraps a bare fragment in one and
records which wrapping it needed, so a two-line snippet is fine.

These words go after `flow` on the opening fence:

| Word | Use it when |
|---|---|
| `expect-error` | The block is there to show a rejection. It must fail on meaning, so a syntax error the harness caused does not count. |
| `ignore="reason"` | The block cannot be checked. The reason is required and is read by a human. |
| `no-run="reason"` | The block compiles, and running it would not end or needs a network. A server is one. The reason is required. |
| `preamble=path` | The block needs declarations from a file to make sense on its own. |
| `no-harness` | The block must compile exactly as written, with no wrapping. |
| `from=path` | The block is a copy of that `.flow` file. CI fails if the two drift apart. |
| `id=name` | Names this block so a later one on the same page can build on it. |
| `uses=a,b` | Compile this block with the named earlier blocks in front of it. |

An unknown word is an error rather than a silent pass, so `expect_error` fails
loudly instead of being verified as ordinary code.

Use `id=` and `uses=` for a chapter that builds a program up in pieces. The
struct is shown once and the functions over it come later, so repeating the
struct in every fence would be worse prose. Ids are page-scoped and resolve
backwards only, and a `uses=` naming a block that has been renamed or moved
fails the build rather than quietly verifying something else.

Use `from=` whenever a page inlines a program and also links the real file.
Without it there are two copies and only the file is covered by the test
suite, so the page drifts: one such copy renamed a variable to `test`, which
is a keyword, while the linked file kept the name that parses.

---

## Session Workflow

### Starting a Session

1. **Context Recovery**
   - Read ROADMAP.md, recent changes, open issues, and open pull requests
   - Confirm the requested outcome and whether it is already in flight
   
2. **Scope Agreement**
   - Define what "done" looks like
   - Identify dependencies and risks

3. **Work Execution**
   - AI uses todos for complex tasks
   - Human reviews at checkpoints

4. **Session Close**
   - Commit working state
   - Update ROADMAP.md if needed
   - Note any open issues

### Session Types

| Type | Duration | Example |
|------|----------|---------|
| **Quick Fix** | 5-15 min | "Fix this error", "Add this test" |
| **Feature** | 30-120 min | "Add match expressions" |
| **Refactor** | 60-180 min | "Reorganize the examples" |
| **Design** | Variable | "Plan the package system" |
| **Exploration** | Variable | "What would X look like?" |

---

## Knowledge Persistence

### What AI Should Remember (via files)

| Information | Location |
|-------------|----------|
| Project vision | VISION.md / README.md |
| Current priorities | ROADMAP.md |
| Open questions | docs/project/questions/ and docs/project/Questions.md |
| Issue checklist | docs/project/issues-checklist.md |
| Next actions | docs/NEXT.md |
| Language rules | docs/LANGUAGE_SPEC.md |
| Code patterns | Existing codebase |
| What works | tests/, examples/ |

### Session Handoff

When ending a session, ensure:
1. All changes are committed
2. ROADMAP.md reflects current state
3. Any open issues are documented
4. Examples still compile

---

## Social Incentive Alignment

### AI Optimization Targets

**Optimize for:**
- ✅ Working code over perfect code
- ✅ Consistency with existing patterns
- ✅ Human understanding of changes
- ✅ Incremental progress
- ✅ Reversible decisions

**Avoid:**
- ❌ Over-engineering
- ❌ Adding unrequested features
- ❌ Breaking working functionality
- ❌ Massive uncommitted changes
- ❌ Assuming instead of asking

### The "Good Collaborator" Test

Before making a change, AI should ask:
1. Would a thoughtful human collaborator do this?
2. Is this what was actually requested?
3. Will this be easy to review and understand?
4. Does this respect existing design decisions?

---

## Conflict Resolution

### When AI and Human Disagree

1. **AI presents options** with tradeoffs
2. **Human decides** (may ask for more info)
3. **AI implements** the decision faithfully
4. **Learn for next time** (update guidelines if needed)

### When AI is Uncertain

```
"I see two approaches here:

Option A: [description]
  + Pro
  - Con

Option B: [description]  
  + Pro
  - Con

Which direction do you prefer?"
```

---

## Anti-Patterns to Avoid

### AI Anti-Patterns

| Anti-Pattern | Better Approach |
|--------------|-----------------|
| Huge changes without checkpoints | Incremental commits |
| Guessing requirements | Ask for clarification |
| Ignoring existing patterns | Study codebase first |
| Over-documenting trivial changes | Match importance to effort |
| Deleting without asking | Confirm before removing |

### Session Anti-Patterns

| Anti-Pattern | Better Approach |
|--------------|-----------------|
| Vague goals | Define "done" upfront |
| No verification | Test after changes |
| Context loss | Update docs continuously |
| Scope creep | Finish before expanding |

---

## Extending the Roadmap

### Adding New Items

New roadmap items should include:

```markdown
## [Feature Name]

**Goal:** One sentence description

**Why:** Why this matters for Flow

**Scope:**
- [ ] Specific deliverable 1
- [ ] Specific deliverable 2

**Dependencies:** What must exist first

**Not in scope:** Explicit exclusions
```

### Prioritization Criteria

| Factor | Weight |
|--------|--------|
| Unblocks other work | High |
| Fixes broken functionality | High |
| Improves user experience | Medium |
| Nice to have | Low |
| Speculative/experimental | Lowest |

---

## Roadmap Sync

Open items in `ROADMAP.md` mirror to GitHub issues (label `roadmap`) so the
tracker stays visible on GitHub. Two tools handle it:

- `flow tool roadmap_sync` creates a GitHub issue for every open item: the
  🔲 and `partial` statuses, unchecked `- [ ]` checkboxes, numbered
  🔲 items, and the curated known-gaps list. When an item is marked
  done in `ROADMAP.md`, it closes the issue and checks the
  `docs/project/issues-checklist.md` line. Rewording an item updates the
  existing issue instead of creating a duplicate. The logic is the Flow
  program in `scripts/tools/roadmap_sync`.
- `flow tool issues_sync` round-trips state between `docs/project/issues-checklist.md`
  and GitHub (closes issues checked locally, checks items closed on GitHub).

Run it after editing `ROADMAP.md`:

```bash
make sync-roadmap-dry   # preview only
make sync-roadmap       # apply
```

Each issue body carries a `ROADMAP-SYNC: <slug>` marker that keeps the binding
stable across title edits. `docs/project/issues-checklist.md` lines use the format
`- [ ] #NNN [roadmap:<slug>] <title> <url>`.

---

## The Meta-Goal

Flow is an experiment in **human-AI collaborative language design**.

The process is as important as the product. We're learning:
- How to express programming language intent to AI
- How to maintain coherent vision across sessions
- How to build complex systems incrementally
- How AI can amplify (not replace) human creativity

Every session should leave the codebase better AND teach us something about the collaboration itself.

---

## Quick Reference

```
Before starting:  What's the goal? What's "done"?
During work:      Todos, checkpoints, verify
Before stopping:  Commit, update docs, handoff notes
When stuck:       Explain, propose options, ask
When done:        Summarize, celebrate 🦔
```
