/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file.
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.i18n.entities.message;

import uim.i18n;

import std.algorithm.iteration : filter;
import std.array : array;

mixin(ShowModule!());

@safe:

/// A translatable text
struct I18nMessage {
  /// The identifier, which in gettext files is the source text
  string key;
  /// Separates equal keys with different meanings, like msgctxt in gettext. Empty for most messages.
  string context;
  /// The source text of the plural (msgid_plural), if the file has one
  string pluralKey;
  /// The translation. Plural messages have one entry for each plural form.
  string[] forms;

  /// The translation, or the first form of a plural message
  string text() const {
    return forms.length > 0 ? forms[0] : null;
  }
}
