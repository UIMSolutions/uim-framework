module uim.core.constants.sort;

// Source compatibility facade; canonical enum identity lives in Foundation.
public import uim.foundation.core.constants.sort :
    SORTORDERS, NOSORT, ASCENDING, ASC, DESCENDING, DESC;

@safe unittest {
    import canonical = uim.foundation.core.constants.sort;
    static assert(is(SORTORDERS == canonical.SORTORDERS));
    static assert(cast(int) SORTORDERS.NONE == 0);
    static assert(cast(int) SORTORDERS.ASCENDING == 1);
    static assert(cast(int) SORTORDERS.DESCENDING == 2);
    assert(NOSORT == SORTORDERS.NONE);
    assert(ASC == ASCENDING && ASC == SORTORDERS.ASCENDING);
    assert(DESC == DESCENDING && DESC == SORTORDERS.DESCENDING);
}
