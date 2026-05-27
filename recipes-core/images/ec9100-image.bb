SUMMARY = "Minimal image for Embest SBC-EC9100"
require recipes-core/images/core-image-minimal.bb
IMAGE_FEATURES += "ssh-server-openssh"
EXTRA_IMAGE_FEATURES += "debug-tweaks"
IMAGE_INSTALL:append = " tree"
