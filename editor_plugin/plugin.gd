@tool
extends EditorPlugin

var jam_sync_editor: Control = null

# A class member to hold the dock during the plugin life cycle.
var dashboard = null
var main_dock = null

# Godot 4.8 reparents legacy main screens after _ready, stopping our auth proxy.
# Look up the dock API dynamically so earlier Godot 4 editors can parse this plugin.
func _supports_main_dock() -> bool:
	return ClassDB.class_exists("EditorDock") and ClassDB.class_has_integer_constant("EditorDock", "DOCK_SLOT_MAIN_SCREEN")

func _enter_tree():
	var editor_interface = get_editor_interface()
	if !editor_interface:
		return
	var dashboard_scn = preload("res://addons/jam_launch/editor_plugin/Dashboard.tscn")
	dashboard = dashboard_scn.instantiate()
	dashboard.plugin = self
	if _supports_main_dock():
		main_dock = ClassDB.instantiate("EditorDock")
		main_dock.title = _get_plugin_name()
		main_dock.dock_icon = _get_plugin_icon()
		main_dock.default_slot = ClassDB.class_get_integer_constant("EditorDock", "DOCK_SLOT_MAIN_SCREEN")
		main_dock.available_layouts = ClassDB.class_get_integer_constant("EditorDock", "DOCK_LAYOUT_MAIN_SCREEN")
		main_dock.add_child(dashboard)
		call("add_dock", main_dock)
	else:
		editor_interface.get_editor_main_screen().add_child(dashboard)
		dashboard.hide()
	
	add_custom_type("ScopeLocker", "Node", preload("../util/ScopeLocker.gd"), editor_interface.get_base_control().get_theme_icon("Lock", "EditorIcons"))
	add_custom_type("JamConnect", "Node", preload("../core/JamConnect.gd"), preload("../assets/star-jar-outlined_16x16.png"))
	add_custom_type("JamSyncProperty", "Resource", preload("../core/JamSyncProperty.gd"), preload("../assets/icons/JamSync.png"))
	add_custom_type("JamSyncConfig", "Resource", preload("../core/JamSyncConfig.gd"), preload("../assets/icons/JamSync.png"))
	add_custom_type("JamSync", "Node", preload("../core/JamSync.gd"), preload("../assets/icons/JamSync.png"))

func _exit_tree():
	if jam_sync_editor:
		remove_control_from_bottom_panel(jam_sync_editor)
		jam_sync_editor.queue_free()
		jam_sync_editor = null
	
	remove_custom_type("JamSync")
	remove_custom_type("JamSyncConfig")
	remove_custom_type("JamSyncProperty")
	remove_custom_type("JamConnect")
	remove_custom_type("ScopeLocker")

	if main_dock:
		call("remove_dock", main_dock)
		main_dock.free()
		main_dock = null
	elif dashboard:
		dashboard.free()
	dashboard = null

func _has_main_screen():
	return not _supports_main_dock()

func _make_visible(visible):
	if dashboard and not main_dock:
		dashboard.visible = visible

func _get_plugin_name():
	return "Jam Launch"

func _get_plugin_icon():
	return load("res://addons/jam_launch/assets/star-jar-outlined_16x16.png")
