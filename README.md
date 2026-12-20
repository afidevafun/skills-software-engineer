# skills-software-engineer

35 agent skills for the Software Engineer role: one workflow that takes a request from intent to a shipped change, with a check behind every step. Each skill is a directory under `skills/` holding a `SKILL.md`. Every skill is callable as a slash command, and every workflow ends at one command, `scripts/verify.sh`, which the repository itself creates for the project it runs in.

## Skills

**Route**

- `se-route-work`: match a request to its workflow, its finish line and its proof, then write the steps down.

**Frame**

- `se-refine-idea`: sharpen a vague idea into one direction with its trade-offs written down.
- `se-interview-intent`: ask one question at a time until the real goal is confirmed.
- `se-write-spec`: write requirements and success criteria before any code exists.
- `se-plan-verifiable-units`: split work into ordered units that each end in a check you can run.
- `se-set-quality-bar`: write the project's quality floor as numbers a check can enforce.

**Ground**

- `se-manage-context`: feed the work the right files and rules, and cut the rest.
- `se-ground-in-sources`: check the official docs for the installed version before writing framework code.
- `se-stress-test-decisions`: put a hard decision in front of a reviewer that tries to break it.

**Build**

- `se-test-first`: write the failing check first, then the code that passes it.
- `se-implement-in-slices`: build in thin slices, each verified before the next.
- `se-design-interfaces`: design an API or module boundary that is hard to misuse.
- `se-apply-typescript-discipline`: make wrong states impossible to write in TypeScript.
- `se-apply-python-discipline`: make wrong states unrepresentable in Python, with a strict type check.
- `se-apply-go-discipline`: handle every error, wrap it with context, and leak no goroutine.
- `se-apply-rust-discipline`: encode invariants in types, return Result, avoid panic.
- `se-build-ui`: build a screen or component that fits the design system and works for everyone.
- `se-simplify-code`: remove complexity from working code without changing what it does.

**Prove**

- `se-build-verify-harness`: give the project one scripted way to prove the app works, then keep it honest.
- `se-prove-with-evidence`: prove a claim with the real artifact, and keep a trail a reviewer can follow.
- `se-test-in-browser`: check what the page actually does, not what the code suggests it does.
- `se-debug-to-root-cause`: find why something broke before changing anything.

**Review**

- `se-review-change`: judge a change before it merges, with findings proven by a run.
- `se-assess-blast-radius`: find what a change could break somewhere else, before it ships.
- `se-remove-slop`: cut generated tells from comments, docs and change descriptions.
- `se-encode-corrections`: turn a repeated correction into something the repository enforces.
- `se-audit-accessibility`: audit an interface against WCAG 2.2 AA and fix what fails.

**Ship**

- `se-harden-security`: treat every external input as hostile and every authorization check as mandatory.
- `se-optimize-performance`: measure before changing speed, and keep only what beats the noise.
- `se-instrument-service`: emit the telemetry that makes production behavior answerable.
- `se-automate-gates`: put the quality gates in CI so no change skips them.
- `se-commit-and-branch`: turn work into a history someone can read, review and revert.
- `se-ship-release`: take a change to production with a rollback and a way to see it worked.
- `se-deprecate-and-migrate`: remove an old system without breaking its users, and change a live schema without downtime.
- `se-document-decisions`: record why a decision was made, and notice when a doc has drifted from the code.

## Install

```
npx skills add afidevafun/skills-software-engineer --skill '*' -g -a claude-code -a pi -a hermes-agent -y
```

Drop `-g` to install into the current project instead of the user's home. Add `--list` to see the contents without installing anything.

Every skill registers as a command named after its directory: `/se-test-first` in Claude Code and Hermes, `/skill:se-test-first` in pi.

## Sources

Adapted from:

- [addyosmani/agent-skills](https://github.com/addyosmani/agent-skills) by Addy Osmani, MIT.
- [cursor/plugins](https://github.com/cursor/plugins), `harness/pstack` by Lauren Tan, MIT.
- [meta/astryx](https://github.com/meta/astryx) by Meta Platforms, MIT.

## License

MIT for this repository. See `LICENSE`.

### addyosmani/agent-skills

MIT License

Copyright (c) 2025 Addy Osmani

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.

### cursor/plugins (pstack)

MIT License

Copyright (c) 2026 Lauren Tan

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.

### meta/astryx

MIT License

Copyright (c) 2026 Meta Platforms, Inc.

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
