/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.oop.registries.interfaces.registry;

import uim.oop;

mixin(ShowModule!());

@safe:
/// Generic registry interface for key-value storage
interface IRegistry(K, V) {
  /// Registers a key-value pair in the registry
  IRegistry!(K, V) register(K key, V value);

  /// Retrieves the value associated with the specified key
  V get(K key);

  /// Checks if the registry contains the specified key
  bool has(K key);

  /// Unregisters the value associated with the specified key
  IRegistry!(K, V) unregister(K key);

  /// Clears all key-value pairs from the registry
  IRegistry!(K, V) clear();

  /// Returns an array of all keys in the registry
  K[] keys();

  /// Returns an array of all values in the registry  
  V[] values();

  /// Returns the number of key-value pairs in the registry as a size_t value
  size_t count();

  /// Returns true if the registry is empty
  bool isEmpty();

  /// Returns true if the registry contains the specified key
  bool containsKey(K key);

  /// Returns true if the registry contains the specified value
  bool containsValue(V value);

  /// Returns the value associated with the specified key, or null if the key does not exist
  V getOrDefault(K key, V defaultValue);

  /// Returns the value associated with the specified key, or throws an exception if the key does not exist
  V getOrThrow(K key);

}
