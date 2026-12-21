/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UIManufaktur) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UIManufaktur)
*****************************************************************************************************************/
module uim.service.events.attributes;

import uim.foundation.reflection.attributes : attributesOf, hasUDA;

/// Register a synchronous instance method for the given event name.
struct EventListener {
    string eventName;
    int priority;
    this(string name, int priority = 0) pure nothrow @safe {
        this.eventName = name;
        this.priority = priority;
    }
}

/// Register an instance method once. The dispatcher consumes its registration
/// before invoking it, including on reentrant calls or throwing handlers.
struct EventListenerOnce {
    string eventName;
    int priority;
    this(string name, int priority = 0) pure nothrow @safe {
        this.eventName = name;
        this.priority = priority;
    }
}

/// Class-level metadata only. Use EventName rather than Event so that the
/// factory Event("topic") remains unambiguous in the public package.
struct EventName {
    string name;
    this(string name) pure nothrow @safe { this.name = name; }
}

enum hasEventAttribute(T) = hasUDA!(T, EventName);
template getEventName(T) {
    alias names = attributesOf!(T, EventName);
    static assert(names.length <= 1, "An event type may declare only one EventName");
    static if (names.length == 1)
        enum string getEventName = names[0].name;
    else
        enum string getEventName = "";
}

enum hasListenerAttribute(alias member) = hasUDA!(member, EventListener);
enum hasListenerOnceAttribute(alias member) = hasUDA!(member, EventListenerOnce);

template getListenerAttribute(alias member) {
    alias attrs = attributesOf!(member, EventListener);
    static if (attrs.length != 0)
        enum getListenerAttribute = attrs[0];
}

template getListenerOnceAttribute(alias member) {
    alias attrs = attributesOf!(member, EventListenerOnce);
    static if (attrs.length != 0)
        enum getListenerOnceAttribute = attrs[0];
}

version(unittest) {
    @EventName("metadata.topic")
    private class NamedEventType {}
    private class NoEventName {}
    private class AttributeExample {
        @EventListener("regular", 5) void normal() {}
        @EventListenerOnce("once", -1) void one() {}
    }
}

unittest {
    static assert(hasEventAttribute!NamedEventType);
    static assert(getEventName!NamedEventType == "metadata.topic");
    static assert(!hasEventAttribute!NoEventName);
    static assert(getEventName!NoEventName == "");
    static assert(hasListenerAttribute!(AttributeExample.normal));
    static assert(!hasListenerOnceAttribute!(AttributeExample.normal));
    static assert(getListenerAttribute!(AttributeExample.normal).priority == 5);
    static assert(getListenerOnceAttribute!(AttributeExample.one).eventName == "once");
}
