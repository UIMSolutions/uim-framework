/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.oop.repositories.unitofwork;

import uim.oop.repositories.interfaces.repository : IRepository;
import uim.oop.repositories.interfaces.unitofwork : IUnitOfWork;
import std.exception : enforce;

@safe:

/// Sequential staging adapter for IRepository!(K,V), NOT a storage transaction.
/// Each queued operation is invoked in registration order. A successful call
/// is not proof of durable persistence (the repository methods return void).
/// If an operation throws, earlier calls may already have modified storage,
/// and even the failing operation may have side effects. Block automatic
/// retries until the caller reconciles state and discards the pending queue.
/// Single-owner, no concurrency or deep copies of reference-valued entities.
class UnitOfWork(K, V) : IUnitOfWork {
    private enum ChangeType { Added, Modified, Removed }
    private struct Change {
        V entity;
        ChangeType type;
    }

    private Change[] changes;
    private IRepository!(K, V) repository;
    private bool committing;
    private bool failed_;

    this(IRepository!(K, V) repository) {
        enforce(repository !is null, "UnitOfWork requires a repository");
        this.repository = repository;
    }

    private void requireIdle() {
        enforce(!committing, "UnitOfWork is applying changes");
    }

    private void requireReady() {
        requireIdle();
        enforce(!failed_, "Previous write failed; reconcile state and discard pending changes");
    }

    void registerNew(V entity) {
        requireReady();
        changes ~= Change(entity, ChangeType.Added);
    }

    void registerDirty(V entity) {
        requireReady();
        changes ~= Change(entity, ChangeType.Modified);
    }

    void registerDeleted(V entity) {
        requireReady();
        changes ~= Change(entity, ChangeType.Removed);
    }

    /// Apply queued operations; remove only acknowledged calls from the queue.
    /// On failure, the failing entry and unreached entries remain pending for
    /// inspection of their count. A subsequent commit must not replay them.
    override void commit() {
        requireReady();
        committing = true;
        size_t completed;
        scope(exit) {
            changes = completed == changes.length ? null : changes[completed .. $];
            committing = false;
        }
        scope(failure) failed_ = true;
        foreach (change; changes) {
            final switch (change.type) {
                case ChangeType.Added: repository.add(change.entity); break;
                case ChangeType.Modified: repository.update(change.entity); break;
                case ChangeType.Removed: repository.remove(change.entity); break;
            }
            ++completed;
        }
    }

    /// Discard pending registrations and reset failure state. Never undoes
    /// repository writes; callers must reconcile partial results themselves.
    override void rollback() {
        requireIdle();
        changes = null;
        failed_ = false;
    }

    override bool hasChanges() { return changes.length != 0; }
    size_t changeCount() { return changes.length; }
    bool failed() { return failed_; }
}

unittest {
    import uim.oop.repositories.memory : MemoryRepository;
    import std.exception : assertThrown;
    struct Record { long id; string text; }
    auto repo = new MemoryRepository!(long, Record)(value => value.id);
    auto work = new UnitOfWork!(long, Record)(repo);
    assertThrown(new UnitOfWork!(long, Record)(null));
    work.registerNew(Record(0, "zero"));
    work.registerNew(Record(-1, "negative"));
    assert(work.hasChanges && work.changeCount == 2 && !repo.exists(0));
    work.commit();
    assert(!work.hasChanges && !work.failed && repo.exists(0) && repo.exists(-1));
    work.registerDirty(Record(0, "changed"));
    work.registerDeleted(Record(-1, "negative"));
    work.commit();
    assert(repo.findById(0).text == "changed" && !repo.exists(-1));
    work.registerDeleted(Record(0, "changed"));
    work.rollback();
    assert(!work.hasChanges && repo.exists(0));
    work.commit();
    assert(repo.count == 1);
}

unittest {
    import uim.oop.repositories.memory : MemoryRepository;
    import std.exception : assertThrown;
    struct Record { string id; int revision; }
    class FailingRepository : MemoryRepository!(string, Record) {
        this() { super((Record value) => value.id); }
        override void add(Record value) {
            // Deliberately fail AFTER a side effect to test ambiguity.
            super.add(value);
            if (value.id == "002") throw new Exception("write outcome uncertain");
        }
    }
    auto repo = new FailingRepository;
    auto work = new UnitOfWork!(string, Record)(repo);
    work.registerNew(Record("001", 1));
    work.registerNew(Record("002", 2));
    work.registerNew(Record("003", 3));
    assertThrown(work.commit());
    assert(work.failed && work.changeCount == 2);
    assert(repo.exists("001") && repo.exists("002") && !repo.exists("003"));
    assertThrown(work.commit());
    assertThrown(work.registerNew(Record("004", 4)));
    work.rollback();
    assert(!work.failed && !work.hasChanges);
    // Discarding pending work is not a storage rollback.
    assert(repo.exists("001") && repo.exists("002"));
    work.registerNew(Record("003", 3));
    work.commit();
    assert(repo.count == 3 && !work.hasChanges);
}
