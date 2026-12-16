class_name ResourcesFoliage extends RefCounted

#region Constants
const TXT_1: CompressedTexture2D = preload("res://resources/textures/foliage/txt_foliage_1.png")
const TXT_2: CompressedTexture2D = preload("res://resources/textures/foliage/txt_foliage_2.png")
const TXT_3: CompressedTexture2D = preload("res://resources/textures/foliage/txt_foliage_3.png")
const TXT_4: CompressedTexture2D = preload("res://resources/textures/foliage/txt_foliage_4.png")
const TXT_5: CompressedTexture2D = preload("res://resources/textures/foliage/txt_foliage_5.png")
const TXT_6: CompressedTexture2D = preload("res://resources/textures/foliage/txt_foliage_6.png")
const TXT_7: CompressedTexture2D = preload("res://resources/textures/foliage/txt_foliage_7.png")
const TXT_8: CompressedTexture2D = preload("res://resources/textures/foliage/txt_foliage_8.png")
const TXT_9: CompressedTexture2D = preload("res://resources/textures/foliage/txt_foliage_9.png")
const TXT_10: CompressedTexture2D = preload("res://resources/textures/foliage/txt_foliage_10.png")
const TXT_11: CompressedTexture2D = preload("res://resources/textures/foliage/txt_foliage_11.png")
const TXT_12: CompressedTexture2D = preload("res://resources/textures/foliage/txt_foliage_12.png")
const TXT_13: CompressedTexture2D = preload("res://resources/textures/foliage/txt_foliage_13.png")
const TXT_14: CompressedTexture2D = preload("res://resources/textures/foliage/txt_foliage_14.png")
const TXT_15: CompressedTexture2D = preload("res://resources/textures/foliage/txt_foliage_15.png")
const TXT_16: CompressedTexture2D = preload("res://resources/textures/foliage/txt_foliage_16.png")
const TXT_17: CompressedTexture2D = preload("res://resources/textures/foliage/txt_foliage_17.png")
const TXT_18: CompressedTexture2D = preload("res://resources/textures/foliage/txt_foliage_18.png")
const TXT_19: CompressedTexture2D = preload("res://resources/textures/foliage/txt_foliage_19.png")
const TXT_20: CompressedTexture2D = preload("res://resources/textures/foliage/txt_foliage_20.png")
const TXT_21: CompressedTexture2D = preload("res://resources/textures/foliage/txt_foliage_21.png")
const TXT_22: CompressedTexture2D = preload("res://resources/textures/foliage/txt_foliage_22.png")
const TXT_23: CompressedTexture2D = preload("res://resources/textures/foliage/txt_foliage_23.png")
const TXT_24: CompressedTexture2D = preload("res://resources/textures/foliage/txt_foliage_24.png")
const TXT_25: CompressedTexture2D = preload("res://resources/textures/foliage/txt_foliage_25.png")
const TXT_26: CompressedTexture2D = preload("res://resources/textures/foliage/txt_foliage_26.png")
const TXT_27: CompressedTexture2D = preload("res://resources/textures/foliage/txt_foliage_27.png")
const TXT_28: CompressedTexture2D = preload("res://resources/textures/foliage/txt_foliage_28.png")
const TXT_29: CompressedTexture2D = preload("res://resources/textures/foliage/txt_foliage_29.png")
const TXT_30: CompressedTexture2D = preload("res://resources/textures/foliage/txt_foliage_30.png")
const TXT_31: CompressedTexture2D = preload("res://resources/textures/foliage/txt_foliage_31.png")
const TXT_32: CompressedTexture2D = preload("res://resources/textures/foliage/txt_foliage_32.png")
const TXT_33: CompressedTexture2D = preload("res://resources/textures/foliage/txt_foliage_33.png")
const TXT_34: CompressedTexture2D = preload("res://resources/textures/foliage/txt_foliage_34.png")
const TXT_35: CompressedTexture2D = preload("res://resources/textures/foliage/txt_foliage_35.png")
const TXT_36: CompressedTexture2D = preload("res://resources/textures/foliage/txt_foliage_36.png")
const TXT_37: CompressedTexture2D = preload("res://resources/textures/foliage/txt_foliage_37.png")
const TXT_38: CompressedTexture2D = preload("res://resources/textures/foliage/txt_foliage_38.png")
const TXT_39: CompressedTexture2D = preload("res://resources/textures/foliage/txt_foliage_39.png")
const TXT_40: CompressedTexture2D = preload("res://resources/textures/foliage/txt_foliage_40.png")
const TXT_41: CompressedTexture2D = preload("res://resources/textures/foliage/txt_foliage_41.png")
const TXT_42: CompressedTexture2D = preload("res://resources/textures/foliage/txt_foliage_42.png")
const TXT_43: CompressedTexture2D = preload("res://resources/textures/foliage/txt_foliage_43.png")
const TXT_44: CompressedTexture2D = preload("res://resources/textures/foliage/txt_foliage_44.png")
const TXT_45: CompressedTexture2D = preload("res://resources/textures/foliage/txt_foliage_45.png")
const TXT_46: CompressedTexture2D = preload("res://resources/textures/foliage/txt_foliage_46.png")
const TXT_47: CompressedTexture2D = preload("res://resources/textures/foliage/txt_foliage_47.png")
const TXT_48: CompressedTexture2D = preload("res://resources/textures/foliage/txt_foliage_48.png")
const TXT_49: CompressedTexture2D = preload("res://resources/textures/foliage/txt_foliage_49.png")
const TXT_50: CompressedTexture2D = preload("res://resources/textures/foliage/txt_foliage_50.png")

const TXT_ALL: Array[CompressedTexture2D] = [
	TXT_1,
	TXT_2,
	TXT_3,
	TXT_4,
	TXT_5,
	TXT_6,
	TXT_7,
	TXT_8,
	TXT_9,
	TXT_10,
	TXT_11,
	TXT_12,
	TXT_13,
	TXT_14,
	TXT_15,
	TXT_16,
	TXT_17,
	TXT_18,
	TXT_19,
	TXT_20,
	TXT_21,
	TXT_22,
	TXT_23,
	TXT_24,
	TXT_25,
	TXT_26,
	TXT_27,
	TXT_28,
	TXT_29,
	TXT_30,
	TXT_31,
	TXT_32,
	TXT_33,
	TXT_34,
	TXT_35,
	TXT_36,
	TXT_37,
	TXT_38,
	TXT_39,
	TXT_40,
	TXT_41,
	TXT_42,
	TXT_43,
	TXT_44,
	TXT_45,
	TXT_46,
	TXT_47,
	TXT_48,
	TXT_49,
	TXT_50,
	]
#endregion

#region Public Methods
static func get_random() -> CompressedTexture2D:
	return TXT_ALL[randi() % TXT_ALL.size()]
#endregion
