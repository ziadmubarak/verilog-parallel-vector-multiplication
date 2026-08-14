## -----------------------------------------------------------------------
## Constraints file for Nexys A7 / Nexys 4 DDR
## ELE205 CW2 - INT8 Dot Product Engine (P=8)
## -----------------------------------------------------------------------

## Clock - 100 MHz on-board oscillator
set_property -dict { PACKAGE_PIN E3  IOSTANDARD LVCMOS33 } [get_ports clk]
create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports clk]

## Reset - centre push button (BTNC). NOTE: button is active-high on the
## board, but our design uses active-low rst. We invert in the XDC by
## using BTND (down button) for an active-high "press to reset" feel.
## Easiest approach: wire to BTNC and you'll need to PRESS-AND-HOLD it
## to start the design (releases active-low). For convenience, we use
## switch SW15 instead so you can hold it high.
set_property -dict { PACKAGE_PIN R17 IOSTANDARD LVCMOS33 } [get_ports rst]
## ^ R17 is SW15. Flip SW15 UP to allow the design to run (rst = 1).
##   Flip SW15 DOWN to reset (rst = 0).

## Start - centre push button BTNC. Press to start a dot product.
set_property -dict { PACKAGE_PIN N17 IOSTANDARD LVCMOS33 } [get_ports start]

## Display select - SW0 (low/high result bits selector)
set_property -dict { PACKAGE_PIN J15 IOSTANDARD LVCMOS33 } [get_ports sw]

## LEDs - 16 board LEDs
set_property -dict { PACKAGE_PIN H17 IOSTANDARD LVCMOS33 } [get_ports {led[0]}]
set_property -dict { PACKAGE_PIN K15 IOSTANDARD LVCMOS33 } [get_ports {led[1]}]
set_property -dict { PACKAGE_PIN J13 IOSTANDARD LVCMOS33 } [get_ports {led[2]}]
set_property -dict { PACKAGE_PIN N14 IOSTANDARD LVCMOS33 } [get_ports {led[3]}]
set_property -dict { PACKAGE_PIN R18 IOSTANDARD LVCMOS33 } [get_ports {led[4]}]
set_property -dict { PACKAGE_PIN V17 IOSTANDARD LVCMOS33 } [get_ports {led[5]}]
set_property -dict { PACKAGE_PIN U17 IOSTANDARD LVCMOS33 } [get_ports {led[6]}]
set_property -dict { PACKAGE_PIN U16 IOSTANDARD LVCMOS33 } [get_ports {led[7]}]
set_property -dict { PACKAGE_PIN V16 IOSTANDARD LVCMOS33 } [get_ports {led[8]}]
set_property -dict { PACKAGE_PIN T15 IOSTANDARD LVCMOS33 } [get_ports {led[9]}]
set_property -dict { PACKAGE_PIN U14 IOSTANDARD LVCMOS33 } [get_ports {led[10]}]
set_property -dict { PACKAGE_PIN T16 IOSTANDARD LVCMOS33 } [get_ports {led[11]}]
set_property -dict { PACKAGE_PIN V15 IOSTANDARD LVCMOS33 } [get_ports {led[12]}]
set_property -dict { PACKAGE_PIN V14 IOSTANDARD LVCMOS33 } [get_ports {led[13]}]
set_property -dict { PACKAGE_PIN V12 IOSTANDARD LVCMOS33 } [get_ports {led[14]}]
set_property -dict { PACKAGE_PIN V11 IOSTANDARD LVCMOS33 } [get_ports {led[15]}]

## Done signal - drive it to LED16 (the auxiliary LED) so we can see when
## computation is finished. Skip if you don't want it.
## (commented out to keep things simple; uncomment if you want a "done" indicator)
# set_property -dict { PACKAGE_PIN V10 IOSTANDARD LVCMOS33 } [get_ports done]