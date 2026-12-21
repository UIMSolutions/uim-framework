/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UIManufaktur) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UIManufaktur)
*****************************************************************************************************************/
/// Legacy synchronous API facade. New code imports uim.service.events.
module uim.events;
public import uim.service.events;

unittest {
    auto dispatcher = EventDispatcher();
    int count;
    dispatcher.once("legacy", (IEvent event) { ++count; });
    dispatcher.dispatch(Event("legacy"));
    dispatcher.dispatch(Event("legacy"));
    assert(count == 1);
}
