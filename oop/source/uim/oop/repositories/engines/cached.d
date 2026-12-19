/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.oop.repositories.engines.cached;


import core.time : Duration, MonoTime;
import std.exception : enforce;
import uim.foundation.collections.cache : MemoryCache;
import uim.oop.repositories.interfaces.repository : IRepository;

/// Read-through decorator over an existing repository. The backend remains the
/// source of truth. Only successful single-key reads are cached; list/count/exists
/// always delegate. All mutations invalidate the entire cache before delegation,
/// including failed writes. No concurrent access or out-of-band freshness guarantee;
/// callers must externally synchronize and partition instances by data/tenant scope.
/// Values are not deep copied and must not be mutated through returned aliases.
final class CachedRepository(K, V) : IRepository!(K, V) {
  private IRepository!(K, V) backend;
  private MemoryCache!(K, V) cache;
  private MonoTime delegate() @safe clock;

  this(IRepository!(K, V) backend, size_t capacity, Duration ttl,
       MonoTime delegate() @safe clock = null) @safe {
    enforce(backend !is null, "CachedRepository requires a backend");
    this.backend = backend;
    cache = new MemoryCache!(K, V)(capacity, ttl);
    this.clock = clock;
  }

  private MonoTime timeNow() @safe {
    return clock is null ? MonoTime.currTime : clock();
  }

  override V findById(K id) @safe {
    V value;
    if (cache.tryGet(id, timeNow(), value)) return value;
    // Preserve the backend's not-found contract. The explicit exists check
    // distinguishes V.init as a legitimate value from the absence of an entity.
    value = backend.findById(id);
    if (backend.exists(id))
      cache.put(id, value, timeNow());
    return value;
  }

  override V[] findAll() @safe { return backend.findAll(); }
  override bool exists(K id) @safe { return backend.exists(id); }
  override size_t count() @safe { return backend.count(); }

  override void add(V entity) @safe { cache.clear(); backend.add(entity); }
  override void update(V entity) @safe { cache.clear(); backend.update(entity); }
  override void remove(V entity) @safe { cache.clear(); backend.remove(entity); }
  override bool removeById(K id) @safe { cache.clear(); return backend.removeById(id); }
  override void clear() @safe { cache.clear(); backend.clear(); }

  /// Explicit invalidation for callers observing external changes.
  void invalidate() @safe { cache.clear(); }
}

@safe unittest {
  import core.time : msecs;
  import uim.oop.repositories.memory : MemoryRepository;
  struct Entity { string id; int revision; }
  auto time = MonoTime.currTime;
  auto backend = new MemoryRepository!(string, Entity)(e => e.id);
  auto repo = new CachedRepository!(string, Entity)(backend, 1, 10.msecs, () => time);

  repo.add(Entity("001", 1));
  assert(repo.findById("001").revision == 1);
  // A direct backend write simulates an external update.
  backend.update(Entity("001", 2));
  assert(repo.findById("001").revision == 1);
  time += 10.msecs;
  assert(repo.findById("001").revision == 2);
  repo.update(Entity("001", 3));
  assert(repo.findById("001").revision == 3);
  assert(repo.findById("1") == Entity.init);
  repo.add(Entity("1", 4));
  assert(repo.findById("001").revision == 3);
  assert(repo.findById("1").revision == 4); // full cache never prevents reads
  assert(repo.count == 2 && repo.findAll.length == 2);
  assert(repo.removeById("001") && !repo.exists("001"));
  assert(repo.findById("001") == Entity.init);
  repo.remove(Entity("1", 4));
  assert(repo.count == 0);
  repo.add(Entity("001", 5));
  assert(repo.findById("001").revision == 5);
  backend.update(Entity("001", 6));
  repo.invalidate();
  assert(repo.findById("001").revision == 6);
  repo.clear();
  assert(repo.count == 0 && repo.findById("001") == Entity.init);
}

@safe unittest {
  import core.time : seconds;
  import std.uuid : UUID;
  import uim.oop.repositories.memory : MemoryRepository;
  auto numeric = new MemoryRepository!(long, long)(v => v);
  auto repo = new CachedRepository!(long, long)(numeric, 1, 1.seconds);
  repo.add(0);
  assert(repo.exists(0) && repo.findById(0) == 0);
  assert(repo.removeById(0) && !repo.exists(0));

  struct Entity { UUID id; string text; }
  auto uuids = new MemoryRepository!(UUID, Entity)(e => e.id);
  auto uuidRepo = new CachedRepository!(UUID, Entity)(uuids, 1, 1.seconds);
  auto id = UUID("12345678-1234-1234-1234-123456789abc");
  uuidRepo.add(Entity(id, "uuid"));
  assert(uuidRepo.findById(id).text == "uuid");
  assert(uuidRepo.removeById(id) && !uuidRepo.exists(id));
}
