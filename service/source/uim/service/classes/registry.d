/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.service.classes.registry;

import uim.errors;
import uim.service.interfaces.service;

mixin(ShowModule!());

@safe:

// Registry for Services
class ServiceRegistry : SingletonRegistry!(string, IService) {
  this() {
    super();
  }
}
auto serviceRegistry() {
  return ServiceRegistry.instance();
}
///
unittest {
  assert(serviceRegistry() !is null);

  class TestService : IService {
    this() {
    }

    override void start() {
    }

    override void stop() {
    }
  }

  serviceRegistry().register("service1", new TestService());
  assert(serviceRegistry().has("service1"));

  serviceRegistry().register("service2", new TestService());
  assert(serviceRegistry().has("service2"));

  assert(!serviceRegistry().isEmpty);
  assert(serviceRegistry().count == 2);

  serviceRegistry().unregister("service1");
  assert(!serviceRegistry().has("service1"));
  assert(serviceRegistry().count == 1);
}
