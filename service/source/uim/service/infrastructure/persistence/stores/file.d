module uim.service.infrastructure.persistence.stores.file;

import uim.foundation.core.datatypes.identifiers.typed : StringId;
import uim.service;
import std.algorithm.searching : canFind;
import std.conv : to;
import std.exception : enforce;

mixin(ShowModule!());

@safe:

class FileStore(TEntity, TId) : IStore {
    protected string path;

    this() {
        this.initialize();
    }

    this(string path) {
        this.initialize(Json.emptyObject
            .set("path", path));
    }

    this(Json initData) {
        this.initialize(initData);
    }

    bool initialize(Json initData = Json(null)) {
        if (initData.isNull)
            return false;

        this.path = initData.getString("path");
        path.mkdirRecurse;
        return true;
    }

    bool exists(TEntity entity) {
        return this.exists(entity.id);
    }

    // A logical identifier is one filename, not a path. Numeric IDs use their
    // decimal representation; text retains leading zeros.
    private string storageFile(TId id) {
        enforce(this.path.length != 0, "FileStore is not initialized");
        auto key = to!string(id.value);
        enforce(key.length && key != "." && key != ".." &&
            !key.canFind('/') && !key.canFind('\\') && !key.canFind(':') &&
            !key.canFind('\0'), "Identifier is not a single filename component");
        return buildPath(this.path, key);
    }

    bool exists(TId id) {
        return std.file.exists(storageFile(id));
    }

    size_t count() {
        size_t findings;
        (() @trusted {
            findings = dirEntries(this.path, SpanMode.shallow).filter!(f => f.isFile)
                .array.length;
        })();

        return findings;
    }

    size_t count(bool delegate(TEntity) @safe predicate) {
        return this.entities().filter!((TEntity e) => predicate(e)).array.length;
    }

    TEntity entity(string data) {
        return deserializeIdentifierJson!TEntity(parseJsonString(data));
    }

    TEntity entity(TId id) {
        string fileName = storageFile(id);
        if (!std.file.exists(fileName))
            return TEntity.init;

        return entity(readText(fileName));
    }

    TEntity[] entities() {
        TEntity[] findings;
        (() @trusted {
            findings = dirEntries(this.path, SpanMode.shallow).filter!(f => f.isFile)
                .map!(f => entity(readText(f.name)))
                .array;
        })();

        return findings;
    }

    TEntity[] entities(bool delegate(TEntity) @safe predicate) {
        return this.entities().filter!((TEntity e) => predicate(e)).array;
    }

    StoreResult update(TEntity entity) {
        if (!this.exists(entity))
            return StoreResult(false, "Entity does not exist.");

        Json jsonObject = serializeIdentifierJson(entity);
        string fileName = storageFile(entity.id);

        // std.file.write speichert den String direkt in die Datei
        std.file.write(fileName, jsonObject.toPrettyString());
        return StoreResult(true, "Entity updated successfully.");
    }

    StoreResult save(TEntity entity) {
        if (this.exists(entity))
            return StoreResult(false, "Entity already exists.");

        Json jsonObject = serializeIdentifierJson(entity);
        string fileName = storageFile(entity.id);

        // std.file.write speichert den String direkt in die Datei
        std.file.write(fileName, jsonObject.toPrettyString());
        return StoreResult(true, "Entity saved successfully.");
    }

    StoreResult remove(TEntity entity) {
        if (!this.exists(entity))
            return StoreResult(false, "Entity does not exist.");

        string fileName = storageFile(entity.id);
        if (std.file.exists(fileName))
            std.file.remove(fileName);
        return StoreResult(true, "Entity removed successfully.");
    }

    StoreResult removeById(TId id) {
        if (!this.exists(id))
            return StoreResult(false, "Entity does not exist.");

        string fileName = storageFile(id);
        if (std.file.exists(fileName))
            std.file.remove(fileName);
        return StoreResult(true, "Entity removed successfully.");
    }
}

alias TestId = StringId!"Test";
struct TestEntity {
    TestId id;
    string name;
}

unittest {
    import std.exception : assertThrown;
    import std.file : tempDir, rmdirRecurse;
    import uim.foundation.core.datatypes.identifiers.typed : IntId;

    auto directory = buildPath(tempDir(), "uim-file-store-" ~ randomUUID().toString());
    auto store = new FileStore!(TestEntity, TestId)(directory);
    scope(exit) { if (std.file.exists(directory)) rmdirRecurse(directory); }

    auto first = TestEntity(TestId.fromValue("000123"), "Entity 1");
    auto second = TestEntity(TestId.fromValue("123"), "Entity 2");

    assert(store.count == 0);
    assert(store.save(first).success);
    assert(store.save(second).success);
    assert(!store.save(first).success);
    assert(std.file.exists(buildPath(directory, "000123")));
    assert(store.count == 2);
    assert(store.entity(first.id) == first);
    assert(store.entity(second.id) == second);
    assert(store.entities().canFind(first));
    first.name = "Updated";
    assert(store.update(first).success);
    assert(store.entity(first.id) == first);
    assertThrown(store.exists(TestId.fromValue("../escape")));
    assertThrown(store.exists(TestId.fromValue("..")));
    assertThrown(store.exists(TestId.init));
    assert(store.removeById(first.id).success);
    assert(!store.exists(first.id));
    assert(store.remove(second).success);
    assert(store.count == 0);

    alias NumberId = IntId!"Record";
    static struct NumericEntity { NumberId id; string name; }
    auto numbers = new FileStore!(NumericEntity, NumberId)(directory);
    auto zero = NumericEntity(NumberId.fromValue(0), "zero");
    assert(numbers.save(zero).success);
    assert(numbers.entity(zero.id) == zero);
    assert(numbers.removeById(zero.id).success);
}
