---
name: se-audit-accessibility
description: Audit an interface against WCAG 2.2 AA and fix what fails. Use before shipping a user-facing change, when a screen reader or keyboard problem is reported, or for a compliance check.
---

# Audit accessibility

Accessibility is a legal requirement in many places and a quality bar everywhere. Automated tools are a smoke test. Conformance needs a keyboard, a screen reader and a zoom level.

## Use when

- A user-facing change is about to ship and needs an audit.
- Someone reports that a screen reader cannot read a control, or that the keyboard gets stuck.
- An existing interface needs a compliance check.
- Triaging axe-core or pa11y findings.

## Do not use when

- Building the interface. `se-build-ui` owns construction, including the accessibility requirements. This skill audits what exists.

## Phase 1: Automated

Run the tools the project has, pinned and recorded. If the project has none, install nothing: run the manual phases and say which automated checks you could not run.

```
axe <url> --exit                 axe-core, critical and serious
npx pa11y <url>                  a second engine, different rules
lighthouse <url> --only-categories=accessibility
```

Record the tool version with the result. A tool that fails to produce a report is not a clean result: it is an unknown result, and it gets reported as one.

Group findings by severity:

| Severity | Meaning |
|---|---|
| Critical | Blocks a screen reader entirely: a button with no name, an informative image with no alternative |
| Serious | Hard or impossible to use: low contrast, a missing label |
| Moderate | Confusing or extra effort: a skipped heading level, redundant ARIA |
| Minor | Cosmetic or progressive: a missing `lang` on an inner element |

Verify each finding against the real element in the browser before treating it as real. Automated tools produce false positives, and a fix applied to a false positive can break something else.

## Phase 2: Keyboard

1. Tab through every interactive element. Can you always see where focus is?
2. Activate buttons and links with Enter and Space.
3. Close a dialog with Escape.
4. Move through a list or a menu with the arrow keys.
5. Confirm there is no keyboard trap, and that focus returns where it came from when a dialog closes.

## Phase 3: Screen reader

Name the browser and the assistive technology in the report. An untested screen reader path is recorded as untested, never as verified.

1. Navigate by heading. Is the structure logical?
2. Navigate by landmark. Are regions labelled?
3. Navigate by link. Do the link names make sense out of context?
4. Fill a form. Are labels announced? Are errors announced and associated with their field?
5. Trigger a dynamic update. Is the change announced?

## Phase 4: Visual

1. Contrast: 4.5:1 for body text, 3:1 for large text and for interface components. Check hover, disabled and placeholder states, which is where it usually fails.
2. Zoom to 200%. Nothing overlaps, nothing is lost.
3. Forced colors or high contrast mode.
4. Reduced motion: animations respect the setting.
5. Focus ring visible against every background it lands on.
6. Touch targets at least 24 by 24 CSS pixels, or spaced to satisfy the size-or-spacing exception. 44 by 44 is the enhanced target.

## Phase 5: Fix

In this order:

1. **Fix the root cause.** A `div` with a click handler becomes a `button`. A form control gets a `label`. An informative image gets `alt`, a decorative one gets `alt=""`.
2. **Use ARIA only as a bridge**, where native HTML cannot express the pattern, and follow the authoring practice for that pattern exactly. ARIA is not a foundation, and overuse makes things worse.
3. **Re-run the automated check and the manual step that found it.** A fix verified only by the tool that flagged it is half verified.

## Exit criteria

- The automated audit reports no critical or serious violation, with the tool names and versions recorded.
- Every interactive element is reachable and operable by keyboard, with visible focus.
- Focus order matches visual order.
- The screen reader checks are done and named by browser and assistive technology, or explicitly recorded as untested.
- Contrast passes at 4.5:1 for body text, 3:1 for large text and components.
- Every input has an associated label.
- Every image has correct alternative text.
- Dynamic changes are announced.
- The page works at 200% zoom with no loss.
- Touch targets meet the size-or-spacing requirement.
- `scripts/verify.sh` exits zero, and the accessibility command in `CONSTRAINTS.md` passes.

## Red flags

- Something that looks clickable but cannot be focused.
- Colour as the only signal of state.
- A focus outline removed with nothing in its place.
- An input with no label.
- Skipped heading levels, or headings used for size.
- A dialog that does not trap focus or restore it on close.
- A decorative image with a description, or an informative image with none.
- Autoplaying media with no control.
- Contrast failing on hover, disabled or placeholder states.
- A green automated score reported as conformance.

## Common rationalizations

| Rationalization | Reality |
|---|---|
| "We will fix accessibility later" | It compounds across components, and it is a legal exposure now. |
| "The tool caught everything" | Tools cannot press Tab or listen to a screen reader. |
| "Very few users need it" | It is a requirement, not a usage-share calculation, and it helps everyone in bad conditions. |
| "It is an internal tool" | The same rules apply, and disabled colleagues and contractors need it. |
| "ARIA everywhere" | ARIA is a bridge. Semantic HTML first. |
| "The design system handles it" | The primitives are accessible. Composing them is what decides the result. |
| "It passed axe" | A smoke test passed. Now use the keyboard and a screen reader. |
