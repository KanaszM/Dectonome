extends Node # Autoload #1: Hub

#region Constants (Input)
const INPUT_MOVE_LEFT: String = &"move_left"
const INPUT_MOVE_RIGHT: String = &"move_right"
const INPUT_MOVE_UP: String = &"move_up"
const INPUT_MOVE_DOWN: String = &"move_down"
const INPUT_MOVE_WALK: String = &"move_walk"
const INPUT_MOVE_RUN: String = &"move_run"
const INPUT_MOVE_JUMP: String = &"move_jump"

const INPUT_CURSOR_MOVE_LEFT: String = &"cursor_move_left"
const INPUT_CURSOR_MOVE_RIGHT: String = &"cursor_move_right"
const INPUT_CURSOR_MOVE_UP: String = &"cursor_move_up"
const INPUT_CURSOR_MOVE_DOWN: String = &"cursor_move_down"

const INPUT_RELEASE_MOUSE: String = &"release_mouse"
#endregion

#region Public References
var main: Main
var profile: Profile

var map_preset_container: Node3D
var player_controller_container: Node3D

var world_3d: World3D
var direct_space_state: PhysicsDirectSpaceState3D
#endregion
