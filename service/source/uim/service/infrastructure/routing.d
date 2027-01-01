// SPDX-License-Identifier: Apache-2.0
// Adapted from UIMSolutions/uim-infrastructure load-balancing (Ozan Nurettin Süel).
module uim.service.infrastructure.routing;

import core.atomic : atomicFetchAdd;

/// Keep one cursor per pool. Supply a stable health snapshot for the duration
/// of the call and use the returned index only with that same snapshot.
/// Equal weight, best effort across counter wrap or pool changes.
final class HealthyRoundRobin {
    private shared size_t cursor;

    /// Returns healthy.length when there is no eligible backend.
    size_t selectIndex(scope const(bool)[] healthy) @safe nothrow @nogc {
        size_t count;
        foreach (up; healthy)
            count += up;
        if (!count)
            return healthy.length;

        auto ordinal = atomicFetchAdd(cursor, size_t(1)) % count;
        foreach (i, up; healthy) {
            if (!up)
                continue;
            if (ordinal == 0)
                return i;
            --ordinal;
        }
        return healthy.length;
    }
}

@safe unittest {
    auto pool = new HealthyRoundRobin;
    assert(pool.selectIndex(null) == 0);
    immutable bool[] flags = [false, true, false, true];
    assert(pool.selectIndex(flags) == 1);
    assert(pool.selectIndex([false, false]) == 2);
    assert(pool.selectIndex(flags) == 3);
    assert(pool.selectIndex(flags) == 1);
    assert(pool.selectIndex([true]) == 0);
    pool.cursor = size_t.max;
    assert(pool.selectIndex(flags) == 3);
    assert(pool.selectIndex(flags) == 1);
}
