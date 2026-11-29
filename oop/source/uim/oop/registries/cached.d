/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.oop.registries.cached;

import uim.oop;
import std.conv : to;
import std.algorithm : sort, uniq, any;
import std.array : array;

mixin(ShowModule!());

@safe:

/**
  * Lazy registry implementation that supports deferred creation of values using factory delegates.
  * Values are created on demand and cached for subsequent access.
  *
  * Example usage:
  * auto registry = new CachedRegistry!(string, MyService);
  * registry.register("service", () => new MyService());
  * auto service = registry.get("service"); // MyService instance is created on first access
  */
class CachedRegistry(K, V) : IRegistry!(K, V) {
  private V[K] _cache;
  private V delegate() @safe[K] _factories;

  /// Registers a factory delegate for the specified key. The value will be created lazily on first access.
  IRegistry!(K, V) register(K key, V delegate() @safe factory) {
    _factories[key] = factory;
    return this;
  }

  /// Registers a value for the specified key. The value is stored in the cache immediately.
  IRegistry!(K, V) register(K key, V value) {
    _cache[key] = value;
    return this;
  }

  /// Retrieves the value associated with the specified key. If the value is not cached, it will be created using the factory delegate.
  V get(K key) {
    // Check cache first
    if (key in _cache) {
      return _cache[key];
    }

    // Create and cache
    if (key in _factories) {
      auto value = _factories[key]();
      _cache[key] = value;
      return value;
    }

    throw new Exception("Item not found in lazy registry: " ~ key.to!string);
  }

  /// Returns true if the registry contains the specified key either in the cache or in the factories.
  bool has(K key) {
    return (key in _cache) !is null || (key in _factories) !is null;
  }

  /// Returns true if the value associated with the specified key is cached
  bool isCached(K key) {
    return (key in _cache) !is null;
  }

  /// Unregisters the specified key from both the cache and the factories.
  IRegistry!(K, V) unregister(K key) {
    _cache.remove(key);
    _factories.remove(key);
    return this;
  }

  /// Clears both the cache and the factories.
  IRegistry!(K, V) clear() {
    _cache = null;
    _factories = null;
    return this;
  }

  /// Clears only the cache, leaving the factories intact.
  void clearCache() {
    _cache = null;
  }

  /// Returns an array of all keys, including both cached and factory keys
  K[] keys() {
    auto allKeys = _cache.keys ~ _factories.keys;
    return allKeys.sort.uniq.array;
  }

  /// Returns an array of all cached values
  V[] values() {
    return _cache.values;
  }

  size_t count() {
    return keys().length;
  }

  /// Returns true if the registry is empty
  bool isEmpty() {
    return _cache.length == 0 && _factories.length == 0;
  }

  /// Returns true if the registry contains the specified key
  bool containsKey(K key) {
    return (key in _cache) !is null || (key in _factories) !is null;
  }
  
  /// Returns true if the registry contains the specified value
  bool containsValue(V value) {
    return false; // TODO: _cache.values.any!(v => v == value);
  }

  /// Returns the value associated with the specified key, or the default value if the key does not exist
  V getOrDefault(K key, V defaultValue) {
    if (key in _cache) {
      return _cache[key];
    }
    if (key in _factories) {
      auto value = _factories[key]();
      _cache[key] = value;
      return value;
    }
    return defaultValue;
  }
  
  /// Returns the value associated with the specified key, or throws an exception if the key does not exist
  V getOrThrow(K key) {
    if (key in _cache) {
      return _cache[key];
    }
    if (key in _factories) {
      auto value = _factories[key]();
      _cache[key] = value;
      return value;
    }
    throw new Exception("Item not found in lazy registry: " ~ key.to!string);
  }
  
}
///
unittest {
  mixin(ShowTest!"Testing Lazy Registry class...");

  // Test lazy registry
  int factoryCallCount = 0;
  
  class Resource {
    this() { factoryCallCount++; }
  }
  
  auto registry = new CachedRegistry!(string, Resource);
  registry.register("resource", () => new Resource());

  /// The resource has not been created yet, so the factory should not have been called
  assert(factoryCallCount == 0); // Not created yet
  assert(!registry.isCached("resource"));
  
  /// Accessing the resource for the first time should trigger the factory call
  auto res1 = registry.get("resource");
  assert(factoryCallCount == 1); // Created on first access
  assert(registry.isCached("resource"));
  
  /// Accessing the resource again should not trigger the factory call
  auto res2 = registry.get("resource");
  assert(factoryCallCount == 1); // Not created again (cached)
  assert(res1 is res2);
  
  // Test clear cache
  registry.clearCache();
  assert(!registry.isCached("resource"));
  auto res3 = registry.get("resource");
  assert(factoryCallCount == 2); // Created again after cache cleared
  assert(res3 !is res1);

  // Test unregister
  registry.unregister("resource");
  assert(!registry.isCached("resource"));
  assert(!registry.containsKey("resource"));

  // Test clear all
  registry.register("resource", () => new Resource());
  assert(registry.containsKey("resource"));
  registry.clear();
  assert(!registry.containsKey("resource"));
  assert(!registry.isCached("resource"));
}