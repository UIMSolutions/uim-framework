/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UIManufaktur) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UIManufaktur)
*****************************************************************************************************************/
module uim.service.events;

// Opt-in boundary: do not inject the generic Event name into uim.service.
public import uim.service.events.event : IEvent, DEvent, Event;
public import uim.service.events.dispatcher : EventCallback, EventSubscription, DEventDispatcher, EventDispatcher;

public import uim.service.events.attributes : EventListener, EventListenerOnce, EventName, hasEventAttribute, getEventName, hasListenerAttribute, hasListenerOnceAttribute, getListenerAttribute, getListenerOnceAttribute;
public import uim.service.events.annotated : registerAnnotatedListeners, unregisterAnnotatedListeners, DAnnotatedEventHandler, RegisterAnnotated;
public import uim.service.events.subscriber : IEventSubscriber, DEventSubscriber;

public import uim.service.events.entity : EntityWriteOperation, EntityLifecyclePublisher;
