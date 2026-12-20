# Astryx, as a worked example

This file applies only to a project that already depends on Astryx (`@astryxdesign/core`). It is an example of how to use a design system that ships a command line tool, not a requirement. A project on another design system, or on none, ignores this file.

## Commands

```
astryx build "<what the page is for>"     names the template to scaffold from and the parts it lacks
astryx template <name> <path>             scaffolds it, keeping its frame, gaps and padding
astryx component <Name>                   reads a component's props before you use it
astryx template <Block>                   prints a block example to read for a part the template lacks
astryx docs <topic>                       reads a topic instead of the package source
astryx search '<what you need>'           finds a component, a doc, or a theme
astryx init                               writes the project's own agent docs; follow them
```

Start every page from a template. Replace the content and keep the frame. If `astryx` is not found, install the CLI first (`npm i -g @astryxdesign/cli`).

## Naming quirks

- Buttons, badges, tokens and tabs take their text in `label`. Text, Heading and Link take children.
- Booleans start with `is` or `has`: `isOpen`, `isDisabled`.
- Every input takes `value` and `onChange`.

## Before delivering

Re-read every file you touched and replace:

- a raw `<div>` or `<span>` standing in for a component,
- an imported CSS file or `@apply`,
- a hardcoded hex colour or pixel value,

with the component or the token that should have been used. Then build the project and deliver the build, not a description of it.
