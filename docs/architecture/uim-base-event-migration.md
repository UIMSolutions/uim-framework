# UIM Base synchronous event migration

Source: [uim-base 8ac97beb1ffd88886f2afb9b337d7cfd2685ac96](https://github.com/UIMSolutions/uim-base/tree/8ac97beb1ffd88886f2afb9b337d7cfd2685ac96/events).
Foundation owner: `uim.foundation.oop.observer.Observer`, pinned at `8c6a066d54b3692eefd0a5ca736918b5186ae249`
(Foundation PR #84 merge, validated Main CI; includes #82).
Framework owner: `uim.service.events` (DUB `uim-framework:service`).
The JSON event envelope and named topic routing belong here, not in Foundation.

## Integration candidate

Base Framework main `bf08cd07ff91843d77ff3b713b49e93c6ed4215a`; exact independently green draft heads:
- #33 `d85b3b302a41463820bac84338a238df15820b14` (timestamp, repository cache, typed ID adapters)
- #36 `3b72e28d6af6ca25ff66e88a4ebc00b9f5f0c80f` (map/array adapters)

The changed path sets of those heads and current main are disjoint. The
integration merge tree preserves all 21 changed draft blobs plus current main,
then this batch updates the single Core Foundation pin, architecture script,
and ecosystem baseline together. No independent new pin or duplicate
algorithm. Both originals remain draft until this exact integration candidate
is validated. Require full public CI, exact private ERP candidate validation,
and post-merge Main CI before superseding their branches.

## Migration mapping

| uim-base | Framework / Foundation replacement |
|---|---|
| IEvent, DEvent, Event | uim.service.events.event; retains name/timestamp/data/fluent methods and UIMObject inheritance |
| DEventDispatcher, EventDispatcher, on, once, dispatch | uim.service.events.dispatcher; routes per topic through Foundation Observer |
| listener priority (higher first) | Foundation low-first with safe negation after widening to long; equal priorities FIFO |
| stopPropagation | one shared flag, honored by publishUntil before each callback |
| addListener/removeListener | subscribe/subscribeOnce + opaque EventSubscription, unsubscribe; no mutable duplicate listener registry |
| getListeners | listenerCount/hasListeners, no exposure of mutable internal registry |
| removeListeners/clearListeners | explicit channel/global clear; current snapshot remains intact |
| dispatchAsync | not migrated; define separate runtime execution and error policy before adding |
| EventListener/EventListenerOnce UDA, annotated handler, subscriber | uim.service.events.attributes/annotated/subscriber; Foundation reflection attributesOf, bound delegates and dispatcher-owned tokens |
| Entity lifecycle hooks (Base entities/events.d, manager.d) | opt-in EntityLifecyclePublisher; canonical typed ID codec; before/validated/stateChanged and explicit afterCommitted. No automatic success from void repository methods. |

Legacy opt-in import paths `uim.events`, `uim.events.event`,
`uim.events.dispatcher`, `uim.events.interfaces.event` and
`uim.events.interfaces` forward the supported synchronous names. The attribute,
annotated and subscriber submodules also have opt-in compatibility facades.
Replace the Base dependency with Framework service rather than use both
packages. The facade does not re-export unrelated Core/OOP symbols.
New code should import `uim.service.events` explicitly. This is not a
claim of full Base API compatibility.

## Behavioral decisions

- Retain event name, explicitly supplied timestamp and JSON payload without
  coercing number, text or UUID IDs. A JSON null differs from absent data.
- `stopped(bool)` and `isPropagationStopped` agree; previously they could
  disagree. Stop prevents unreached callbacks; previously consumed one-shot
  registrations are not retried even when a handler throws.
- Exceptions propagate. Reentrant synchronous delivery is supported with
  snapshot semantics; a stale token cannot cancel a different dispatcher or
  recreated channel. No thread safety, distributed messaging or durability
  is promised. The callback type accepts safe delegates but is not itself
  declared @safe, since Foundation Observer has no such guarantee.
- The previous direct listener object API and async paths remain pending;
  no @trusted wrapper or swallowed exception is introduced.

Tests cover exact topic, extreme and equal priorities, stop/reset, JSON ID
types, missing and explicit null payload, one-shot, reentrant and failed
delivery, stale/cross-dispatcher cancellation, snapshot changes, and legacy
facade calls. Run service/root DUB and all public/prerequisite CI on the exact
candidate before merging. See [retirement tracker](https://github.com/UIMSolutions/uim-foundation/issues/83).

## Declarative registration

Use `@EventListener("topic", priority)` or `@EventListenerOnce("topic")`
on concrete class instance methods accepting `IEvent` and returning void.
Registration reuses Foundation reflection `attributesOf` and the existing
dispatcher. It binds the actual method overload to the given object, not a
string lookup at publication time. Each matching UDA registers once, including
multiple event attributes on the same method. Equivalent equal-priority
registrations use the order provided by compiler reflection; do not rely on
source declaration ordering across different reflected methods.

```d
import uim.service.events;

class Handler : DAnnotatedEventHandler {
    mixin RegisterAnnotated;
    @EventListener("entity.saved", 10)
    void onSaved(IEvent event) { /* handle */ }
}

auto bus = EventDispatcher();
auto handler = new Handler;
handler.registerWith(bus);
bus.dispatch(Event("entity.saved"));
handler.unregister();
```

The mixin explicitly scans the concrete class. Direct class-based registration
returns opaque tokens, cancel with `unregisterAnnotatedListeners`. A handler's
repeated registration replaces its own old registrations and moving between
dispatchers cancels the previous tokens. A consumed once-token cannot cancel
another subscription. Exceptions and stop propagation still follow Foundation
Observer. Struct handlers are not copied into an escaping delegate; use a
class or manually register a delegate. Function signatures that cannot bind
to EventCallback are compile-time errors. Unsupported async and standalone
Priority markers are deliberately not included in this migration; no inert
attributes or @trusted callbacks are claimed.

The class metadata marker is `@EventName("topic")`, not `@Event`, to avoid
colliding with the Event factory. The explicit legacy
`uim.events.attributes` module exposes an Event alias; when used with
`uim.events`, qualify it or import it under a distinct name. Metadata alone
does not route or construct an event. The manual IEventSubscriber /
DEventSubscriber API is preserved, but its implementation still owns direct
subscriptions. Async fan-out and mutable DEventListener execution state are
not ported; use dispatcher tokens and define a separate asynchronous execution
contract before adding any async adapter.

## Entity lifecycle migration

Source: [Base entities/events.d and manager.d](https://github.com/UIMSolutions/uim-base/tree/8ac97beb1ffd88886f2afb9b337d7cfd2685ac96/entities/source/uim/entities).
The Base manager always emitted after-events following void repository calls and
did not honor stopped before-events. The Framework's `IBaseRepository` also
returns void for save/update/remove, and its in-memory implementation can
upsert on save or silently do nothing on update/remove of an absent entity.
No generic commit-aware repository contract is available at this boundary.

The eight legacy topic names are retained in `uim.service.events.entity`
without copying the UUID-only Base IEntity, per-topic subclasses, validator,
repository or manager. Each envelope contains a domain-supplied entityType;
an assigned ID uses the same service typed-ID JSON codec as existing entity
mixins. A creation with generated ID can omit the id key in beforeCreate and
validated. Raw numeric zero, typed zero, leading-zero text, UUID and unsigned
64-bit numbers remain distinct. Unassigned IDs are rejected where an ID is
required; no synthetic UUID. Composite IDs require an explicit wire schema.
No full mutable domain entity or tenant data is implicitly attached.

```d
import uim.service.events;
auto bus = EventDispatcher();
auto hooks = new EntityLifecyclePublisher(bus);
bus.on("entity.afterCreate", (IEvent event) { /* handle confirmed change */ });

// Application boundary: use an explicit validation and commit outcome.
// If a before listener stops propagation, abort before writing.
if (hooks.beforeCreate("Material")) {
    // validate and report the actual result; abort on failure.
    // perform write and confirm commit (including generated ID).
    // only after confirmed commit: hooks.afterCommitted(
    //     EntityWriteOperation.create, "Material", persistedId);
}
```

- Before hooks return false on stopped propagation and propagate errors.
  Callers must honor this result. Validation publication reports a result;
  it does not validate or authorize the write. State changes use explicit
  domain state names and are not a claim of durable persistence.
- Only a successful transaction owner may call afterCommitted; no publication
  is automatically attached to save/update/remove. Notification errors
  propagate after commit and must not trigger a retry of the original write.
- No outbox, broker, delivery guarantee or thread safety is introduced.
  Use an appropriate tenant/application-scoped dispatcher. The named JSON
  envelope is mutable as for other DEvent events, not an authorization source.
- Foundation validation, EMF validation and lifecycle remain separate;
  application-specific state, repository and validation rules remain in
  the domain. Do not port the UUID-only Base entity class as shared base.
- This is a semantic migration of topics and the integration contract, not
  source compatibility with EntityBeforeCreateEvent etc.; consumers must
  adopt the new publisher and event metadata explicitly.

Unit tests exercise generated IDs, validation rejection, explicit success,
veto, pre/post callback failure, assigned typed and raw IDs, maximum unsigned
value, unassigned rejection and domain state changes. No commit semantics
are inferred merely from a repository method returning.
