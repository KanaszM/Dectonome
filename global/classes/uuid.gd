class_name UUID extends RefCounted

#region Constants
const FORMAT: String = "%02x%02x%02x%02x-%02x%02x-%02x%02x-%02x%02x-%02x%02x%02x%02x%02x%02x"
#endregion

#region Private Variables
var _b: PackedByteArray
#endregion

#region Public Methods
func get_byte_array() -> PackedByteArray:
	return _b.duplicate()


func get_dict(big_endian: bool = true) -> Dictionary[int, int]:
	if big_endian:
		return {
			0: (_b[0] << 24) + (_b[1] << 16) + (_b[2] << 8) + _b[3],
			1: (_b[4] << 8) + _b[5],
			2: (_b[6] << 8) + _b[7],
			3: (_b[8] << 8) + _b[9],
			4: (
				(_b[10] << 40)
				+ (_b[11] << 32)
				+ (_b[12] << 24)
				+ (_b[13] << 16)
				+ (_b[14] << 8)
				+ _b[15]
				)
			}
	
	return {
		0: (_b[1] << 8) + (_b[2] << 16) + (_b[3] << 24),
		1: _b[4] + (_b[5] << 8),
		2: _b[6] + (_b[7] << 8),
		3: _b[8] + (_b[9] << 8),
		4: (
			_b[10]
			+ (_b[11] << 8)
			+ (_b[12] << 16)
			+ (_b[13] << 24)
			+ (_b[14] << 32)
			+ (_b[15] << 40)
			)
		}


func is_equal(uuid: UUID) -> bool:
	return _b == uuid._b
#endregion

#region Static Methods
static func get_binary(mask: int = 0b11111111) -> PackedByteArray:
	randomize()
	
	return PackedByteArray([
		randi() & mask,
		randi() & mask,
		randi() & mask,
		randi() & mask,
		randi() & mask,
		randi() & mask,
		((randi() & mask) & 0x0f) | 0x40,
		randi() & mask,
		((randi() & mask) & 0x3f) | 0x80,
		randi() & mask,
		randi() & mask,
		randi() & mask,
		randi() & mask,
		randi() & mask,
		randi() & mask,
		randi() & mask,
		])


static func get_formatted(custom_bytes: PackedByteArray = PackedByteArray([])) -> String:
	var b: PackedByteArray = get_binary() if custom_bytes.is_empty() else custom_bytes
	
	return FORMAT % [
		b[0],
		b[1],
		b[2],
		b[3],
		b[4],
		b[5],
		b[6],
		b[7],
		b[8],
		b[9],
		b[10],
		b[11],
		b[12],
		b[13],
		b[14],
		b[15],
		]
#endregion

#region Private Methods
func _init() -> void:
	_b = UUID.get_binary()


func _to_string() -> String:
	return UUID.get_formatted(_b)
#endregion
