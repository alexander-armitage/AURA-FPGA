# 100 MHz system clock input
set_property PACKAGE_PIN N11 [get_ports {CLK}]
set_property IOSTANDARD LVCMOS33 [get_ports {CLK}]
create_clock -period 10.000 -name CLK [get_ports {CLK}]

# LED outputs (IO_1, IO_2)
set_property PACKAGE_PIN K13 [get_ports {LED[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {LED[0]}]

set_property PACKAGE_PIN L13 [get_ports {LED[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {LED[1]}]

# nRESET
set_property PACKAGE_PIN T2 [get_ports {nRESET}]
set_property IOSTANDARD LVCMOS18 [get_ports {nRESET}]

# Set SPI to QSPI for flash chip
set_property CONFIG_MODE SPIx4 [current_design]
set_property BITSTREAM.CONFIG.SPI_BUSWIDTH 4 [current_design]
set_property BITSTREAM.CONFIG.SPI_32BIT_ADDR YES [current_design]
