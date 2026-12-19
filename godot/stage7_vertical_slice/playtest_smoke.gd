extends SceneTree

func _initialize() -> void:
`tvar scene := load("res://godot/stage7_vertical_slice/stage7_world.tscn")
`tif scene == null:
`t`tpush_error("stage7_world.tscn yuklenemedi")
`t`tquit(1)
`t`treturn
`tvar inst := scene.instantiate()
`tget_root().add_child(inst)
`tvar stages_ok := true
`tfor i in range(9, 21):
`t`tvar matches := DirAccess.get_files_at("res://godot/stage7_vertical_slice/stages_09_20")
`t`tvar prefix := "stage_%02d_" % i
`t`tvar found := false
`t`tfor f in matches:
`t`t`tif String(f).begins_with(prefix) and String(f).ends_with(".gd"):
`t`t`t`tfound = true
`t`t`t`tvar scr := load("res://godot/stage7_vertical_slice/stages_09_20/%s" % f)
`t`t`t`tif scr == null:
`t`t`t`t`tpush_error("Eksik/bozuk script: %s" % f)
`t`t`t`t`tstages_ok = false
`t`tif not found:
`t`t`tpush_error("Stage %02d scripti bulunamadi" % i)
`t`t`tstages_ok = false
`tprint("PLAYTEST_CHECK:", "OK" if stages_ok else "FAIL")
`tquit(0 if stages_ok else 1)
