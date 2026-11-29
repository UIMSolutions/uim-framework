/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.oop.registries.registry;

import uim.oop;

mixin(ShowModule!());

@safe:


/// Basic registry implementation
class Registry(K, V) : IRegistry!(K, V) {
  this() {
  }

  private static Registry!(K, V) _instance;
  static Registry!(K, V) instance() {
    if (_instance is null) {
      _instance = new Registry!(K, V)();
    }
    return _instance;
  }

  protected V[K] _items;

  /// Registers a key-value pair in the registry
  IRegistry!(K, V) register(K key, V value) {
    _items[key] = value;
    return this;
  }

  /// Retrieves the value associated with the specified key
  V get(K key) {
    if (has(key)) {
      return _items[key];
    }
    throw new Exception("Item not found in registry: " ~ key.to!string);
  }

  /// Retrieves the value associated with the specified key, or the default value if the key does not exist
  V get(K key, V defaultValue) {
    return (has(key)) ? _items[key] : defaultValue;
  }

  bool has(K key) {
    return (key in _items) ? true : false;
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

  int opApply(scope int delegate(K key, V value) @safe dg) {
    int result = 0;
    foreach (key, value; _items) {
      result = dg(key, value);
      if (result)
        break;
    }
    return result;
  }

  /// Returns true if the registry is empty
  bool isEmpty() {
    return _items.length == 0;
  }

  /// Returns true if the registry contains the specified key
  bool containsKey(K key) {
    return has(key);
  }
  
  /// Returns true if the registry contains the specified value
  bool containsValue(V value) {
    return _items.values.any!(v => v == value);
  }

  /// Returns the value associated with the specified key, or the default value if the key does not exist
  V getOrDefault(K key, V defaultValue) {
    return (has(key)) ? _items[key] : defaultValue;
  }

  /// Returns the value associated with the specified key, or throws an exception if the key does not exist
  V getOrThrow(K key) {
    if (has(key)) {
      return _items[key];
    }
    throw new Exception("Item not found in registry: " ~ key.to!string);
  }
}
///
unittest {
  auto registry = Registry!(string, int).instance();
  registry.register("one", 1);
  registry.register("two", 2);

  assert(registry.get("one") == 1);
  assert(registry.get("two") == 2);
  assert(registry.get("three", -1) == -1); // Default value
  assert(registry.has("one") == true);
  assert(registry.has("three") == false); 
  registry.unregister("one");
  assert(registry.has("one") == false);
  registry.clear();
  assert(registry.count() == 0);
}
