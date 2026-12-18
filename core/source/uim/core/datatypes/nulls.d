/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.core.datatypes.nulls;

import uim.core;
import foundationNull = uim.foundation.core.datatypes.nulls;

mixin(ShowModule!());

@safe:
/**
  * Returns the null value for the given type T.
  *
  * Params:
  *   T = The type to get the null value for.
  *
  * Returns:
  *   The null value for the given type T.
  */
auto Null(T)() {
  mixin(ShowFunction!());

  return T.init;
}

// #region bool
auto Null(T : bool)() {
  mixin(ShowFunction!());

  return foundationNull.Null!bool();
}
/// 
unittest {
  mixin(ShowTest!"Testing Null for bool");

  assert(Null!bool == false);
  assert(Null!bool != true);
}
// #endregion bool

// #region integers
auto Null(T : ubyte)() {
  mixin(ShowFunction!());

  return foundationNull.Null!int();
}

auto Null(T : ushort)() {
  mixin(ShowFunction!());
  
  return foundationNull.Null!int();
}

auto Null(T : uint)() {
  mixin(ShowFunction!());

  return foundationNull.Null!int();
}

auto Null(T : ulong)() {
  mixin(ShowFunction!());
  
  return foundationNull.Null!int();
}

auto Null(T : byte)() {
  mixin(ShowFunction!());

  return foundationNull.Null!int();
}

auto Null(T : short)() {
  mixin(ShowFunction!());

  return foundationNull.Null!int();
}

auto Null(T : int)() {
  mixin(ShowFunction!());

  return foundationNull.Null!int();
}

auto Null(T : long)() {
  mixin(ShowFunction!());

  return foundationNull.Null!int();
}

unittest {
  assert(Null!int == 0);
  assert(Null!int != 1);

  assert(Null!long == 0);
  assert(Null!long != 1);
}
// #region integers

auto Null(T : Object)() {
  mixin(ShowFunction!());
  
  return null;
}

// #region floating
T Null(T : float)() {
  mixin(ShowFunction!());

  return foundationNull.Null!float();
}

T Null(T : double)() {
  mixin(ShowFunction!());

  return foundationNull.Null!double();
}

T Null(T : real)() {
  mixin(ShowFunction!());

  return foundationNull.Null!real();
}
// #endregion floating

// #region string
T Null(T : string)() {
  return null;
}
// #endregion string

T Null(T : UUID)() {
  return foundationNull.Null!UUID();
}

T Null(T : Json)() if (is(T == Json)) {
  return Json(null);
}

// #region Object
/**
  * Returns null for Object types.
  *
  * Params:
  *   T = The Object type to get null for.
  *
  * Returns:
  *   null
  */
T Null(T : Object)() {
  return null;
}

// #endregion Object

T Null(T)() if (isArray!T) {
  return null;
}

// Regression tests: legacy integer return type and floating zero semantics.
@safe unittest {
  import legacy = uim.core.datatypes.nulls;
  static assert(is(typeof(legacy.Null!ubyte()) == int));
  static assert(is(typeof(legacy.Null!long()) == int));
  static assert(is(typeof(legacy.Null!float()) == float));
  static assert(is(typeof(legacy.Null!double()) == double));
  static assert(is(typeof(legacy.Null!real()) == real));
  assert(legacy.Null!ubyte() == 0);
  assert(legacy.Null!long() == 0);
  assert(legacy.Null!float() == 0);
  assert(legacy.Null!double() == 0);
  assert(legacy.Null!real() == 0);
  assert(legacy.Null!bool() == false);
  assert(legacy.Null!UUID() == UUID.init);
  assert(legacy.Null!Json() == Json(null));
}

// Returning a scalar default must never be treated as evidence of assignment.
@safe unittest {
  import uim.foundation.core.datatypes.identifiers.typed : IntId, StringId;
  alias RecordId = IntId!"Record";
  alias MaterialId = StringId!"Material";
  assert(!Null!RecordId().isAssigned);
  assert(!Null!MaterialId().isAssigned);
  assert(RecordId.fromValue(0).isAssigned);
}

