/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.oop.registries.hierarchical;

import uim.oop;

mixin(ShowModule!());

@safe:

/**
  * Hierarchical registry implementation that supports parent-child relationships between registries.
  * Child registries can inherit items from their parent registry, allowing for flexible scoping and overrides.
  *
  * Example usage:
  * auto parent = new HierarchicalRegistry!(string, int);
  * parent.register("global", 100);
  *
  * auto child = parent.createChild();
  * child.register("local", 200);
  *
  * assert(child.get("local") == 200); // Local item
  * assert(child.get("global") == 100); // Inherited from parent
  */
class HierarchicalRegistry(K, V) : IRegistry!(K, V) {///
  private V[K] _items;
  private HierarchicalRegistry!(K, V) _parent;

  this(HierarchicalRegistry!(K, V) parent = null) {
    _parent = parent;
  }

  IRegistry!(K, V) register(K key, V value) {
    _items[key] = value;
    return this;
  }

  V get(K key) {
    // Check local registry
    if (auto item = key in _items) {
      return *item;
    }

    // Check parent registry
    if (_parent !is null) {
      return _parent.get(key);
    }

    throw new Exception("Item not found in hierarchical registry: " ~ key.to!string);
  }

  bool has(K key) {
    if ((key in _items) !is null) {
      return true;
    }
    if (_parent !is null) {
      return _parent.has(key);
    }
    return false;
  }

  bool hasLocal(K key) {
    return (key in _items) !is null;
  }

  IRegistry!(K, V) unregister(K key) {
    _items.remove(key);
    return this;
  }

  IRegistry!(K, V) clear() {
    _items = null;
    return this;
  }

  K[] keys() {
    return _items.keys;
  }

  V[] values() {
    return _items.values;
  }

  size_t count() {
    return _items.length;
  }

  void setParent(HierarchicalRegistry!(K, V) parent) {
    _parent = parent;
  }

  HierarchicalRegistry!(K, V) createChild() {
    return new HierarchicalRegistry!(K, V)(this);
  }

  /// Returns true if the registry is empty
  bool isEmpty() {
    return _items.length == 0;
  }

  /// Returns true if the registry contains the specified key
  bool containsKey(K key) {
    return (key in _items) !is null || (_parent !is null && _parent.containsKey(key));
  }
  
  /// Returns true if the registry contains the specified value
  bool containsValue(V value) {
    if (_items.values.any!(v => v == value)) {
      return true;
    }
    if (_parent !is null) {
      return _parent.containsValue(value);
    }
    return false;
  }

  /// Returns the value associated with the specified key, or the default value if the key does not exist
  V getOrDefault(K key, V defaultValue) {
    if (auto item = key in _items) {
      return *item;
    }
    if (_parent !is null) {
      return _parent.getOrDefault(key, defaultValue);
    }
    return defaultValue;
  }
  
  /// Returns the value associated with the specified key, or throws an exception if the key does not exist
  V getOrThrow(K key) {
    if (key in _items) {
      return _items[key];
    }
    if (_parent !is null) {
      return _parent.getOrThrow(key);
    }
    throw new Exception("Item not found in hierarchical registry: " ~ key.to!string);
  }

}
///
unittest {
  mixin(ShowTest!"Test hierarchical registry");

  auto parent = new HierarchicalRegistry!(string, int);
  parent.register("global", 100);
  
  auto child = parent.createChild();
  child.register("local", 200);
  
  assert(child.has("local"));
  assert(child.has("global")); // Inherited from parent
  assert(child.hasLocal("local"));
  assert(!child.hasLocal("global"));
  
  assert(child.get("local") == 200);
  assert(child.get("global") == 100);

  // Test override
  child.register("global", 300);
  assert(child.get("global") == 300); // Local override
  assert(parent.get("global") == 100); // Parent remains unchanged
}