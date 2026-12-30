# Project

Read by every workflow skill. Keep it short; facts only.

## Project configuration

```
test command:     <command that runs every test suite>
review.command:   <review command with {effort} and {target}>
review.bots:      <bot logins that review pull requests>
review.retrigger: <on-request | auto; on-request when missing>
size.s.max-files: <most code files a size S ticket touches; about 6 when missing>
size.escalators:  <project changes that make a ticket at least size M, or none>
worktree.root:    <folder for task worktrees, relative to the main checkout>
worker cleanup:   <what a worker removes when its task ends, or none>
stack pack:       <ios | name of a pack under .agents/packs | none>
skill map:        <path to the pack's skill-map.md, or the table below>
```

## Checks

List the commands to run before a change is called done.

## Skill map

| Technology | Skill |
| --- | --- |
| <technology> | <skill> |

## Tracker notes

Project-specific labels, statuses and conventions.
