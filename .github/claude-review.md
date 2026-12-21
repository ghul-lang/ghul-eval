# Cloud code review brief

What this repository is, and what to watch for in it. Everything else - what PR
context is available, how to post a review, what makes a finding worth raising,
comment hygiene, PR-description shape, the versioning mechanism - comes from the
review workflow's runtime notes. Don't restate it here: this file is read first,
so a stale copy would silently override the current text.

## What this repo is

`ghul-eval` is a ghūl source library: it evaluates ghūl source while a ghūl
program runs. A project names this repository in its `ghul-project.json`, and
`ghul` compiles the library's sources into the program. There is no package. A
release is a git tag.

A `Session` (`src/session.ghul`) starts `ghul repl --protocol` as a child
process and talks to it one JSON line at a time: an `evaluate` request per
evaluation, with an `interrupt` sent when its time limit runs out.
`src/reply.ghul` reads each reply into a `Value` or an `Eval.Error`, and
`src/literal.ghul` writes the values `define` takes as ghūl source. The same
sources build for llvm and .NET.

## What to watch for here

- **Evaluated source runs with the program's rights.** The README says so, and
  nothing in the library suggests otherwise.
- **Every request gets an id, and a reply is matched to its request by it.**
  A reply to another request (an `interrupt`) is skipped, never taken for an
  evaluation's.
- **A session never hangs on a stopped `ghul`.** End of input from the child
  ends the session (`CLOSED`, or `NOT_INSTALLED` with what `ghul` wrote if it
  never replied), and an evaluation that doesn't stop after its interrupt ends
  the child.
- **`define` writes only valid literals.** Strings and chars escape quotes,
  backslashes, braces and control characters, and a double keeps every digit.
- **No target's own library.** No `System.*`, and nothing only one target has.
- **`examples/evaluate/run.expected`** is the same for llvm and .NET sessions.
- **The README stays true.**

## Versioning

Major means a consumer's existing program stops compiling. Minor means
additions. Patch is a fix that a correct program can't tell apart.
