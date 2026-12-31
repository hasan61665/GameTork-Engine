@tool
extends VBoxContainer

signal import_requested(path: String)

var picker: EditorFileDialog
var status_label: Label

func _ready() -> void:
    $Choose.pressed.connect(_choose_file)
    status_label = $Status
    picker = EditorFileDialog.new()
    picker.file_mode = EditorFileDialog.FILE_MODE_OPEN_FILE
    picker.access = EditorFileDialog.ACCESS_RESOURCES
    picker.add_filter("*.glb", "Binary glTF 2.0")
    picker.file_selected.connect(_selected)
    add_child(picker)

func _choose_file() -> void:
    picker.popup_file_dialog()

func _selected(path: String) -> void:
    if not path.to_lower().ends_with(".glb"):
        status_label.text = "Yalnızca .glb dosyaları destekleniyor."
        return
    status_label.text = "İçe aktarılıyor: " + path.get_file()
    import_requested.emit(path)
    status_label.text = "Godot sahnesine eklendi: " + path.get_file()
