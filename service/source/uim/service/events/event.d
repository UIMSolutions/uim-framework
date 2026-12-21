/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UIManufaktur) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UIManufaktur)
*****************************************************************************************************************/
module uim.service.events.event;

import vibe.data.json : Json;
import std.datetime : SysTime, Clock;
import uim.oop.datatypes.objects.classes.obj : UIMObject;

@safe:

/// Event contract migrated from uim-base (named, local service events).
/// JSON is kept at the Framework boundary; the Foundation observer is generic.
interface IEvent {
    string name();
    IEvent name(string value);
    SysTime timestamp();
    IEvent timestamp(SysTime value);
    bool stopped();
    IEvent stopped(bool value);
    Json[string] data();
    IEvent data(Json[string] value);
    void stopPropagation();
    bool isPropagationStopped();
    IEvent setData(string key, Json value);
    Json getData(string key, Json defaultValue = Json(null));
    bool hasKey(string key);
}

/// Named event with mutable metadata, retaining the legacy fluent interface.
/// `stopped` and `isPropagationStopped` share one flag.
class DEvent : UIMObject, IEvent {
    private string _name;
    private SysTime _timestamp;
    private bool _stopped;
    private Json[string] _data;

    this() { this(""); }
    this(string eventName) {
        super();
        _name = eventName;
        _timestamp = Clock.currTime();
    }
    string name() { return _name; }
    IEvent name(string value) { _name = value; return this; }
    SysTime timestamp() { return _timestamp; }
    IEvent timestamp(SysTime value) { _timestamp = value; return this; }
    bool stopped() { return _stopped; }
    IEvent stopped(bool value) { _stopped = value; return this; }
    Json[string] data() { return _data; }
    IEvent data(Json[string] value) { _data = value; return this; }
    void stopPropagation() { _stopped = true; }
    bool isPropagationStopped() { return _stopped; }
    IEvent setData(string key, Json value) { _data[key] = value; return this; }
    Json getData(string key, Json defaultValue = Json(null)) {
        auto found = key in _data;
        return found is null ? defaultValue : *found;
    }
    bool hasKey(string key) { return (key in _data) !is null; }
}

auto Event(string name = "") { return new DEvent(name); }

unittest {
    auto event = Event("entity.changed");
    assert(event.name() == "entity.changed");
    assert(event.name("entity.saved") is event);
    auto now = Clock.currTime();
    assert(event.timestamp(now) is event && event.timestamp() == now);
    assert(event.setData("number", Json(0)) is event);
    event.setData("text", Json("001"));
    event.setData("uuid", Json("550e8400-e29b-41d4-a716-446655440000"));
    event.setData("null", Json(null));
    assert(event.getData("number") == Json(0));
    assert(event.getData("text") == Json("001"));
    assert(event.getData("uuid") == Json("550e8400-e29b-41d4-a716-446655440000"));
    assert(event.hasKey("null") && event.getData("null", Json("fallback")) == Json(null));
    assert(!event.hasKey("absent") && event.getData("absent", Json("fallback")) == Json("fallback"));
    event.stopped(true);
    assert(event.isPropagationStopped());
    event.stopped(false);
    assert(!event.isPropagationStopped());
    event.stopPropagation();
    assert(event.stopped());
}
