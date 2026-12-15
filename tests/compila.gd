extends SceneTree
## Carica tutti gli script: ogni errore di scrittura salta fuori subito.
func _init() -> void:
	var ko := 0
	for c in ["res://scripts"]:
		for f in DirAccess.get_files_at(c):
			if f.ends_with(".gd"):
				var s = load(c + "/" + f)
				if s == null or not s.can_instantiate(): print("NON COMPILA ", f); ko += 1
	print("script non validi: ", ko); quit(1 if ko else 0)
