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
  static IRegistry!(K, V) _instance;

  this() {
    if (_instance is null) {
      _instance = new Registry!(K, V)();
    }
  }


  static auto instance() {
    if (_instance is null) {
      _instance = new Registry!(K, V)();
    }
    return _instance;
  }

  IRegistry!(K, V) register(K key, V value) {
    _instance.register(key, value);
    return this;
  }

  V get(K key) {
    // Return existing instance if available
    if (_instance.has(key)) {
      return _instance.get(key);
    }

    // Create new instance using factory
    if (_instance.has(key)) {
      auto instance = _instance.get(key);
      return instance;
    }

    throw new Exception("Item not found in singleton registry: " ~ key.to!string);
  }

  bool has(K key) {
    return _instance.has(key);
  }

  IRegistry!(K, V)  unregister(K key) {
    _instance.unregister(key);
    return this;
  }

  IRegistry!(K, V) clear() {
    _instance.clear();
    return this;
  }

  K[] keys() {
    import std.algorithm : sort, uniq;
    import std.array : array;
    auto allKeys = _instance.keys;
    return allKeys.sort.uniq.array;
  }

  V[] values() {
    return _instance.values;
  }

  size_t count() {
    return _instance.count;
  }

  /// Returns true if the registry is empty
  bool isEmpty() {
    return _instance.isEmpty;
  }

  /// Returns true if the registry contains the specified key either in the instances or in the factories.
  bool containsKey(K key) {
    return _instance.has(key);
  }
  
  /// Returns true if the registry contains the specified value in the instances.
  bool containsValue(V value) {
    return false; // TODO: _instances.values.any!(v => v == value);
  }

  /// Returns the value associated with the specified key, or throws an exception if the key does not exist
  V getOrThrow(K key) {
    return _instance.getOrThrow(key);
  }

  /// Returns the value associated with the specified key, or the default value if the key does not exist
  V getOrDefault(K key, V defaultValue) {
    return _instance.getOrDefault(key, defaultValue);
  }

}
///
unittest {
  mixin(ShowTest!"Testing SingletonRegistry class...");

  class TestService {
    int value;
    this() { value = 42; }
  }
  
  auto instance = SingletonRegistry!(string, TestService).instance();
  instance.register("service", new TestService());
  auto serviceInstance = instance.get("service");
  assert(serviceInstance.value == 42);
  // Test has method
  assert(instance.has("service") == true);
  assert(instance.has("nonexistent") == false);

  // Test getOrThrow method
  auto serviceInstance2 = instance.getOrThrow("service");
  assert(serviceInstance2 is serviceInstance);

  bool exceptionThrown = false;
  try {
    instance.getOrThrow("nonexistent");
  } catch (Exception e) {
    exceptionThrown = true;
  }
  assert(exceptionThrown);

  // Test getOrDefault method
  auto serviceInstance3 = instance.getOrDefault("service", new TestService());
  assert(serviceInstance3 is serviceInstance);
  auto serviceInstance4 = instance.getOrDefault("nonexistent", new TestService());
  assert(serviceInstance4.value == 42);

  // Test isEmpty method
  assert(instance.isEmpty() == false);

  // Test count method
  assert(instance.count() == 1);

}