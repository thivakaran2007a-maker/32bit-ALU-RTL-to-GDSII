source scripts/floorplan.tcl
make_tracks
place_pins -hor_layers metal5 -ver_layers metal6
source scripts/pdn.tcl
