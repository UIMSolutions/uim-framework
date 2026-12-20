/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UIManufaktur)
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file.
* Authors: Ozan Nurettin Süel (aka UIManufaktur)
*****************************************************************************************************************/
module uim.oop.repositories.specification;

import uim.oop.repositories.memory : MemoryRepository;
import uim.oop.repositories.interfaces.specification : ISpecification, ISpecificationRepository;
import uim.oop.repositories.query : RepositoryQuery;

@safe:

/// Restore the previously commented Base/Framework query facade. The storage
/// remains MemoryRepository; all traversal uses the shared query adapter.
class SpecificationRepository(K, V) : MemoryRepository!(K, V), ISpecificationRepository!(V, K) {
    this(K delegate(V) @safe keyExtractor) { super(keyExtractor); }

    V[] find(ISpecification!V spec) {
        return RepositoryQuery!(K, V)(this).find(spec);
    }

    /// Legacy sentinel return; use tryFindOne to distinguish a stored V.init.
    V findOne(ISpecification!V spec) {
        V value;
        tryFindOne(spec, value);
        return value;
    }

    bool tryFindOne(ISpecification!V spec, out V value) {
        return RepositoryQuery!(K, V)(this).tryFindOne(spec, value);
    }

    override size_t count() { return super.count(); }
    size_t count(ISpecification!V spec) {
        return RepositoryQuery!(K, V)(this).count(spec);
    }
}

unittest {
    import std.exception : assertThrown;
    struct Record { string key; int revision; }
    class Initial : ISpecification!Record {
        bool isSatisfiedBy(Record value) { return value.revision == 0; }
    }
    auto repo = new SpecificationRepository!(string, Record)(r => r.key);
    ISpecificationRepository!(Record, string) viaInterface = repo;
    auto spec = new Initial;
    repo.add(Record("001", 0));
    repo.add(Record("1", 1));
    assert(repo.count() == 2 && repo.count(spec) == 1);
    assert(viaInterface.count(spec) == 1);
    assert(viaInterface.findOne(spec).key == "001");
    Record found;
    assert(repo.tryFindOne(spec, found) && found.key == "001");
    assert(repo.find(spec).length == 1);
    assertThrown(repo.find(null));
    repo.clear();
    assert(!repo.tryFindOne(spec, found) && found == Record.init);
}

unittest {
    import uim.oop.repositories.repository : AbstractSpecificationRepository;
    import uim.oop.repositories.interfaces.repository : IRepository;

    struct Record { long id; string text; }
    // Prove the formerly unresolved abstract template works with heterogeneous
    // V,K, not just a declaration that happens to pass an uninstantiated build.
    class Concrete : AbstractSpecificationRepository!(Record, long) {
        private MemoryRepository!(long, Record) memory;
        this() {
            super((Record value) => value.id);
            memory = new MemoryRepository!(long, Record)(r => r.id);
        }
        override void add(Record v) { memory.add(v); }
        override void update(Record v) { memory.update(v); }
        override void remove(Record v) { memory.remove(v); }
        override bool removeById(long key) { return memory.removeById(key); }
        override Record findById(long key) { return memory.findById(key); }
        override Record[] findAll() { return memory.findAll(); }
        override bool exists(long key) { return memory.exists(key); }
        override size_t count() { return memory.count(); }
        override void clear() { memory.clear(); }
    }
    class DefaultRecord : ISpecification!Record {
        bool isSatisfiedBy(Record value) { return value.id == 0; }
    }
    auto repo = new Concrete;
    auto spec = new DefaultRecord;
    ISpecificationRepository!(Record, long) viaInterface = repo;
    IRepository!(long, Record) base = repo;
    repo.add(Record.init);
    assert(base.count() == 1 && viaInterface.count(spec) == 1);
    assert(viaInterface.findOne(spec) == Record.init);
    Record result;
    assert(repo.tryFindOne(spec, result) && result == Record.init);
    repo.clear();
    assert(!repo.tryFindOne(spec, result));
}
