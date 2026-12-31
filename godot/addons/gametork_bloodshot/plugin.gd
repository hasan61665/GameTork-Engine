@tool
extends EditorPlugin

const DOCK_SCENE := preload("res://addons/gametork_bloodshot/bridge_dock.tscn")
var dock: Control

func _enter_tree() -> void:
    dock = DOCK_SCENE.instantiate()
    dock.import_requested.connect(_on_import_requested)
    add_control_to_dock(DOCK_SLOT_RIGHT_UL, dock)

func _exit_tree() -> void:
    if dock:
        remove_control_from_docks(dock)
        dock.queue_free()

func _on_import_requested(path: String) -> void:
    var root := get_editor_interface().get_edited_scene_root()
    if root == null:
        push_error("Once bir Godot sahnesi ac.")
        return
    var scene := load(path) as PackedScene
    if scene == null:
        push_error("GLB Godot tarafindan PackedScene olarak yuklenemedi: " + path)
        return
    var instance := scene.instantiate()
    root.add_child(instance)
    instance.owner = root
    _set_owner_recursive(instance, root)
    get_editor_interface().get_selection().clear()
    get_editor_interface().get_selection().add_node(instance)
    print("GameTork: Bloodshot varligi sahneye eklendi: ", path)

func _set_owner_recursive(node: Node, scene_root: Node) -> void:
    for child in node.get_children():
        child.owner = scene_root
        _set_owner_recursive(child, scene_root)
