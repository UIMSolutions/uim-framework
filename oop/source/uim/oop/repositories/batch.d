/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UIManufaktur)
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file.
* Authors: Ozan Nurettin Süel (aka UIManufaktur)
*****************************************************************************************************************/
module uim.oop.repositories.batch;

import std.exception : enforce;
import uim.oop.repositories.interfaces.repository : IRepository;
import uim.oop.repositories.query : RepositoryQuery;

@safe:

/// Sequential batch adapter for existing repositories. No generated keys,
/// implicit upsert classification, transactional/rollback guarantee or replay.
/// Exceptions propagate and previously invoked writes may have taken effect.
struct RepositoryBatch(K, V) {
    private IRepository!(K, V) backend;

    this(IRepository!(K, V) backend) {
        enforce(backend !is null, "Batch requires a repository");
        this.backend = backend;
    }

    private void requireBackend() {
        enforce(backend !is null, "Batch requires a repository");
    }

    /// Return the number of completed add calls, not committed rows.
    size_t addAll(V[] entities) {
        requireBackend();
        foreach (entity; entities) backend.add(entity);
        return entities.length;
    }

    /// Return the number of completed update calls, not changed rows.
    size_t updateAll(V[] entities) {
        requireBackend();
        foreach (entity; entities) backend.update(entity);
        return entities.length;
    }

    /// Count removals acknowledged by the repository's boolean contract.
    size_t removeAllById(K[] ids) {
        requireBackend();
        size_t removed;
        foreach (id; ids) if (backend.removeById(id)) ++removed;
        return removed;
    }

    /// Explicit key extractor; never assume a UUID or an entity.id member.
    /// Evaluate predicates and extract all selected keys before any removal.
    /// Callbacks must not change the repository. No atomicity under concurrent
    /// mutation and no guarantee of rollback if a subsequent removal throws.
    size_t removeWhere(bool delegate(V) @safe predicate,
                       K delegate(V) @safe keyExtractor) {
        requireBackend();
        enforce(keyExtractor !is null, "Batch key extractor required");
        auto selected = RepositoryQuery!(K, V)(backend).findWhere(predicate);
        K[] ids;
        foreach (entity; selected) ids ~= keyExtractor(entity);
        return removeAllById(ids);
    }
}

unittest {
    import std.exception : assertThrown;
    import uim.oop.repositories.memory : MemoryRepository;
    struct Record { long key; string text; }
    auto repository = new MemoryRepository!(long, Record)(r => r.key);
    auto batch = RepositoryBatch!(long, Record)(repository);
    assert(batch.addAll([Record(0, "zero"), Record(-1, "negative"), Record(2, "two")]) == 3);
    assert(repository.exists(0) && repository.count == 3);
    assert(batch.updateAll([Record(0, "updated"), Record(99, "not inserted")]) == 2);
    assert(repository.findById(0).text == "updated" && !repository.exists(99));
    assert(batch.removeAllById([2L, 2L, 99L]) == 1);
    assertThrown(batch.removeWhere((Record r) { if (r.key == 0) throw new Exception("predicate"); return true; }, r => r.key));
    assert(repository.count == 2);
    assertThrown(batch.removeWhere(r => true, (Record r) { if (r.key == 0) throw new Exception("key"); return r.key; }));
    assert(repository.count == 2);
    assert(batch.removeWhere(r => r.key == 0, r => r.key) == 1);
    assert(repository.exists(-1) && !repository.exists(0));
    assert(batch.addAll([]) == 0);
    assert(batch.removeAllById([]) == 0);
}

unittest {
    import std.exception : assertThrown;
    import uim.oop.repositories.memory : MemoryRepository;
    class FailingRepository : MemoryRepository!(string, string) {
        this() { super((string value) => value); }
        override void add(string value) {
            if (value == "002") throw new Exception("write failed");
            super.add(value);
        }
    }
    auto repository = new FailingRepository;
    auto batch = RepositoryBatch!(string, string)(repository);
    assertThrown(batch.addAll(["001", "002", "003"]));
    assert(repository.exists("001") && !repository.exists("003"));
}
