module uim.service.persistence.repositories.id;

import uim.foundation.core.datatypes.identifiers.typed : StringId;
import uim.service;

mixin(ShowModule!());

@safe:

class IdRepository(TEntity, TId) : BaseRepository!(TEntity), IIdRepository!(TEntity, TId) {
  protected TEntity[TId] store;

  this() {
    super();
  }

  override bool initialize(Json initData = Json(null)) {
    if (!super.initialize(initData)) {
      return false;
    }

    return true;
  }

  override bool exists(TEntity entity) {
    return store.byValue.any!(e => e == entity);
  }

  // @disable
  override size_t indexOf(TEntity entity) {
    return store.byValue.countUntil!(e => e == entity);
  }

  override size_t countAll() {
    return findAll().length;
  }

  override TEntity[] findAll(size_t offset = 0, size_t limit = 0) {
    return limit == 0
      ? store.byValue.array.skip(offset).array 
      : store.byValue.array.skip(offset).take(limit).array;
  }

  override void removeAll() {
    store = null;
  }

  bool existsById(TId id) {
    return (id in store) ? true : false;
  }

  TEntity findById(TId id) {
    if (id in store) {
      return store[id];
    }
    return TEntity.init;
  }

  void removeById(TId id) {
    // A missing lookup returns TEntity.init, whose id can be a valid key
    // (notably raw integer zero). Only invoke the remove hook on a hit.
    if (auto found = id in store) {
      auto entity = *found;
      remove(entity);
    }
  }

  bool existsAllById(TId[] ids) {
    return ids.all!(id => existsById(id));
  }

  TEntity[] findAllById(TId[] ids, bool onlyExisting = true) {
    return onlyExisting
      ? ids.filter!(id => existsById(id)).map!(id => findById(id)).array 
      : ids.map!(id => findById(id)).array;
  }

  void removeAllById(TId[] ids) {
    findAllById(ids).each!(e => remove(e));
  }

  override void save(TEntity entity) {
    store[entity.id] = entity;
  }

  override void update(TEntity entity) {
    if (existsById(entity.id)) {
      store[entity.id] = entity;
    }
  }

  override void remove(TEntity entity) {
    if (existsById(entity.id)) {
      store.remove(entity.id);
    }
  }

  override void saveAll(TEntity[] entities) {
    entities.each!(entity => save(entity));
  }

  override void updateAll(TEntity[] entities) {
    entities.each!(entity => update(entity));
  }

  override void removeAll(TEntity[] entities) {
    entities.each!(entity => remove(entity));
  }
}
///

alias TestEntityId = StringId!"TestEntity";

struct TestEntity {
  TestEntityId id;
  string name;

  bool opEquals(TestEntity other) const {
    return id == other.id && name == other.name;
  }
}

class TestRepository : IdRepository!(TestEntity, TestEntityId) {
}

unittest {
  TestEntity entity1 = TestEntity(TestEntityId.fromValue("1"), "Entity 1");
  TestEntity entity2 = TestEntity(TestEntityId.fromValue("2"), "Entity 2");

  auto repo = new TestRepository();
  repo.save(entity1);
  repo.save(entity2);

  assert(repo.existsById(TestEntityId.fromValue("1")));
  assert(repo.findById(TestEntityId.fromValue("1")) == entity1);
  assert(repo.countAll() == 2);

  repo.removeById(TestEntityId.fromValue("1"));
  assert(!repo.existsById(TestEntityId.fromValue("1")));
  assert(repo.countAll() == 1);
}

version (unittest) {
  private struct RepositoryNumericEntity(Id) {
    Id id;
    string name;
  }
}

@safe unittest {
  import uim.foundation.core.datatypes.identifiers.typed : LongId;
  alias Raw = RepositoryNumericEntity!long;
  auto raw = new IdRepository!(Raw, long)();
  raw.save(Raw(0, "zero"));
  raw.save(Raw(-1, "negative"));
  raw.removeById(99);
  assert(raw.countAll() == 2 && raw.existsById(0));
  raw.removeById(0);
  assert(raw.countAll() == 1 && !raw.existsById(0));

  alias Record = LongId!"RepositoryRecord";
  alias Typed = RepositoryNumericEntity!Record;
  auto typed = new IdRepository!(Typed, Record)();
  typed.save(Typed(Record.fromValue(0), "zero"));
  typed.save(Typed(Record.fromValue(-1), "negative"));
  typed.removeById(Record.fromValue(99));
  assert(typed.countAll() == 2 && typed.existsById(Record.fromValue(0)));
  typed.removeById(Record.fromValue(0));
  assert(!typed.existsById(Record.fromValue(0)) && typed.countAll() == 1);
}
