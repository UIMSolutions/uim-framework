/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file.
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.service.domain.mixins.entity;

import uim.service;

mixin template EntityMixin(Tid) {
    Tid id;
    SysTime createdAt;
    UserId createdBy;

    SysTime updatedAt;
    UserId updatedBy;

    Json entityToJson() const {
        return entityToJson(Json.emptyObject)
            .set("id", id.value);
    }

    Json entityToJson(Json json) const {
        if (!json.isObject) {
            throw new JSONException("Expected JSON object for TenantEntity");
        }

        json["id"] = id.value.toJson;
        json["createdAt"] = createdAt.toJson;
        json["createdBy"] = createdBy.toJson;
        json["updatedAt"] = updatedAt.toJson;
        json["updatedBy"] = updatedBy.toJson;
        return json;
    }
}

auto entityFromJson(T)(T entity, Json json) {
    entity.id = json.getString("id");
    entity.createdAt = SysTime.fromISOExtString(json.getString("createdAt"));
    entity.createdBy = UserId(json.getString("createdBy"));
    entity.updatedAt = SysTime.fromISOExtString(json.getString("updatedAt"));
    entity.updatedBy = UserId(json.getString("updatedBy"));
    return entity;
}
