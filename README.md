# ghul-eval

Evaluates [ghūl](https://ghul.dev) source while a ghūl program runs. A
session compiles each piece of source it's given and runs it beside the
pieces before it, so a later piece can use what an earlier one defined.

A session runs `ghul repl --protocol` as a child process, so a program that
uses it needs `ghul` 12.2.0 or later on the PATH. It works in native (llvm)
and .NET programs on Linux. It doesn't work in WebAssembly, which can't start
a process that stays open.

## using it

`ghul-eval` is a source library: the `ghul` command fetches it and compiles it
into your program. Name it in your `ghul-project.json`:

```json
{
    "name": "calculator",
    "targets": ["llvm"],
    "sources": ["*.ghul"],
    "dependencies": {
        "ghul-runtime": { "version": ">=63.17.0" },
        "ghul-eval": {
            "git": "https://github.com/ghul-lang/ghul-eval",
            "version": ">=0.1.0"
        }
    }
}
```

```ghul
use default
use Eval

let session = use (await Session.start())!

write_line("{(await session.evaluate("6 * 7"))!}")       // int: 42

(await session.define("x", 3))!

let n = (await session.evaluate("2 ** x"))!.as_int()   // 8
```

- `Session.start()` starts a session that compiles for llvm, without a
  time limit. `Session.start(Options(target, ghul, timeout_milliseconds))` picks
  the target (`llvm`, or `dotnet` if `ghul` runs on .NET), the `ghul` to run,
  and a default time limit. Without a `ghul`, the session runs the one that
  `GHUL` in the environment names, or else `ghul` on the PATH.
- `evaluate(source)` and `evaluate(source, timeout_milliseconds)` return a
  `Value`: its `type` and `text` as the REPL shows them, what the source
  wrote to `output` and `error_output`, and `as_int()`, `as_long()`,
  `as_double()`, `as_bool()` and `as_string()`, each null unless the type
  matches. Source that ends on a definition or a statement doesn't have a
  value, and `has_value` is false.
- `define(name, value)` defines a local variable for later evaluations, from
  an int, long, double, bool, char or string.
- `interrupt()` stops the evaluation that is running, and `close()` ends the
  session. A session is disposable, so `use` closes it.

Evaluations run one at a time, in the order you ask for them. Each one returns
a `Result`. If it fails, the error is an `Eval.Error`:

| error | when |
|---|---|
| `NOT_INSTALLED(reason)` | `ghul` couldn't be found, is older than 12.2.0, or couldn't start a session |
| `COMPILE(diagnostics)` | the source didn't compile, so it didn't run or define anything |
| `THREW(exception, message)` | the source threw |
| `LOST(message, exit_status)` | the source crashed or called `exit`; the session goes back to an earlier state |
| `TIMED_OUT` | the time limit ran out and the evaluation was interrupted |
| `INTERRUPTED` | `interrupt()` stopped it |
| `CLOSED` | the session has ended |
| `IO_FAILED(error)` | reading from or writing to `ghul` failed |

If an evaluation that ran out of time doesn't stop within five seconds of
being interrupted, the session stops `ghul`, and later evaluations return
`CLOSED`.

[examples/evaluate](examples/evaluate) is a longer program. To run it, run
`ghul run` in its directory.

## security

`evaluate` compiles and runs whatever source you give it, with the rights of
the user running your program: the source can read and write their files,
start programs and use the network. Don't pass it text from anyone you
wouldn't let run programs on that machine.

## testing it

```sh
cd tests && ghul test --target llvm
examples/evaluate/check.sh llvm
examples/evaluate/check.sh dotnet
```

The tests start sessions, so they need `ghul` 12.2.0 or later. `EVAL_TARGET`
picks what those sessions compile for: `llvm`, or `dotnet`.
