# UIM Base synchronous event migration

Source: [uim-base 8ac97beb1ffd88886f2afb9b337d7cfd2685ac96](https://github.com/UIMSolutions/uim-base/tree/8ac97beb1ffd88886f2afb9b337d7cfd2685ac96/events).
Foundation owner: `uim.foundation.oop.observer.Observer`, pinned at `dc8dfd2b4bbe32bdb3b1c270961e5c6d8bfd329a`
(Foundation PR #82, validated Main CI).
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
| EventListener/EventListenerOnce UDA, annotated handler, subscriber | pending semantic audit; no ambiguous names or silently inert attributes |
| entity lifecycle hooks | pending service/persistence boundary review; never emit success before committed write |

Legacy opt-in import paths `uim.events`, `uim.events.event`,
`uim.events.dispatcher`, `uim.events.interfaces.event` and
`uim.events.interfaces` forward the supported synchronous names only.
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
- The previous direct listener object API and UDA/async paths remain pending;
  no @trusted wrapper or swallowed exception is introduced.

Tests cover exact topic, extreme and equal priorities, stop/reset, JSON ID
types, missing and explicit null payload, one-shot, reentrant and failed
delivery, stale/cross-dispatcher cancellation, snapshot changes, and legacy
facade calls. Run service/root DUB and all public/prerequisite CI on the exact
candidate before merging. See [retirement tracker](https://github.com/UIMSolutions/uim-foundation/issues/83).
