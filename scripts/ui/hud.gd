extends CanvasLayer

@onready var health_bar: ProgressBar = $MarginContainer/VBox/HealthRow/HealthBar
@onready var health_label: Label = $MarginContainer/VBox/HealthRow/HealthLabel
@onready var hunger_bar: ProgressBar = $MarginContainer/VBox/HungerRow/HungerBar
@onready var coal_label: Label = $MarginContainer/VBox/CoalLabel
@onready var phase_label: Label = $MarginContainer/VBox/PhaseLabel
@onready var hint_label: Label = $MarginContainer/VBox/HintLabel
@onready var overlay_label: Label = $OverlayLabel


func _ready() -> void:
	GameManager.health_changed.connect(_on_health_changed)
	GameManager.hunger_changed.connect(_on_hunger_changed)
	GameManager.coal_changed.connect(_on_coal_changed)
	GameManager.phase_changed.connect(_on_phase_changed)
	GameManager.wave_started.connect(_on_wave_started)
	GameManager.wave_ended.connect(_on_wave_ended)
	_on_health_changed(GameManager.health, GameManager.max_health)
	_on_hunger_changed(GameManager.hunger, GameManager.max_hunger)
	_on_coal_changed(GameManager.coal_count, GameManager.COAL_REQUIRED)
	_on_phase_changed(GameManager.phase)
	overlay_label.visible = false


func _on_health_changed(current: float, maximum: float) -> void:
	health_bar.max_value = maximum
	health_bar.value = current
	health_label.text = "生命 %d" % int(current)


func _on_hunger_changed(current: float, maximum: float) -> void:
	hunger_bar.max_value = maximum
	hunger_bar.value = current


func _on_coal_changed(count: int, required: int) -> void:
	coal_label.text = "煤炭 %d / %d" % [count, required]


func _on_phase_changed(new_phase: GameManager.Phase) -> void:
	match new_phase:
		GameManager.Phase.DEFENSE:
			phase_label.text = "阶段：守车"
			hint_label.text = "WASD 移动 | 鼠标瞄准左键射击 | Space 翻滚 | Q/E 转镜头"
			overlay_label.visible = false
		GameManager.Phase.EXPLORATION:
			phase_label.text = "阶段：搜刮"
			hint_label.text = "离开火车搜索煤炭，按 F 拾取 | 注意游荡丧尸"
			overlay_label.visible = false
		GameManager.Phase.VICTORY:
			phase_label.text = "煤炭集齐！"
			hint_label.text = ""
			overlay_label.text = "火车发动成功！\nDemo 通关"
			overlay_label.visible = true
		GameManager.Phase.DEFEAT:
			phase_label.text = "任务失败"
			hint_label.text = ""
			overlay_label.text = "你倒下了…\n按 F5 重新运行场景"
			overlay_label.visible = true


func _on_wave_started(wave_number: int) -> void:
	phase_label.text = "阶段：守车（波次 %d）" % wave_number


func _on_wave_ended() -> void:
	hint_label.text = "波次结束！前往外围搜刮煤炭（F 拾取）"
