/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file.
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.i18n.enumerations.mergemode;

import uim.i18n;

import std.algorithm.iteration : filter;
import std.array : array;

mixin(ShowModule!());

@safe:

/// How the messages of a catalog are combined with the messages that already exist
enum I18nMergeMode {
  /// New messages are added, and replace existing messages with the same key
  overwrite,
  /// New messages are added, existing messages stay
  keepExisting,
  /// All existing messages are dropped first
  replace
}
