# AURA SOM U1, stripped MicroBlaze system. MIG owns DDR3.
set_property PACKAGE_PIN N11 [get_ports {sys_clk}]
set_property IOSTANDARD LVCMOS33 [get_ports {sys_clk}]
create_clock -period 10.000 -name sys_clk [get_ports {sys_clk}]

# Active-low SYS_nRST on 1.8 V bank 34.
set_property PACKAGE_PIN T2 [get_ports {reset}]
set_property IOSTANDARD LVCMOS18 [get_ports {reset}]

# UART_3V3_0 to FT2232 channel B and GPIO_1 to Q703.
set_property PACKAGE_PIN R7 [get_ports {UART_0_rxd}]
set_property IOSTANDARD LVCMOS33 [get_ports {UART_0_rxd}]
set_property PACKAGE_PIN R6 [get_ports {UART_0_txd}]
set_property IOSTANDARD LVCMOS33 [get_ports {UART_0_txd}]
set_property PACKAGE_PIN K13 [get_ports {GPIO_0_tri_io[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {GPIO_0_tri_io[0]}]

# U2 W25Q256JVEIQ in single-bit SPI mode. AXI Quad SPI drives CCLK
# internally via STARTUPE2 (E8). IO2 and IO3 have board pull-ups.
set_property PACKAGE_PIN J13 [get_ports {SPI_0_0_io0_io}]
set_property IOSTANDARD LVCMOS33 [get_ports {SPI_0_0_io0_io}]
set_property PACKAGE_PIN J14 [get_ports {SPI_0_0_io1_io}]
set_property IOSTANDARD LVCMOS33 [get_ports {SPI_0_0_io1_io}]
set_property PACKAGE_PIN L12 [get_ports {SPI_0_0_ss_io[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {SPI_0_0_ss_io[0]}]
