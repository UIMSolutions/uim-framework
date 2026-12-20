/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.oop.repositories.repository;

import uim.oop;
import uim.oop.repositories.query : RepositoryQuery;

mixin(ShowModule!());

@safe:

/**
  * Abstract repository base class.
  * Provides common functionality for repository implementations.
  * Concrete repositories should inherit from this and implement abstract methods.
  */
abstract class UIMRepository(K, V) : IRepository!(K, V) {
  protected K delegate(V) @safe _idExtractor;

  /**
     * Constructor.
     * Params:
     *   idExtractor = Function to extract ID from entity
     */
  this(K delegate(V) @safe idExtractor) {
    _idExtractor = idExtractor;
  }

  /**
     * Add a new entity to the repository.
     * Must be implemented by concrete repositories.
     */
  abstract void add(V entity);

  /**
     * Update an existing entity in the repository.
     * Must be implemented by concrete repositories.
     */
  abstract void update(V entity);

  /**
     * Remove an entity from the repository.
     * Must be implemented by concrete repositories.
     */
  abstract void remove(V entity);

  /**
     * Remove an entity by its ID.
     * Must be implemented by concrete repositories.
     */
  abstract bool removeById(K id);

  /**
     * Find an entity by its ID.
     * Returns: The entity or V.init if not found
     * Must be implemented by concrete repositories.
     */
  abstract V findById(K id);

  /**
     * Get all entities in the repository.
     * Must be implemented by concrete repositories.
     */
  abstract V[] findAll();

  /**
     * Check if an entity with the given ID exists.
     * Must be implemented by concrete repositories.
     */
  abstract bool exists(K id);

  /**
     * Get the total count of entities.
     * Must be implemented by concrete repositories.
     */
  abstract size_t count();

  /**
     * Clear all entities from the repository.
     * Must be implemented by concrete repositories.
     */
  abstract void clear();

  /**
     * Extract ID from an entity using the configured extractor.
     * Params:
     *   entity = The entity to extract ID from
     * Returns: The entity's ID
     */
  protected K extractId(V entity) {
    return _idExtractor(entity);
  }

  /**
     * Validate entity before add/update operations.
     * Default implementation does nothing.
     * Override in concrete repositories to add validation logic.
     * Params:
     *   entity = The entity to validate
     * Returns: true if valid, false otherwise
     */
  protected bool validateEntity(V entity) {
    return true;
  }

  /**
     * Hook called before adding an entity.
     * Default implementation does nothing.
     * Override in concrete repositories to add custom logic.
     * Params:
     *   entity = The entity about to be added
     */
  protected void beforeAdd(V entity) {
    // Default: no-op
  }

  /**
     * Hook called after adding an entity.
     * Default implementation does nothing.
     * Override in concrete repositories to add custom logic.
     * Params:
     *   entity = The entity that was added
     */
  protected void afterAdd(V entity) {
    // Default: no-op
  }

  /**
     * Hook called before updating an entity.
     * Default implementation does nothing.
     * Override in concrete repositories to add custom logic.
     * Params:
     *   entity = The entity about to be updated
     */
  protected void beforeUpdate(V entity) {
    // Default: no-op
  }

  /**
     * Hook called after updating an entity.
     * Default implementation does nothing.
     * Override in concrete repositories to add custom logic.
     * Params:
     *   entity = The entity that was updated
     */
  protected void afterUpdate(V entity) {
    // Default: no-op
  }

  /**
     * Hook called before removing an entity.
     * Default implementation does nothing.
     * Override in concrete repositories to add custom logic.
     * Params:
     *   entity = The entity about to be removed
     */
  protected void beforeRemove(V entity) {
    // Default: no-op
  }

  /**
     * Hook called after removing an entity.
     * Default implementation does nothing.
     * Override in concrete repositories to add custom logic.
     * Params:
     *   entity = The entity that was removed
     */
  protected void afterRemove(V entity) {
    // Default: no-op
  }
}

/// Abstract legacy query facade. Preserve its (V,K) type ordering, but
/// bind the actual repository to (K,V). The shared query adapter owns the
/// in-memory traversal; concrete repositories may override for pushdown.
abstract class AbstractSpecificationRepository(V, K) : UIMRepository!(K, V), ISpecificationRepository!(V, K) {
    this(K delegate(V) @safe idExtractor) { super(idExtractor); }

    V[] find(ISpecification!V spec) {
        return RepositoryQuery!(K, V)(this).find(spec);
    }

    /// Legacy first-match sentinel; prefer tryFindOne for value entities.
    V findOne(ISpecification!V spec) {
        V value;
        tryFindOne(spec, value);
        return value;
    }

    bool tryFindOne(ISpecification!V spec, out V value) {
        return RepositoryQuery!(K, V)(this).tryFindOne(spec, value);
    }

    abstract override size_t count();
    size_t count(ISpecification!V spec) {
        return RepositoryQuery!(K, V)(this).count(spec);
    }
}
