/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.service.domain.entities.tenant;

import uim.service;
import uim.jsons.ld.builder;

mixin(ShowModule!());

@safe:
/// Represents a tenant in the system, which is an organizational unit that can have multiple users and resources.
struct Tenant {
  TenantId id;
  string name;
  string subdomain;
  SsoProtocol defaultSsoProtocol = SsoProtocol.oidc;
  AuthMethod[] allowedAuthMethods;
  bool mfaEnforced;
  string[] trustedIdpIds;

  mixin EntityMixin;

  Json toJson() const {
    return Json.emptyObject
      .set("id", id)
      .set("name", name)
      .set("subdomain", subdomain)
      .set("defaultSsoProtocol", defaultSsoProtocol.to!string)
      .set("allowedAuthMethods", allowedAuthMethods.map!(a => a.to!string)
          .array.toJson)
      .set("mfaEnforced", mfaEnforced)
      .set("trustedIdpIds", trustedIdpIds.toJson)
      .set("createdAt", createdAt)
      .set("createdBy", createdBy)
      .set("updatedAt", updatedAt)
      .set("updatedBy", updatedBy);
  }

  static Tenant fromJson(Json json) {
    Tenant tenant = Tenant();
    tenant.id = TenantId(json.getString("id"));
    tenant.name = json.getString("name");
    tenant.subdomain = json.getString("subdomain");
    tenant.defaultSsoProtocol = json.getString("defaultSsoProtocol").toSsoProtocol;
    tenant.allowedAuthMethods = json.getArray("allowedAuthMethods").map!(a => a.getString.toAuthMethod).array;
    tenant.mfaEnforced = json.getBoolean("mfaEnforced");
    tenant.trustedIdpIds = json.getArray("trustedIdpIds").map!(a => a.getString).array;
    tenant.createdAt = SysTime.fromISOExtString(json.getString("createdAt"));
    tenant.createdBy = UserId(json.getString("createdBy"));
    tenant.updatedAt = SysTime.fromISOExtString(json.getString("updatedAt"));
    tenant.updatedBy = UserId(json.getString("updatedBy"));
    return tenant;
  }
}
///
unittest {
  import uim.service.ports.repositories.tenant;
  import uim.service.domain.entities.tenant;

  Tenant tenant = Tenant();
  tenant.id = TenantId("tenant-123");
  tenant.name = "Example Tenant";
  tenant.subdomain = "example";
  tenant.defaultSsoProtocol = SsoProtocol.saml;
  tenant.allowedAuthMethods = [AuthMethod.spnego, AuthMethod.form];
  tenant.mfaEnforced = true;
  tenant.trustedIdpIds = ["idp-1", "idp-2"];
  tenant.createdAt = currentTime;
  tenant.createdBy = UserId("user-123");
  tenant.updatedAt = currentTime;
  tenant.updatedBy = UserId("user-123");

  Json json = tenant.toJson();
  assert(json["id"] == "tenant-123".toJson);
  assert(json["name"] == "Example Tenant".toJson);
  assert(json["subdomain"] == "example".toJson);
  assert(json["defaultSsoProtocol"] == "saml".toJson);
  assert(json["allowedAuthMethods"].toArray[0] == "spnego".toJson);
  assert(json["allowedAuthMethods"].toArray[1] == "form".toJson);
  assert(json["mfaEnforced"] == true.toJson);
  assert(json["trustedIdpIds"].toArray[0] == "idp-1".toJson);
  assert(json["trustedIdpIds"].toArray[1] == "idp-2".toJson);

  // writeln("tenant.createdAt: ", tenant.createdAt, " (ISO: ", tenant.createdAt.toUTC.toISOExtString, ")", json["createdAt"]);
  // writeln("tenant.updatedAt: ", tenant.updatedAt, " (ISO: ", tenant.updatedAt.toUTC.toISOExtString, ")", json["updatedAt"]);
  assert(json["createdAt"] == tenant.createdAt.toJson);
  assert(json["createdBy"] == tenant.createdBy.toJson);
  assert(json["updatedAt"] == tenant.updatedAt.toJson);
  assert(json["updatedBy"] == tenant.updatedBy.toJson);

  Tenant tenantFromJson = Tenant.fromJson(json);
  assert(tenantFromJson.id == tenant.id);
  assert(tenantFromJson.name == tenant.name);
  assert(tenantFromJson.subdomain == tenant.subdomain);
  assert(tenantFromJson.defaultSsoProtocol == tenant.defaultSsoProtocol);
  assert(tenantFromJson.allowedAuthMethods == tenant.allowedAuthMethods);
  assert(tenantFromJson.mfaEnforced == tenant.mfaEnforced);
  assert(tenantFromJson.trustedIdpIds == tenant.trustedIdpIds);
  assert(tenantFromJson.createdAt == tenant.createdAt);
  assert(tenantFromJson.createdBy == tenant.createdBy);
  assert(tenantFromJson.updatedAt == tenant.updatedAt);
  assert(tenantFromJson.updatedBy == tenant.updatedBy);
}
