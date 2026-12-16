Start every reply with [AGENTS-OK]

# Godot GDScript Coding Conventions

Follow these conventions for all Godot GDScript code unless explicitly instructed otherwise.

## Git Operations

- Never commit or push anything. All Git operations will be handled manually by the user.

## File Structure

Use `#region` / `#endregion` sections in the following order:

```gdscript
#region Enums
#endregion

#region Constants
#endregion

#region Signals
#endregion

#region Exports
#endregion

#region Public References
#endregion

#region Public Variables
#endregion

#region Private Variables
#endregion

#region Public Methods
#endregion

#region Private Methods
#endregion

#region Public SubClasses
#endregion

#region Private SubClasses
#endregion
```

- Do not create empty `#region` / `#endregion` sections; omit a region entirely if it has no
  content.

## Typing

- Use static typing everywhere.
- Explicitly type objects, classes, variables, parameters, return values, arrays, nested arrays, dictionaries, nested dictionaries, signals, and references whenever possible.
- Declare unique node references with `:=` and `as`, e.g. `@onready var portrait := %Portrait as
  TextureRect`, instead of `@onready var portrait: TextureRect = %Portrait`.
- When a value's type is already established through `as`, do not also redeclare it explicitly;
  e.g. use `@onready var eye_material := portrait.material as ShaderMaterial` instead of
  `@onready var eye_material: ShaderMaterial = portrait.material as ShaderMaterial`.

## Naming

- Do not name a variable, parameter, or constant the same as a property already declared on the
  node's base class (e.g. a parameter named `position` on a class extending `Node3D`), since this
  shadows the inherited property. Choose a more specific name instead, e.g. `current_position`.

## Spacing

- Do not leave completely empty blank lines.
- Separator lines must preserve the indentation level of the following line.
- Leave one empty line before each `if` and `while` statement, unless it is the first line inside
  its enclosing block.
- Leave one empty line after variable declarations.
- Leave one empty line between `if`, `elif`, and `else` blocks.
- Leave two empty lines between functions and between subclasses, except leave only one empty
  line when a `#endregion` immediately follows the function or subclass.
- Leave one empty line between regions.

## Line Length

- Maximum line length: **100 characters**.

## Multiline Conditions and Arguments

When splitting conditions or argument lists across multiple lines:

- Indent wrapped lines one level deeper than the statement that opened the parenthesis.
- Align the closing parenthesis with the wrapped arguments, not with the opening statement.
- When followed by `:`, place the colon after the closing parenthesis.
- The code block inside the condition must be indented one level deeper than the `if`, `elif`, `while`, or function declaration.

Example:

```gdscript
if some_condition(
	long_argument,
	another_argument
	):
		_do_something()
```

## Multiline Collections

When splitting an array or dictionary literal across multiple lines:

- Place each entry on its own line.
- Add a trailing comma after the last entry.
- Align the closing bracket with the entries' indentation level, not with the opening statement.

Example:

```gdscript
const TEST: Array[int] = [
	1,
	2,
	3,
	]
```

## Control Flow

- Prefer early returns whenever possible.
- Avoid unnecessary nesting.
- Exit functions immediately when a failure condition is detected.

## Debugging

- Trace behavior from its trigger through synchronous calls, deferred callbacks, and per-frame
  updates before changing it.
- Compare a failing scenario with a working one to identify which state or transition differs.
- Distinguish current state from intended target state. Before copying values such as position or
  orientation, confirm they represent the behavior expected after the transition.
- Treat an initial diagnosis as a hypothesis. If feedback says the issue persists, revisit the
  reported scenario and update the diagnosis before layering on another change.

## DRY Principle

- Do not repeat logic.
- Extend an existing condition block instead of adding a duplicate `if` statement for the same condition.
- Extract reusable functionality into helper methods.
- Favor small focused functions over duplicated code.

## Magic Values

- Do not use magic numbers, strings, or `StringName`s directly in logic; extract them into named
  constants.

## Variables

- Do not explicitly initialize variables to Godot's default values unless required by the logic.

Prefer:

```gdscript
var target: Node3D
var items: Array[String]
var texts: PackedStringArray
var is_ready: bool
var value: int
```

Instead of:

```gdscript
var target: Node3D = null
var items: Array[String] = []
var texts: PackedStringArray = PackedStringArray([])
var is_ready: bool = false
var value: int = 0
```

Exception:

```gdscript
var counter: int = 0
var accumulated_time: float = 0.0
```

when the value is intentionally accumulated or incremented.

## Properties

- Define dedicated setter and getter methods instead of inline `set(value):` / `get:` blocks, and
  place them in the `#region Private Methods` region.

Example:

```gdscript
@export_range(0.0, 1.0, 0.01) var opacity: float = 1.0: set = _set_opacity

func _set_opacity(value: float) -> void:
	opacity = clampf(value, 0.0, 1.0)
	modulate.a = opacity
```

## Tweening

- Reference tweened properties with `NodePath` literals instead of plain strings, e.g.
  `^"modulate:a"` instead of `"modulate:a"`.

## Documentation

- Do not generate documentation, comments, or explanations unless explicitly requested.
- The only exception is documentation required for submodules.

## Change Summary

When modifying code:

- After each round of file edits, list every changed filename and all methods or functions
  added or changed.
- Do not include explanations or descriptions in the summary.

Example:

```text
PlayerController.gd
InventoryManager.gd
WeaponConfig.gd
```

## General Expectations

- Write production-ready code.
- Prioritize readability and maintainability.
- Favor composition and helper functions over duplicated logic.
- Preserve existing architecture and naming conventions unless explicitly instructed to refactor them.

## ShaperTech Classes

- ShaperTech-specific classes must follow the module's `ST` naming convention, include a
  `NAME` constant, define an icon, and implement `_to_string() -> String`, consistent with the
  existing ShaperTech classes.

## Clarification and Reusable Guidance

- Ask the user when a requirement is unclear and the answer could affect the implementation.
- Keep this file's instructions standardized and reusable; do not add task-specific TODOs or
  future-feature notes.

## Verification

- Do not run tests or launch Godot for verification; the user performs all checks and
  verifications.
