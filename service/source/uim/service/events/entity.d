/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UIManufaktur)
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file.
* Authors: Ozan Nurettin Süel (aka UIManufaktur)
*****************************************************************************************************************/
module uim.service.events.entity;

import uim.service.events.event : DEvent, IEvent;
import uim.service.events.dispatcher : DEventDispatcher;
import uim.service.domain.types.ids.helper : serviceEntityIdToJson, serviceEntityIdIsUnassigned;
import vibe.data.json : Json;
import std.exception : enforce;

/// The write action, independent of domain entity representation and storage.
enum EntityWriteOperation { create, update, delete_ }

private string writeTopic(EntityWriteOperation operation, bool committed) {
    switch (operation) {
        case EntityWriteOperation.create:
            return committed ? "entity.afterCreate" : "entity.beforeCreate";
        case EntityWriteOperation.update:
            return committed ? "entity.afterUpdate" : "entity.beforeUpdate";
        case EntityWriteOperation.delete_:
            return committed ? "entity.afterDelete" : "entity.beforeDelete";
        default: throw new Exception("Invalid entity write operation");
    }
}

/// Opt-in application boundary for the Base entity lifecycle topics.
/// Does not save, validate or begin/commit transactions. The caller must
/// publish afterCommitted only once persistence has actually committed.
/// Uses the existing dispatcher (no extra registry) and canonical ID codec.
/// Entity type is a caller-defined stable domain name; no full entity snapshot.
/// Scope the dispatcher to the appropriate tenant/context.
final class EntityLifecyclePublisher {
    private DEventDispatcher dispatcher;

    this(DEventDispatcher dispatcher) {
        enforce(dispatcher !is null, "Entity lifecycle dispatcher required");
        this.dispatcher = dispatcher;
    }

    private static DEvent envelope(string topic, string entityType) {
        enforce(entityType.length != 0, "Entity type required");
        auto event = new DEvent(topic);
        event.setData("entityType", Json(entityType));
        return event;
    }

    private static DEvent identified(TId)(string topic, string entityType, TId id) {
        enforce(!serviceEntityIdIsUnassigned(id), "Assigned entity ID required");
        auto event = envelope(topic, entityType);
        event.setData("id", serviceEntityIdToJson(id));
        return event;
    }

    /// Synchronously notify before a write with an assigned ID. A listener
    /// that stops propagation vetoes this operation; caller must honor false.
    /// Callback exceptions propagate before persistence can proceed.
    bool before(TId)(EntityWriteOperation operation, string entityType, TId id) {
        auto event = identified(writeTopic(operation, false), entityType, id);
        dispatcher.publish(event);
        return !event.isPropagationStopped();
    }

    /// Before create when persistence will generate the ID. The id key is
    /// absent, not 0, empty text, null or a fabricated UUID.
    bool beforeCreate(string entityType) {
        auto event = envelope(writeTopic(EntityWriteOperation.create, false), entityType);
        dispatcher.publish(event);
        return !event.isPropagationStopped();
    }

    /// Publish only after a confirmed successful commit (including delete).
    /// Return the number of listeners invoked, NOT a persistence result.
    /// A callback failure propagates but cannot undo the committed storage
    /// change. Do not retry the write because notification failed.
    size_t afterCommitted(TId)(EntityWriteOperation operation, string entityType, TId id) {
        return dispatcher.publish(identified(writeTopic(operation, true), entityType, id));
    }

    /// Report a domain validation result, independent of persistence success.
    /// Validation and the decision whether to proceed remain with the caller.
    size_t validated(TId)(string entityType, TId id, bool isValid) {
        auto event = identified("entity.validated", entityType, id);
        event.setData("isValid", Json(isValid));
        return dispatcher.publish(event);
    }

    /// Validation of a new entity without an assigned ID.
    size_t validated(string entityType, bool isValid) {
        auto event = envelope("entity.validated", entityType);
        event.setData("isValid", Json(isValid));
        return dispatcher.publish(event);
    }

    /// Notify an observed domain state transition, without introducing a
    /// universal persistence-state enum or implying that a write committed.
    size_t stateChanged(TId)(string entityType, TId id, string oldState, string newState) {
        enforce(oldState.length != 0 && newState.length != 0 && oldState != newState,
            "Distinct entity states required");
        auto event = identified("entity.stateChanged", entityType, id);
        event.setData("oldState", Json(oldState));
        event.setData("newState", Json(newState));
        return dispatcher.publish(event);
    }
}

unittest {
    import uim.service.events.dispatcher : EventDispatcher;
    import std.exception : assertThrown;
    auto bus = EventDispatcher();
    auto lifecycle = new EntityLifecyclePublisher(bus);
    alias Op = EntityWriteOperation;
    string[] observed;
    bus.on("entity.beforeCreate", (IEvent event) {
        assert(event.getData("entityType") == Json("Material"));
        assert(!event.hasKey("id"));
        observed ~= event.name();
    });
    bus.on("entity.validated", (IEvent event) {
        assert(!event.hasKey("id"));
        assert(event.getData("isValid") == Json(false));
        observed ~= event.name();
    });
    bus.on("entity.afterCreate", (IEvent event) {
        assert(event.getData("id") == Json("000123"));
        observed ~= event.name();
    });
    assert(lifecycle.beforeCreate("Material"));
    assert(lifecycle.validated("Material", false) == 1);
    // Invalid input: no write/commit, no success topic.
    assert(observed == ["entity.beforeCreate", "entity.validated"]);
    // Only the application/persistence boundary confirms a later success.
    assert(lifecycle.afterCommitted(Op.create, "Material", "000123") == 1);
    assert(observed == ["entity.beforeCreate", "entity.validated", "entity.afterCreate"]);
    assertThrown(new EntityLifecyclePublisher(null));
    assertThrown(lifecycle.beforeCreate(""));
}

unittest {
    import uim.service.events.dispatcher : EventDispatcher;
    import std.exception : assertThrown;
    auto bus = EventDispatcher();
    auto lifecycle = new EntityLifecyclePublisher(bus);
    alias Op = EntityWriteOperation;
    int successCount;
    bus.on("entity.beforeUpdate", (IEvent event) {
        assert(event.getData("id") == Json(0));
        event.stopPropagation();
    }, 10);
    bus.on("entity.beforeUpdate", (IEvent event) { assert(false); });
    bus.on("entity.afterUpdate", (IEvent event) { ++successCount; });
    bool writeAttempted;
    if (lifecycle.before(Op.update, "Position", 0)) writeAttempted = true;
    assert(!writeAttempted && successCount == 0);

    // A throwing before listener likewise prevents reaching the write.
    bus.on("entity.beforeDelete", (IEvent event) { throw new Exception("precondition"); });
    assertThrown(lifecycle.before(Op.delete_, "Position", 0));
    // A failing post-commit handler is a notification failure, not rollback.
    bus.on("entity.afterUpdate", (IEvent event) { throw new Exception("notification"); });
    assertThrown(lifecycle.afterCommitted(Op.update, "Position", 0));
    assert(successCount == 1);
}

unittest {
    import uim.service.events.dispatcher : EventDispatcher;
    import uim.foundation.core.datatypes.identifiers.typed : IntId, StringId;
    import std.uuid : UUID;
    import std.exception : assertThrown;
    auto bus = EventDispatcher();
    auto lifecycle = new EntityLifecyclePublisher(bus);
    alias Op = EntityWriteOperation;
    alias PositionId = IntId!"Position";
    alias MaterialId = StringId!"Material";
    Json[] ids;
    bus.on("entity.afterDelete", (IEvent event) { ids ~= event.getData("id"); });
    assert(lifecycle.afterCommitted(Op.delete_, "Position", PositionId.fromValue(0)) == 1);
    assert(lifecycle.afterCommitted(Op.delete_, "Material", MaterialId.fromValue("0007")) == 1);
    auto uuid = UUID("12345678-1234-1234-1234-123456789abc");
    assert(lifecycle.afterCommitted(Op.delete_, "Document", uuid) == 1);
    assert(lifecycle.afterCommitted(Op.delete_, "Counter", ulong.max) == 1);
    assert(ids[0] == Json(0) && ids[1] == Json("0007"));
    assert(ids[2] == Json(uuid.toString));
    assert(ids[3].toString() == "18446744073709551615");
    assertThrown(lifecycle.afterCommitted(Op.delete_, "Position", PositionId.init));
    assertThrown(lifecycle.afterCommitted(Op.delete_, "Material", ""));
    assertThrown(lifecycle.afterCommitted(Op.delete_, "Document", UUID.init));
    assert(ids.length == 4);

    bus.on("entity.validated", (IEvent event) {
        assert(event.getData("id") == Json(0) && event.getData("isValid") == Json(true));
    });
    assert(lifecycle.validated("Position", 0, true) == 1);
    bus.on("entity.stateChanged", (IEvent event) {
        assert(event.getData("id") == Json("0007"));
        assert(event.getData("oldState") == Json("draft"));
        assert(event.getData("newState") == Json("released"));
    });
    assert(lifecycle.stateChanged("Material", "0007", "draft", "released") == 1);
    assertThrown(lifecycle.stateChanged("Material", "0007", "draft", "draft"));
    assert(lifecycle.before(Op.update, "Position", 0));
}
