extends Node

enum Phase { DEFENSE, EXPLORATION, VICTORY, DEFEAT }

signal phase_changed(new_phase: Phase)
signal coal_changed(count: int, required: int)
signal health_changed(current: float, max_health: float)
signal hunger_changed(current: float, max_hunger: float)
signal wave_started(wave_number: int)
signal wave_ended()
signal player_died()

const COAL_REQUIRED := 5

var phase: Phase = Phase.DEFENSE
var coal_count: int = 0
var health: float = 100.0
var max_health: float = 100.0
var hunger: float = 100.0
var max_hunger: float = 100.0
var current_wave: int = 1
var zombies_alive: int = 0

var _hunger_timer: float = 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _process(delta: float) -> void:
	if phase == Phase.DEFEAT or phase == Phase.VICTORY:
		return
	_hunger_timer += delta
	if _hunger_timer >= 8.0:
		_hunger_timer = 0.0
		modify_hunger(-2.0)


func reset_run() -> void:
	coal_count = 0
	health = max_health
	hunger = max_hunger
	current_wave = 1
	zombies_alive = 0
	phase = Phase.DEFENSE
	_hunger_timer = 0.0
	coal_changed.emit(coal_count, COAL_REQUIRED)
	health_changed.emit(health, max_health)
	hunger_changed.emit(hunger, max_hunger)


func set_phase(new_phase: Phase) -> void:
	if phase == new_phase:
		return
	phase = new_phase
	phase_changed.emit(new_phase)


func add_coal(amount: int = 1) -> void:
	coal_count += amount
	coal_changed.emit(coal_count, COAL_REQUIRED)
	if coal_count >= COAL_REQUIRED and phase == Phase.EXPLORATION:
		set_phase(Phase.VICTORY)


func take_damage(amount: float) -> void:
	if phase == Phase.DEFEAT or phase == Phase.VICTORY:
		return
	health = maxf(health - amount, 0.0)
	health_changed.emit(health, max_health)
	if health <= 0.0:
		set_phase(Phase.DEFEAT)
		player_died.emit()


func heal(amount: float) -> void:
	health = minf(health + amount, max_health)
	health_changed.emit(health, max_health)


func modify_hunger(amount: float) -> void:
	hunger = clampf(hunger + amount, 0.0, max_hunger)
	hunger_changed.emit(hunger, max_hunger)
	if hunger <= 0.0:
		take_damage(1.0)


func register_zombie_spawned() -> void:
	zombies_alive += 1


func register_zombie_killed() -> void:
	zombies_alive = maxi(zombies_alive - 1, 0)
	if phase == Phase.DEFENSE and zombies_alive <= 0:
		end_wave()


func start_wave(wave_number: int) -> void:
	current_wave = wave_number
	set_phase(Phase.DEFENSE)
	wave_started.emit(wave_number)


func end_wave() -> void:
	wave_ended.emit()
	set_phase(Phase.EXPLORATION)
