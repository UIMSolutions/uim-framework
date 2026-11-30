/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file.
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.service.domain.entities.user;

import uim.service;

mixin(ShowModule!());

@safe:
struct User {
    mixin TenantEntity!UserId;

    string userName; // Unique login name
    string email;
    string displayName;
    string firstName;
    string lastName;
}
