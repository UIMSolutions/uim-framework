/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UIManufaktur) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UIManufaktur)
*****************************************************************************************************************/
module uim.service.events.dispatcher;

import uim.service.events.event : IEvent, Event;
import uim.foundation.oop.observer : Observer;
import std.exception : enforce;

/// Synchronous handlers. @safe delegates are accepted, but arbitrary observers
/// are not asserted @safe or thread-safe.
alias EventCallback = void delegate(IEvent event);

/// Opaque registration identity. It is scoped to the originating dispatcher
/// and channel instance; a default or stale token cannot remove another entry.
struct EventSubscription {
    private string name;
    private Observer!IEvent observer;
    private ulong token;
}

/// Framework adapter for named JSON events. Foundation Observer owns callback
/// ordering, snapshots, one-shot consumption and propagation stop. Higher
/// legacy priorities run first; equal priorities preserve registration order.
/// Routes by exact event name, captured at the start of publication.
/// Single-owner and synchronous; not a distributed broker or concurrent API.
final class DEventDispatcher {
    private Observer!IEvent[string] channels;

    private Observer!IEvent channel(string name) {
        auto present = name in channels;
        if (present !is null) return *present;
        auto created = new Observer!IEvent;
        channels[name] = created;
        return created;
    }

    private void prune(string name, Observer!IEvent observer) {
        if (observer.count != 0) return;
        auto present = name in channels;
        if (present !is null && *present is observer) channels.remove(name);
    }

    EventSubscription subscribe(string eventName, EventCallback callback, int priority = 0) {
        enforce(callback !is null, "Event callback required");
        auto observer = channel(eventName);
        // Widen before negation: int.min is representable as a long priority.
        return EventSubscription(eventName, observer,
            observer.subscribeWithPriority(callback, -(cast(long) priority)));
    }

    EventSubscription subscribeOnce(string eventName, EventCallback callback, int priority = 0) {
        enforce(callback !is null, "Event callback required");
        auto observer = channel(eventName);
        return EventSubscription(eventName, observer,
            observer.subscribeOnce(callback, -(cast(long) priority)));
    }

    /// Retain the legacy fluent registration API; use subscribe for cancellation.
    DEventDispatcher on(string eventName, EventCallback callback, int priority = 0) {
        subscribe(eventName, callback, priority);
        return this;
    }

    DEventDispatcher once(string eventName, EventCallback callback, int priority = 0) {
        subscribeOnce(eventName, callback, priority);
        return this;
    }

    bool unsubscribe(EventSubscription subscription) {
        auto present = subscription.name in channels;
        if (present is null || *present !is subscription.observer) return false;
        auto observer = *present;
        auto removed = observer.unsubscribe(subscription.token);
        prune(subscription.name, observer);
        return removed;
    }

    size_t listenerCount(string eventName) {
        auto present = eventName in channels;
        return present is null ? 0 : (*present).count;
    }

    bool hasListeners(string eventName) { return listenerCount(eventName) != 0; }

    /// Existing publication snapshots remain intact, even when a listener
    /// clears a channel and registers a new one with the same name.
    DEventDispatcher removeListeners(string eventName) {
        auto present = eventName in channels;
        if (present !is null) {
            (*present).clear();
            channels.remove(eventName);
        }
        return this;
    }

    void clearListeners() {
        foreach (observer; channels) observer.clear();
        channels = null;
    }

    /// Return the number of callbacks actually invoked. Callback failures
    /// propagate; one-shot registrations are consumed before invocation.
    size_t publish(IEvent event) {
        enforce(event !is null, "Event required");
        auto eventName = event.name();
        auto present = eventName in channels;
        if (present is null) return 0;
        auto observer = *present; // Never keep an AA entry pointer across callbacks.
        scope(exit) prune(eventName, observer);
        return observer.publishUntil(event, () => event.isPropagationStopped());
    }

    /// Legacy fluent result: return the original event, not a copy.
    IEvent dispatch(IEvent event) {
        publish(event);
        return event;
    }
}

auto EventDispatcher() { return new DEventDispatcher; }

unittest {
    auto bus = EventDispatcher();
    string order;
    auto first = bus.subscribe("ordered", (IEvent event) { order ~= "A"; }, int.max);
    bus.on("ordered", (IEvent event) { order ~= "B"; }, int.max)
       .on("ordered", (IEvent event) { order ~= "C"; }, int.min);
    bus.on("unrelated", (IEvent event) { assert(false); });
    auto event = Event("ordered");
    assert(bus.dispatch(event) is event);
    assert(order == "ABC");
    assert(bus.unsubscribe(first) && !bus.unsubscribe(first));
    assert(bus.listenerCount("ordered") == 2);
    assert(bus.publish(Event("missing")) == 0);
    auto other = EventDispatcher();
    other.on("ordered", (IEvent event) {});
    assert(!other.unsubscribe(first) && other.hasListeners("ordered"));
    assert(!bus.unsubscribe(EventSubscription.init));
}

unittest {
    auto bus = EventDispatcher();
    int[] received;
    bus.on("stopped", (IEvent event) {
        received ~= 1;
        if (received.length == 1) event.stopPropagation();
    }, 100);
    bus.once("stopped", (IEvent event) { received ~= 2; });
    assert(bus.publish(Event("stopped")) == 1 && bus.listenerCount("stopped") == 2);
    assert(bus.publish(Event("stopped")) == 2);
    assert(received == [1, 1, 2] && bus.listenerCount("stopped") == 1);
    auto alreadyStopped = Event("stopped");
    alreadyStopped.stopped(true);
    assert(bus.publish(alreadyStopped) == 0);
}

unittest {
    import std.exception : assertThrown;
    auto bus = EventDispatcher();
    int calls;
    bus.once("nested", (IEvent event) {
        ++calls;
        assert(bus.publish(Event("nested")) == 0);
    });
    assert(bus.publish(Event("nested")) == 1);
    assert(calls == 1 && !bus.hasListeners("nested"));
    bus.once("failed", (IEvent event) { throw new Exception("handler"); });
    assertThrown(bus.publish(Event("failed")));
    assert(bus.publish(Event("failed")) == 0);
    assertThrown(bus.publish(null));
    assertThrown(bus.subscribe("bad", null));
    assert(!bus.hasListeners("bad"));
}

unittest {
    auto bus = EventDispatcher();
    string order;
    auto old = bus.subscribe("scope", (IEvent event) {
        order ~= "A";
        bus.removeListeners("scope");
        bus.on("scope", (IEvent event) { order ~= "C"; });
    }, 10);
    bus.once("scope", (IEvent event) { order ~= "B"; });
    assert(bus.publish(Event("scope")) == 2);
    assert(order == "AB" && bus.listenerCount("scope") == 1);
    assert(!bus.unsubscribe(old));
    assert(bus.publish(Event("scope")) == 1 && order == "ABC");
    bus.clearListeners();
    assert(!bus.hasListeners("scope"));
}
