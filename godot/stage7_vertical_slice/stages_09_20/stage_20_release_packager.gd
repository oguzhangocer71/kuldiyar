extends Node

const BUILD_CHANNEL := "godot4_rpg_sealed"
const TARGET_VRAM_GB := 4
const TARGET_RAM_GB := 16

func get_manifest_tag() -> String:
return BUILD_CHANNEL
