/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UIManufaktur) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UIManufaktur)
*****************************************************************************************************************/
module uim.service.events.annotated;

import uim.service.events.event : IEvent, Event, DEvent;
import uim.service.events.dispatcher : DEventDispatcher, EventCallback, EventSubscription, EventDispatcher;
import uim.service.events.attributes : EventListener, EventListenerOnce;
import uim.foundation.reflection.attributes : attributesOf;
import uim.oop.datatypes.objects.classes.obj : UIMObject;
import std.exception : enforce;

/// Bind annotated concrete instance methods to their actual object. This is
/// opt-in and accepts class instances only (a copied struct would have a
/// different lifetime/state). No hidden reflection registry or @trusted cast.
/// Every supported attribute is registered through the existing dispatcher.
/// Only exact void delegate(IEvent) compatible methods are accepted.
EventSubscription[] registerAnnotatedListeners(T)(T handler, DEventDispatcher dispatcher)
    if (is(T == class)) {
    enforce(handler !is null, "Annotated handler required");
    enforce(dispatcher !is null, "Event dispatcher required");

    EventSubscription[] subscriptions;
    scope(failure) {
        foreach (token; subscriptions) dispatcher.unsubscribe(token);
    }

    static foreach (memberName; __traits(allMembers, T)) {
        static if (__traits(compiles, { alias methods = __traits(getOverloads, T, memberName, true); })) {{
            alias methods = __traits(getOverloads, T, memberName, true);
            static foreach (index, method; methods) {{
                alias regular = attributesOf!(method, EventListener);
                alias once = attributesOf!(method, EventListenerOnce);
                static if (regular.length != 0 || once.length != 0) {
                    // Inspect the exact overload; require a bound instance
                    // delegate with the dispatcher's signature. Templates,
                    // static methods and incompatible signatures fail here.
                    static assert(__traits(compiles, {
                        EventCallback callback = &__traits(getOverloads, handler, memberName, true)[index];
                    }), "Annotated event method must be a void instance method taking IEvent: " ~ memberName);
                    EventCallback callback = &__traits(getOverloads, handler, memberName, true)[index];
                    static foreach (attribute; regular)
                        subscriptions ~= dispatcher.subscribe(attribute.eventName, callback, attribute.priority);
                    static foreach (attribute; once)
                        subscriptions ~= dispatcher.subscribeOnce(attribute.eventName, callback, attribute.priority);
                }
            }}
        }}
    }
    return subscriptions;
}

/// Cancel the registrations owned by a caller; consumed one-shot or stale
/// tokens simply contribute zero. Existing delivery snapshots stay intact.
size_t unregisterAnnotatedListeners(DEventDispatcher dispatcher, EventSubscription[] subscriptions) {
    enforce(dispatcher !is null, "Event dispatcher required");
    size_t removed;
    foreach (token; subscriptions) {
        if (dispatcher.unsubscribe(token)) ++removed;
    }
    return removed;
}

/// Compatibility base for explicit registration. A derived class must mix in
/// RegisterAnnotated so that the scan uses its concrete (static) class type.
abstract class DAnnotatedEventHandler : UIMObject {
    private DEventDispatcher registeredDispatcher;
    private EventSubscription[] registeredSubscriptions;

    abstract void registerWith(DEventDispatcher dispatcher);

    /// Explicit owner-controlled lifetime; never globally clear a dispatcher.
    size_t unregister() {
        if (registeredDispatcher is null) return 0;
        auto removed = unregisterAnnotatedListeners(registeredDispatcher, registeredSubscriptions);
        registeredDispatcher = null;
        registeredSubscriptions = null;
        return removed;
    }

    protected void replaceAnnotatedRegistration(T)(T handler, DEventDispatcher dispatcher) {
        // Register before retiring the previous tokens: failed validation keeps
        // the old registration. Registration itself never invokes callbacks.
        auto next = registerAnnotatedListeners(handler, dispatcher);
        unregister();
        registeredDispatcher = dispatcher;
        registeredSubscriptions = next;
    }
}

mixin template RegisterAnnotated() {
    override void registerWith(DEventDispatcher dispatcher) {
        this.replaceAnnotatedRegistration(this, dispatcher);
    }
}

version(unittest) {
    private class AnnotatedHandler : DAnnotatedEventHandler {
        mixin RegisterAnnotated;
        string order;
        int onceCalls;
        int multipleCalls;

        @EventListener("priority", 10)
        void high(IEvent event) { order ~= "A"; }

        @EventListener("priority", 0)
        void low(IEvent event) { order ~= "B"; }

        @EventListenerOnce("once")
        void one(IEvent event) { ++onceCalls; }

        @EventListener("multiple.first")
        @EventListener("multiple.second")
        void multiple(IEvent event) { ++multipleCalls; }

        @EventListener("overload")
        void overloaded(IEvent event) { order ~= "O"; }

        void overloaded(int unused) { assert(false); }
    }

    private class DirectHandler {
        int calls;
        @EventListener("direct")
        void onDirect(IEvent event) { ++calls; }
    }

    private class InvalidHandler {
        @EventListener("unsupported")
        int bad(IEvent event) { return 1; }
    }
}

unittest {
    import std.exception : assertThrown;
    auto first = EventDispatcher();
    auto second = EventDispatcher();
    auto handler = new AnnotatedHandler;
    handler.registerWith(first);
    handler.registerWith(first); // Replace; do not duplicate.
    assert(first.listenerCount("priority") == 2);
    assert(first.publish(Event("priority")) == 2 && handler.order == "AB");
    assert(first.publish(Event("once")) == 1);
    assert(first.publish(Event("once")) == 0 && handler.onceCalls == 1);
    assert(first.publish(Event("multiple.first")) == 1);
    assert(first.publish(Event("multiple.second")) == 1);
    assert(handler.multipleCalls == 2);
    assert(first.publish(Event("overload")) == 1 && handler.order == "ABO");

    handler.registerWith(second);
    assert(!first.hasListeners("priority") && second.listenerCount("priority") == 2);
    assert(second.publish(Event("once")) == 1 && handler.onceCalls == 2);
    assert(handler.unregister() == 5 && handler.unregister() == 0);
    assert(!second.hasListeners("priority") && !second.hasListeners("overload"));
    assertThrown(handler.registerWith(null));
}

unittest {
    import std.exception : assertThrown;
    auto dispatcher = EventDispatcher();
    auto handler = new DirectHandler;
    auto registrations = registerAnnotatedListeners(handler, dispatcher);
    assert(registrations.length == 1);
    assert(dispatcher.publish(Event("direct")) == 1 && handler.calls == 1);
    assert(unregisterAnnotatedListeners(dispatcher, registrations) == 1);
    assert(unregisterAnnotatedListeners(dispatcher, registrations) == 0);
    assert(dispatcher.publish(Event("direct")) == 0);
    assertThrown(registerAnnotatedListeners(cast(DirectHandler) null, dispatcher));
    static assert(!__traits(compiles, registerAnnotatedListeners(new InvalidHandler, dispatcher)));
}
