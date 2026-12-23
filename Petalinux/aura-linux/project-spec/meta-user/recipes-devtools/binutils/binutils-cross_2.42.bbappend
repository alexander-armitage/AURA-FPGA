FILESEXTRAPATHS:prepend := "${THISDIR}/files:"
SRC_URI:append:pn-binutils-cross-microblazeel = " file://microblaze-types.patch"
