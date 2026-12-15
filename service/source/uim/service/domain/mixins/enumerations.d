module uim.service.domain.mixins.enumerations;

import uim.service;

mixin(ShowModule!());

@safe:

string EnumSwitch(string enumType, string defaultvalue, bool ignoreCase = true) {
    return "import uim.core.enumerations.foundationcompat : parseLegacyEnumName; return parseLegacyEnumName!("
        ~ enumType ~ ")(value, " ~ enumType ~ "." ~ defaultvalue
        ~ ", " ~ (ignoreCase ? "true" : "false") ~ ");";
}
///
unittest {
    enum TestEnum {
        one,
        two,
        three
    }

    // Example usage of EnumSwitch mixin
    {
        TestEnum toTestEnum(string value) {
            mixin(EnumSwitch("TestEnum", "one"));
        }

        assert(toTestEnum("two") == TestEnum.two);
        assert(toTestEnum("TWO") == TestEnum.two);
        assert(toTestEnum("FOUR") == TestEnum.one);
    }

    // Case-sensitive example
    {
        TestEnum toTestEnum(string value) {
            mixin(EnumSwitch("TestEnum", "one", false));
        }

        assert(toTestEnum("two") == TestEnum.two);
        assert(toTestEnum("TWO") == TestEnum.one);
        assert(toTestEnum("FOUR") == TestEnum.one);
    }
}

@safe unittest {
    enum Status : string { pending = "P", ready = "R", version_ = "V" }
    Status parse(string value) {
        mixin(EnumSwitch("Status", "pending"));
    }
    assert(parse("READY") == Status.ready);
    assert(parse(" ready ") == Status.pending);
    assert(parse("R") == Status.pending);
    assert(parse("version_") == Status.version_);
    assert(parse("version") == Status.pending);
}
