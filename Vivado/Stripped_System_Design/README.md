# Stripped System Design

This is the minimal MicroBlaze system used to bring up Linux on AURA. It leaves out Ethernet and SD card storage so you can boot Linux over JTAG and use the UART console.

The build generates `System.bit` for FPGA programming and `System.xsa` for PetaLinux.

[Build instructions](../README.md#build-the-stripped-system-for-linux)
