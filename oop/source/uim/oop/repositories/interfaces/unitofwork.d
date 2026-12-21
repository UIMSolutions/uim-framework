module uim.oop.repositories.interfaces.unitofwork;


import uim.oop;

mixin(ShowModule!());

@safe:



/**
 * Unit of Work interface for applying/discarding staged operations.
 * Atomic storage commit/rollback requires an implementation with an explicit
 * transaction guarantee; this interface alone does not provide one.
 */
interface IUnitOfWork {
  /**
     * Commit all pending changes.
     */
  void commit();

  /**
     * Discard pending changes or roll back a real transaction if supported.
     * See the concrete implementation's guarantees.
     */
  void rollback();

  /**
     * Check if there are pending changes.
     */
  bool hasChanges();
}
