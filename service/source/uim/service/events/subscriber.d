/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UIManufaktur) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UIManufaktur)
*****************************************************************************************************************/
module uim.service.events.subscriber;

import uim.service.events.event : IEvent, Event;
import uim.service.events.dispatcher : DEventDispatcher, EventDispatcher;
import uim.oop.datatypes.objects.classes.obj : UIMObject;

/// Manual registration port. Implementations choose the registration tokens
/// they own and must explicitly unsubscribe them when their lifetime ends.
interface IEventSubscriber {
    void subscribe(DEventDispatcher dispatcher);
}

/// Legacy manual subscriber base; no second registry or automatic side effects.
abstract class DEventSubscriber : UIMObject, IEventSubscriber {
    abstract void subscribe(DEventDispatcher dispatcher);
}

version(unittest) {
    private class TestSubscriber : DEventSubscriber {
        int calls;
        override void subscribe(DEventDispatcher dispatcher) {
            dispatcher.on("manual.first", (IEvent event) { ++calls; });
            dispatcher.on("manual.second", (IEvent event) { ++calls; });
        }
    }
}

unittest {
    auto dispatcher = EventDispatcher();
    IEventSubscriber subscriber = new TestSubscriber;
    subscriber.subscribe(dispatcher);
    assert(dispatcher.publish(Event("manual.first")) == 1);
    assert(dispatcher.publish(Event("manual.second")) == 1);
    assert((cast(TestSubscriber)subscriber).calls == 2);
}
