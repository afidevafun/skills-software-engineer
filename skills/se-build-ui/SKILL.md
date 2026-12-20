---
name: se-build-ui
description: Build a screen or component that fits the design system and works for everyone. Use for any new interface, layout, component or theme, and for fixing a visual or interaction defect.
---

# Build UI

Interface work that looks like it came from a person who cares, and that works with a keyboard, a screen reader and a small screen. That is the bar. The default output of a model is not this bar: it is purple, rounded, and evenly padded, and it reads as generated.

## Use when

- Building a component, a screen or a layout.
- Changing an existing interface.
- Adding interactivity, state or transitions.
- Working with a design system, tokens or a theme.

## Do not use when

- The task is a data or logic change behind an existing interface. Use `se-test-first`.
- The task is auditing an existing interface for WCAG conformance. Use `se-audit-accessibility`.

## Step 1: Read the design system before writing a component

Find what the project already has: tokens, primitives, layout components, an icon set, a theme file. Use those. A new colour, a new spacing value or a new shadow is a decision, and it needs a reason stronger than convenience.

When the project has a design system with a command line tool, use the tool rather than reading package source: it knows the version, the components and the tokens this project installed. Start from one of its templates instead of an empty file, and keep the template's frame, spacing and padding while replacing the content. Read a component's props before using it.

Component and prop names differ between design systems, so never assume the names you know. Read them from the tool or the package.

`references/astryx.md` is a worked example for a project that uses Astryx, including its commands and its naming quirks. It applies only to projects that already depend on Astryx. A project on another design system, or on none, keeps what it has: this skill is about using the system well, not about adopting a particular one.

## Step 2: Reference before inventing

When the product needs a visual direction rather than the plain system default:

1. Study two or three relevant screens, from a trusted reference or from what the product team supplied.
2. Record the decisions: hierarchy, density, navigation, controls, states, responsive behaviour.
3. Write a short design contract: the screen's job, the primary action, the states it needs, the responsive rules, and the patterns you are rejecting.
4. Rebuild the structure in the product's own components, tokens and content.

References are evidence, not templates. Never copy another product's branding, text, imagery or exact layout. When no reference exists, write down the assumptions and check the result against the existing design system.

## Step 3: Structure the component

- Colocate what belongs together: component, styles, tests, stories.
- Prefer composition to configuration. A component with eleven boolean props is a layout, not a component.
- One job per component. Past about 200 lines, it is at least two components.
- Separate data fetching from presentation. The component that renders should not know where the data came from.

State, simplest first: local state for one component's UI, lifted state for siblings, context for a tree, a server cache for server data. Do not introduce a store before the third consumer exists. Prop drilling past three levels means the tree is wrong, not that you need context.

## Step 4: Avoid the generated look

These are the tells. None of them is banned outright; each needs a reason from the design system rather than from habit.

| Tell | Why it reads as generated | What to do instead |
|---|---|---|
| Purple or indigo by default | Every model reaches for the same safe palette | Use the project's palette |
| Gradients everywhere | Noise that fights the design system | Flat, or a gradient the system defines |
| `rounded-2xl` on everything | Ignores the system's radius hierarchy | The system's radius scale |
| A generic hero section | Template layout with no link to the content | Content first |
| Lorem ipsum | Hides the layout problems real text creates | Realistic content, real lengths |
| Generous padding on every element | Destroys hierarchy and wastes the screen | The spacing scale |
| A grid of stock cards | Ignores information priority | A layout that follows the job |
| Layered shadows | Competes with content and costs frames on weak devices | Subtle, or none |

Spacing, type and colour come from tokens. No arbitrary pixel values, no raw hex. One `h1` per page, no skipped heading levels, no heading style used for something that is not a heading.

Colour never carries meaning alone. Contrast at 4.5:1 for body text and 3:1 for large text.

## Step 5: Accessibility is part of the component

- Every interactive element is reachable and operable by keyboard, in a sensible order, with a visible focus ring.
- Interactive elements with no visible text have an accessible name.
- Focus moves when content changes, and returns when a dialog closes.
- Menus, dialogs, tabs, listboxes and comboboxes follow the WAI-ARIA authoring practice for that pattern exactly. Do not invent a keyboard model.
- Every state has a design: loading, empty, error, success, no permission.
- An empty state says what would be here and how to add it. An error state says what failed and what to do next.

`se-audit-accessibility` runs the conformance audit. This step makes the component pass it.

## Step 6: Responsive and motion

Mobile first, then expand. Test at 320, 768, 1024 and 1440 pixels wide. A layout that only works at one width is not finished.

Skeletons for content loading, not spinners. Transitions short enough to feel immediate, and none that block input. Respect the reduced motion setting.

## Exit criteria

- The component renders with no console errors.
- Tab reaches every interactive element in a sensible order, and focus is visible.
- The accessibility audit for the changed screens reports no critical or serious violation: `axe <url>`, or the project's own a11y command.
- Layout checked at 320, 768, 1024 and 1440.
- Loading, empty, error, success and no-permission states exist where they apply.
- Every spacing, colour and radius value comes from a token.
- The project's build passes, including the design system's own build step where it has one.
- The build is delivered, not a description of it.
- `scripts/verify.sh` exits zero.

## Red flags

- A component past 200 lines.
- Inline styles or arbitrary pixel values.
- A missing loading, empty or error state.
- Colour as the only signal of state.
- A focus ring removed because it looked untidy.
- A hand-rolled dialog, menu or combobox instead of the system pattern.
- One breakpoint tested.
- Screenshots taken, but the build never run.

## Common rationalizations

| Rationalization | Reality |
|---|---|
| "Accessibility is a nice to have" | It is a legal requirement in many places and a quality bar everywhere. |
| "We will make it responsive later" | Retrofitting costs three times more than building it. |
| "The design is not final, so styling can wait" | Use the system defaults. Unstyled work reads as broken. |
| "It is only a prototype" | Prototypes become the code. |
| "The generated look is fine for now" | It signals low quality to everyone who sees it. |
| "The focus ring is ugly" | A keyboard user without a focus ring is lost. Restyle it, do not remove it. |
