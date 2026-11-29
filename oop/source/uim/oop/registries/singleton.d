/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.oop.registries.singleton;

import uim.oop;

mixin(ShowModule!());

@safe:

/**
 * Singleton registry - ensures single instance per key
 */
class SingletonRegistry(K, V) : IRegistry!(K, V) {
  private V[K] _instances;
  private V delegate() @safe[K] _factories;

  IRegistry!(K, V) register(K key, V delegate() @safe factory) {
    _factories[key] = factory;
    return this;
  }

  IRegistry!(K, V) register(K key, V value) {
    _instances[key] = value;
    return this;
  }

  V get(K key) {
    // Return existing instance if available
    if (key in _instances) {
      return _instances[key];
    }

    // Create new instance using factory
    if (key in _factories) {
      auto instance = _factories[key]();
      _instances[key] = instance;
      return instance;
    }

    throw new Exception("Item not found in singleton registry: " ~ key.to!string);
  }

  bool has(K key) {
    return (key in _instances) !is null || (key in _factories) !is null;
  }

  IRegistry!(K, V)  unregister(K key) {
    _instances.remove(key);
    _factories.remove(key);
    return this;
  }

  IRegistry!(K, V) clear() {
    _instances = null;
    _factories = null;
    return this;
  }

  K[] keys() {
    import std.algorithm : sort, uniq;
    import std.array : array;
    auto allKeys = _instances.keys ~ _factories.keys;
    return allKeys.sort.uniq.array;
  }

  V[] values() {
    return _instances.values;
  }

  size_t count() {
    return _instances.length;
  }

  /// Returns true if the registry is empty
  bool isEmpty() {
    return _instances.length == 0 && _factories.length == 0;
  }

  /// Returns true if the registry contains the specified key either in the instances or in the factories.
  bool containsKey(K key) {
    return (key in _instances) !is null || (key in _factories) !is null;
  }
  
  /// Returns true if the registry contains the specified value in the instances.
  bool containsValue(V value) {
    return false; // TODO: _instances.values.any!(v => v == value);
  }

  /// Returns the value associated with the specified key, or throws an exception if the key does not exist
  V getOrThrow(K key) {
    if (key in _instances) {
      return _instances[key];
    }
    if (key in _factories) {
      auto instance = _factories[key]();
      _instances[key] = instance;
      return instance;
    }
    throw new Exception("Item not found in singleton registry: " ~ key.to!string);
  }

  /// Returns the value associated with the specified key, or the default value if the key does not exist
  V getOrDefault(K key, V defaultValue) {
    if (key in _instances) {
      return _instances[key];
    }
    if (key in _factories) {
      auto instance = _factories[key]();
      _instances[key] = instance;
      return instance;
    }
    return defaultValue;
  }

}
///
unittest {
  mixin(ShowTest!"Testing SingletonRegistry class...");
  
  class TestService {
    int value;
    this() { value = 42; }
  }
  
  auto registry = new SingletonRegistry!(string, TestService);
  registry.register("service", () => new TestService());
  
  auto instance1 = registry.get("service");
  auto instance2 = registry.get("service");
  
  assert(instance1 is instance2); // Same instance
  assert(instance1.value == 42);

  // Test has method
  assert(registry.has("service") == true);
  assert(registry.has("nonexistent") == false);
}