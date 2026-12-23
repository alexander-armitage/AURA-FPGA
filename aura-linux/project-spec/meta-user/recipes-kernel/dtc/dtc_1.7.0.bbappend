# DTC 1.7 expects pre-C23 memchr semantics. GCC 15 defaults to GNU C23.
EXTRA_OEMESON:append:class-native = " -Dc_std=gnu17"
