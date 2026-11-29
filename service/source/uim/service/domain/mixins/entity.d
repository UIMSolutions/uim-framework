module uim.service.domain.mixins.entity;

import uim.service;

mixin template EntityMixin() {
    SysTime createdAt;
    UserId createdBy;

    SysTime updatedAt;
    UserId updatedBy;
}