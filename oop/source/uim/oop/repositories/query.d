/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UIManufaktur)
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file.
* Authors: Ozan Nurettin Süel (aka UIManufaktur)
*****************************************************************************************************************/
module uim.oop.repositories.query;

import std.algorithm : filter, find, count;
import std.array : array;
import std.exception : enforce;
import uim.oop.repositories.interfaces.repository : IRepository;
import uim.oop.repositories.interfaces.specification : ISpecification;
import uim.foundation.oop.specification : Specification;

/// Shared traversal via Phobos. Safety is inferred from the predicate
/// instantiation; no trusted wrapper for arbitrary Foundation callbacks.
private V[] selectMatching(V, P)(V[] values, P predicate) {
    return values.filter!(value => predicate(value)).array;
}

private bool pickMatching(V, P)(V[] values, P predicate, out V result) {
    auto remaining = values.find!(value => predicate(value));
    if (remaining.length == 0) return false;
    result = remaining[0];
    return true;
}

private size_t countMatching(V, P)(V[] values, P predicate) {
    return count!(value => predicate(value))(values);
}

/// Query an existing repository, not a second store. Each call obtains the
/// backend's findAll result; no order, consistent snapshot, database pushdown
/// or deep-copy guarantee is added. Callbacks must not mutate the repository.
/// For large/remote stores, implement backend-native filtered queries instead.
struct RepositoryQuery(K, V) {
    alias SafePredicate = bool delegate(V) @safe;
    private IRepository!(K, V) backend;

    this(IRepository!(K, V) backend) @safe {
        enforce(backend !is null, "Query requires a repository");
        this.backend = backend;
    }

    private V[] values() @safe {
        enforce(backend !is null, "Query requires a repository");
        return backend.findAll();
    }

    V[] findWhere(SafePredicate predicate) @safe {
        enforce(predicate !is null, "Query predicate required");
        return selectMatching(values(), predicate);
    }

    /// Presence is independent of the value; a stored V.init can match.
    bool tryFindFirst(SafePredicate predicate, out V result) @safe {
        enforce(predicate !is null, "Query predicate required");
        return pickMatching(values(), predicate, result);
    }

    size_t countWhere(SafePredicate predicate) @safe {
        enforce(predicate !is null, "Query predicate required");
        return countMatching(values(), predicate);
    }

    V[] find(ISpecification!V spec) @safe {
        enforce(spec !is null, "Query specification required");
        return findWhere((V value) => spec.isSatisfiedBy(value));
    }

    bool tryFindOne(ISpecification!V spec, out V result) @safe {
        enforce(spec !is null, "Query specification required");
        return tryFindFirst((V value) => spec.isSatisfiedBy(value), result);
    }

    size_t count(ISpecification!V spec) @safe {
        enforce(spec !is null, "Query specification required");
        return countWhere((V value) => spec.isSatisfiedBy(value));
    }

    // Foundation Specification currently accepts arbitrary delegates, not
    // @safe delegates only. Expose this honestly at the boundary.
    V[] find(Specification!V spec) @system {
        enforce(spec.isAssigned(), "Query specification required");
        return selectMatching(values(), (V value) => spec.isSatisfiedBy(value));
    }

    bool tryFindOne(Specification!V spec, out V result) @system {
        enforce(spec.isAssigned(), "Query specification required");
        return pickMatching(values(), (V value) => spec.isSatisfiedBy(value), result);
    }

    size_t count(Specification!V spec) @system {
        enforce(spec.isAssigned(), "Query specification required");
        return countMatching(values(), (V value) => spec.isSatisfiedBy(value));
    }
}

@safe unittest {
    import std.exception : assertThrown;
    import uim.oop.repositories.memory : MemoryRepository;
    auto repository = new MemoryRepository!(long, long)(value => value);
    auto query = RepositoryQuery!(long, long)(repository);
    alias SafePredicate = RepositoryQuery!(long, long).SafePredicate;
    assertThrown(query.findWhere(SafePredicate.init));
    assertThrown(query.find(cast(ISpecification!long)null));
    long result = 5;
    assert(!query.tryFindFirst(v => true, result) && result == 0);
    repository.add(0);
    repository.add(-1);
    repository.add(2);
    assert(query.tryFindFirst(v => v == 0, result) && result == 0);
    assert(!query.tryFindFirst(v => v == 999, result) && result == 0);
    assert(query.countWhere(v => v >= 0) == 2);
    assert(query.findWhere(v => v == -1) == [-1L]);
    size_t calls;
    assert(query.tryFindFirst((long v) { ++calls; return true; }, result));
    assert(calls == 1); // First match does not traverse the whole result.
    assertThrown(query.findWhere((long v) { if (v == 0) throw new Exception("predicate"); return true; }));
}

unittest {
    import std.exception : assertThrown;
    import uim.oop.repositories.memory : MemoryRepository;
    struct Record { string id; int revision; }
    auto repository = new MemoryRepository!(string, Record)(r => r.id);
    repository.add(Record("0001", 0));
    repository.add(Record("1", 1));
    repository.add(Record("2", 2));
    auto query = RepositoryQuery!(string, Record)(repository);
    auto leadingZero = Specification!Record(r => r.id == "0001");
    auto initial = Specification!Record(r => r.revision == 0);
    auto criterion = leadingZero.andAlso(initial);
    assert(query.count(criterion) == 1);
    auto selected = query.find(criterion);
    assert(selected.length == 1 && selected[0].id == "0001");
    Record result;
    assert(query.tryFindOne(criterion, result) && result.id == "0001");
    assert(query.count(criterion.negate()) == 2);
    assertThrown(query.find(Specification!Record.init));
    repository.clear();
    assertThrown(query.count(Specification!Record.init));
    assert(!query.tryFindOne(criterion, result) && result == Record.init);
}
