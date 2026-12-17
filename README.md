# Borrowed Acres

A small 2D farm game about neighbors sharing tools. Bring a starter tray to Alba,
borrow the co-op's three-tile-wide tractor rig, and fill the market order from
two bands of the cooperative field. The rig can work three rows at once but
cannot fit through the narrow garden path.

## Play

Import this folder's `project.godot` in Godot 4.6.3 and press F6 with the main
scene open, or press F5 to run the project. This prototype uses the Compatibility renderer.

- **Arrows / WASD:** walk or drive.
- **E:** interact beside the garden (G), Alba (A), or dispatch shed (D).
- **Space:** raise or lower the tractor implement.
- **R:** restart.

Deliver the tray, then borrow the rig at D. Use the three-wide gate.
Lower the implement and drive horizontally along the two gold guide lanes.
Seed all 14 swaths, then drive both lanes again to harvest. There is no growth
timer in this prototype. Return to D and press E with the loaded trailer.

To run the shipped smoke test: `godot --headless --script res://tools/smoke.gd`.
Serve a Web export over local HTTP rather than opening it as file://.
Original gameplay, text and procedural drawing; no external game art or audio.
Godot engine notices are in GODOT_NOTICES.txt. Only export setup and engine notices
were reused from the previous prototype.
