extends Node3D

const PLAYER_SPEED := 3.2
var player: CharacterBody3D
var camera: Camera3D
var look_yaw := 0.0
var look_pitch := 0.0
var joy := Vector2.ZERO
var touch_origin := {}
var ui: CanvasLayer
var message_label: Label
var prompt_label: Label
var objective_label: Label
var interact_button: Button
var message_timer := 0.0
var chapter := 0
var door_open := false
var note_read := false
var phone_answered := false
var anomaly := 0.0
var world_root: Node3D
var phone: Node3D
var door: Node3D
var note: Node3D
var entity: Node3D

func _ready() -> void:
    _build_world()
    _build_player()
    _build_ui()
    _say("03:17\nТы проснулся не у себя дома.", 5.0)
    _update_objective()

func _build_world() -> void:
    world_root = Node3D.new()
    add_child(world_root)
    var env := WorldEnvironment.new()
    var environment := Environment.new()
    environment.background_mode = Environment.BG_SKY
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color(0.12, 0.16, 0.19)
    environment.ambient_light_energy = 0.22
    environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    environment.fog_enabled = true
    environment.fog_light_color = Color(0.025, 0.045, 0.05)
    environment.fog_density = 0.035
    env.environment = environment
    add_child(env)

    _box("Floor", Vector3(0, -0.15, 0), Vector3(12, 0.3, 18), Color(0.10,0.12,0.12))
    _box("Ceiling", Vector3(0, 3.2, 0), Vector3(12, 0.25, 18), Color(0.045,0.055,0.06))
    _box("Left wall", Vector3(-6, 1.5, 0), Vector3(0.25, 3, 18), Color(0.12,0.13,0.12))
    _box("Right wall", Vector3(6, 1.5, 0), Vector3(0.25, 3, 18), Color(0.09,0.11,0.12))
    _box("Back wall", Vector3(0, 1.5, -9), Vector3(12, 3, 0.25), Color(0.10,0.12,0.12))
    _box("Far wall", Vector3(0, 1.5, 9), Vector3(12, 3, 0.25), Color(0.08,0.10,0.11))
    for i in range(5):
        var z := -6.5 + float(i) * 3.0
        _box("Door panel %d" % i, Vector3(-5.82,1.15,z), Vector3(0.08,2.25,1.15), Color(0.16,0.11,0.085))
        _box("Door frame %d" % i, Vector3(5.82,1.15,z), Vector3(0.08,2.25,1.15), Color(0.16,0.11,0.085))
        var lamp := OmniLight3D.new()
        lamp.position = Vector3(0,2.85,z)
        lamp.light_color = Color(0.55,0.78,0.72)
        lamp.light_energy = 0.65
        lamp.omni_range = 5.5
        world_root.add_child(lamp)
        var fixture := _box("Lamp fixture", Vector3(0,3.0,z), Vector3(0.65,0.06,0.28), Color(0.45,0.58,0.52))
        fixture.material_override.emission_enabled = true
        fixture.material_override.emission = Color(0.2,0.4,0.34)
        fixture.material_override.emission_energy_multiplier = 0.8

    door = _box("Apartment 13 door", Vector3(0,1.15,-8.72), Vector3(1.45,2.3,0.12), Color(0.20,0.12,0.09))
    _box("Door handle", Vector3(0.52,1.05,-8.60), Vector3(0.08,0.18,0.08), Color(0.65,0.48,0.22))
    phone = _box("Phone", Vector3(-2.2,0.65,-1.7), Vector3(0.28,0.08,0.42), Color(0.015,0.02,0.025))
    note = _box("Note", Vector3(2.0,0.015,-5.0), Vector3(0.5,0.025,0.35), Color(0.72,0.67,0.49))
    entity = Node3D.new()
    entity.position = Vector3(0,0,-7.2)
    world_root.add_child(entity)
    var body := MeshInstance3D.new()
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.32
    capsule.height = 1.85
    body.mesh = capsule
    body.position.y = 0.95
    var dark := StandardMaterial3D.new()
    dark.albedo_color = Color(0.006,0.009,0.012)
    dark.roughness = 1.0
    body.material_override = dark
    entity.add_child(body)
    entity.visible = false

func _box(n: String, p: Vector3, s: Vector3, c: Color) -> MeshInstance3D:
    var m := MeshInstance3D.new()
    m.name = n
    var mesh := BoxMesh.new()
    mesh.size = s
    m.mesh = mesh
    m.position = p
    var mat := StandardMaterial3D.new()
    mat.albedo_color = c
    mat.roughness = 0.92
    mat.metallic = 0.04
    m.material_override = mat
    world_root.add_child(m)
    return m

func _build_player() -> void:
    player = CharacterBody3D.new()
    player.position = Vector3(0,0.05,5.5)
    add_child(player)
    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.32
    shape.height = 1.65
    collision.shape = shape
    collision.position.y = 0.82
    player.add_child(collision)
    camera = Camera3D.new()
    camera.position.y = 1.48
    camera.fov = 78
    player.add_child(camera)
    camera.current = true

func _build_ui() -> void:
    ui = CanvasLayer.new()
    add_child(ui)
    var panel := ColorRect.new()
    panel.color = Color(0.015,0.025,0.03,0.78)
    panel.position = Vector2(18,18)
    panel.size = Vector2(430,88)
    ui.add_child(panel)
    objective_label = Label.new()
    objective_label.position = Vector2(16,10)
    objective_label.size = Vector2(400,65)
    objective_label.add_theme_font_size_override("font_size",22)
    objective_label.add_theme_color_override("font_color",Color(0.72,0.88,0.82))
    panel.add_child(objective_label)

    message_label = Label.new()
    message_label.anchor_left = 0.12
    message_label.anchor_right = 0.88
    message_label.anchor_top = 0.72
    message_label.anchor_bottom = 0.94
    message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    message_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    message_label.add_theme_font_size_override("font_size",25)
    message_label.add_theme_color_override("font_color",Color(0.88,0.93,0.89))
    ui.add_child(message_label)

    prompt_label = Label.new()
    prompt_label.anchor_left = 0.35
    prompt_label.anchor_right = 0.65
    prompt_label.anchor_top = 0.58
    prompt_label.anchor_bottom = 0.66
    prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    prompt_label.add_theme_font_size_override("font_size",18)
    prompt_label.add_theme_color_override("font_color",Color(0.75,0.86,0.8))
    ui.add_child(prompt_label)

    interact_button = Button.new()
    interact_button.text = "ВЗАИМОДЕЙСТВОВАТЬ"
    interact_button.anchor_left = 0.72
    interact_button.anchor_right = 0.97
    interact_button.anchor_top = 0.82
    interact_button.anchor_bottom = 0.96
    interact_button.add_theme_font_size_override("font_size",16)
    interact_button.pressed.connect(_interact)
    ui.add_child(interact_button)

    var hint := Label.new()
    hint.text = "СЛЕВА: движение   •   СПРАВА: обзор"
    hint.anchor_left = 0.02
    hint.anchor_right = 0.48
    hint.anchor_top = 0.94
    hint.anchor_bottom = 1.0
    hint.add_theme_font_size_override("font_size",14)
    hint.add_theme_color_override("font_color",Color(0.55,0.66,0.62))
    ui.add_child(hint)

func _input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed:
            touch_origin[event.index] = event.position
        else:
            touch_origin.erase(event.index)
            if event.position.x < get_viewport().get_visible_rect().size.x * 0.45:
                joy = Vector2.ZERO
    elif event is InputEventScreenDrag:
        if event.position.x > get_viewport().get_visible_rect().size.x * 0.42:
            look_yaw -= event.relative.x * 0.003
            look_pitch = clamp(look_pitch - event.relative.y * 0.0025, -0.75, 0.75)
            player.rotation.y = look_yaw
            camera.rotation.x = look_pitch
        else:
            var origin: Vector2 = touch_origin.get(event.index, event.position)
            joy = ((event.position-origin)/Vector2(100,100)).limit_length(1.0)
    elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
        look_yaw -= event.relative.x * 0.003
        look_pitch = clamp(look_pitch - event.relative.y * 0.0025, -0.75, 0.75)
        player.rotation.y = look_yaw
        camera.rotation.x = look_pitch
    elif event is InputEventKey and event.pressed:
        if event.keycode == KEY_E or event.keycode == KEY_SPACE:
            _interact()

func _physics_process(delta: float) -> void:
    var move := Vector2.ZERO
    if Input.is_key_pressed(KEY_W): move.y -= 1
    if Input.is_key_pressed(KEY_S): move.y += 1
    if Input.is_key_pressed(KEY_A): move.x -= 1
    if Input.is_key_pressed(KEY_D): move.x += 1
    if joy.length() > 0.08: move = Vector2(joy.x, joy.y)
    var direction := (player.transform.basis * Vector3(move.x,0,move.y)).normalized()
    player.velocity.x = direction.x * PLAYER_SPEED
    player.velocity.z = direction.z * PLAYER_SPEED
    player.velocity.y = 0
    player.move_and_slide()
    var target := _nearest_target()
    prompt_label.text = "НАЖМИ «ВЗАИМОДЕЙСТВОВАТЬ»" if target != "" else ""
    if message_timer > 0:
        message_timer -= delta
        if message_timer <= 0: message_label.text = ""
    if chapter >= 2:
        anomaly += delta
        if anomaly > 8.0 and not entity.visible:
            entity.visible = true
            _say("Ты слышишь шаги за спиной. Но коридор впереди пуст.",4.0)
        if entity.visible:
            entity.position.z = move_toward(entity.position.z, player.position.z-2.8, delta*0.22)

func _nearest_target() -> String:
    var p := player.global_position
    if not phone_answered and p.distance_to(phone.global_position) < 2.2: return "phone"
    if not note_read and p.distance_to(note.global_position) < 2.0: return "note"
    if chapter >= 2 and not door_open and p.distance_to(door.global_position) < 2.5: return "door"
    return ""

func _interact() -> void:
    match _nearest_target():
        "phone":
            phone_answered = true
            chapter = 1
            _say("ГОЛОС: «Не открывай дверь. Я уже внутри».\nНа экране входящий вызов: ТЫ.",6.0)
        "note":
            note_read = true
            chapter = max(chapter,2)
            _say("Записка написана твоим почерком:\n«Если увидишь себя — не смотри в лицо».",6.0)
            anomaly = 0.0
        "door":
            door_open = true
            _say("За дверью — та же квартира. И кто-то только что выключил свет.",6.0)
            _update_objective()
        _:
            if chapter == 0: _say("В комнате тихо. Слишком тихо.",2.0)

func _update_objective() -> void:
    if not phone_answered:
        objective_label.text = "03:17  /  НАЙДИ ИСТОЧНИК ЗВОНКА"
    elif not note_read:
        objective_label.text = "ГЛАВА I  /  ПРОЧИТАЙ ЗАПИСКУ"
    elif not door_open:
        objective_label.text = "ГЛАВА II  /  НАЙДИ ДВЕРЬ №13"
    else:
        objective_label.text = "ГЛАВА III  /  КОРИДОР ЗАМКНУЛСЯ"

func _say(t: String, duration: float = 3.0) -> void:
    message_label.text = t
    message_timer = duration
    _update_objective()
