# UIM Base command consolidation

Source: UIM Base main `8ac97beb1ffd88886f2afb9b337d7cfd2685ac96`.
Foundation: `8c6a066d54b3692eefd0a5ca736918b5186ae249`.
The Framework integration candidate is PR #37. This is a staged migration, not
a claim of source compatibility with every Base class.

## Responsibility

| Base area | Destination / disposition |
| --- | --- |
| `commands/command.d` and `interfaces.d` | Foundation typed `Command!(Input,Output)`; Framework `JsonCommand`, explicit `CommandGuard`, canonical `Result!Json`. No implicit no-op success. |
| `commands/helpers/manager.d`, `factory.d`, `registry.d`, `directory.d` | Framework `CommandManager` with an instance-owned Foundation `Registry!(string,CommandFactory)`. Directory is `registeredNames`; exact lookup, duplicate rejection; no global singleton or cached command instances. |
| `commands/helpers/list.d`, `set.d`, `functions.d`, `mixins.d`, `package.d` | Existing D arrays/registry or manager API. No wrappers that add no behavior. |
| `commands/exceptions/**` | Foundation `ErrorInfo`, `Result` and `FoundationException`; no duplicate exception hierarchy. Unknown names are explicit not-found failures. Technical exceptions propagate. |
| `commands/package.d`, `tests/**` | Opt-in `uim.commands` import and active unit tests in the service subpackage. Legacy class methods are not emulated. |
| `oop/patterns/commands/command.d`, `interfaces.d`, `helpers/package.d`, `package.d` | Foundation typed command and existing `CommandQueue`. Invoker/macro/composite orchestration belongs in explicit application use cases or the queue, not a second executor. |
| `oop/patterns/commands/undoable.d` and command history/reversal | Pending independent compensation contract and consumer audit. Do not equate undo of domain operations with an ACID rollback or copy the legacy history logic. |

## API

```d
import uim.service.commands;
import uim.foundation.errors.result : UnitResult;
import vibe.data.json : Json;

auto commands = new CommandManager;
commands.register("find-product", (Json input) {
    // Replace with an actual use case. JSON values remain typed.
    return CommandResult.success(input);
});
auto result = commands.executeWithResult("find-product", Json("001"));
assert(result.isSuccess);
assert(result.value.get!string == "001");
```

- A command factory is called on every invocation; direct registration shares
  the supplied closure intentionally. Names are case-sensitive and duplicate
  registration returns false. Register nonempty names explicitly.
- Use `guardedCommand` with `CommandGuard[]` for preconditions. Success must
  be explicit. A rejected or uninitialized guard prevents invocation; an
  uninitialized command result is an internal error. Guards are not a complete
  authorization scheme. Use cases still own permission/transaction boundaries.
- The previous JSON result mixed a boolean, message and data; the canonical
  result has either a success payload or a structured error. This deliberately
  changes the old API. `UsecaseResult` remains the separate application DTO.
- `enqueue(queue,name,input)` uses Foundation's existing queue. It captures
  the registered factory at enqueue time; unregistering a name does not cancel
  already queued commands. Input is captured by value, not deep-copied; callers
  must treat shared JSON containers and closures appropriately. Guards in the
  produced command evaluate at execution time. Success payloads are discarded;
  structured failure throws a Foundation exception. Previously completed
  actions are removed; the failing action and following actions remain queued.
  Do not blindly retry after ambiguous side effects. Clear/reconcile explicitly.
- Local synchronous adapter only; no implied concurrency, persistence, async
  delivery, authorization, replay protection, transaction or compensating undo.
- Test coverage includes typed JSON IDs (numeric zero, leading-zero text and
  UUID), instance isolation, exact names, factory lifetime, duplicate rejection,
  guard ordering, bad results, exceptions, and queue failure/retention.
- Legacy Framework OOP command examples/tests still require an explicit
  audit/migration; they are not a supported compatibility API.

## Retirement gate

The Base command functionality above is mapped to the targets; legacy undo,
history, examples and downstream compatibility must still be reviewed. Require
Foundation/Framework build and test success and exact private ERP candidate
validation before merging or archiving Base. No Base files are deleted here.
