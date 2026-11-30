/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file.
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.i18n.enumerations.uploader;

import uim.i18n;

import std.conv : to;
import std.string : format;

import vibe.core.file : getFileInfo, readFile;

mixin(ShowModule!());

@safe:

/// Why an upload was rejected
enum I18nUploadProblem {
  /// The content or the locale is invalid
  invalid,
  /// The file is larger than allowed
  tooLarge,
  /// The file is no supported language file
  unsupported
}
