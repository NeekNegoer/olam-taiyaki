class_name ClashSandbox
extends Control

@onready var light_a: SpinBox = %LightA
@onready var power_a: SpinBox = %PowerA
@onready var sparks_a: SpinBox = %SparksA
@onready var bonus_a: SpinBox = %BonusA
@onready var light_b: SpinBox = %LightB
@onready var power_b: SpinBox = %PowerB
@onready var sparks_b: SpinBox = %SparksB
@onready var bonus_b: SpinBox = %BonusB
@onready var chance_label: Label = %ChanceLabel
@onready var clash_button: Button = %ClashButton
@onready var log_label: RichTextLabel = %Log
@onready var stage: ClashStage = $ClashStage

var skill_a := SkillData.make(&"golpe", 4, 3, 2, SkillData.Stone.RED)
var skill_b := SkillData.make(&"aperto", 20, 3, -6, SkillData.Stone.BLACK)


func _ready() -> void:
	light_a.value_changed.connect(atualizar_chance)
	light_b.value_changed.connect(atualizar_chance)
	clash_button.pressed.connect(confrontar)
	power_a.value_changed.connect(atualizar_chance)
	sparks_a.value_changed.connect(atualizar_chance)
	bonus_a.value_changed.connect(atualizar_chance)
	power_b.value_changed.connect(atualizar_chance)
	sparks_b.value_changed.connect(atualizar_chance)
	bonus_b.value_changed.connect(atualizar_chance)
	atualizar_chance()


func atualizar_chance(_valor: float = 0) -> void:
	ler_skills()
	var chance := ClashOdds.win_chance(skill_a, int(light_a.value), skill_b, int(light_b.value))
	chance_label.text = "Chance de vencer: %d%%" % roundi(chance * 100)


func confrontar() -> void:
	ler_skills()
	if stage.playing:
		return
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	
	var resultado := Clash.resolve(
		skill_a, 
		int(light_a.value), 
		skill_b, 
		int(light_b.value), 
		rng
	)
	
	log_label.clear()
	
	for rodada in resultado.rounds:
		var texto_a := faiscas_texto(rodada.lit_a)
		var texto_b := faiscas_texto(rodada.lit_b)
		var linha := "A %s (%d) x (%d) B %s\n" % [texto_a, rodada.power_a, rodada.power_b, texto_b]
		log_label.append_text(linha)
		
	var nome_vencedor = "A" if resultado.winner == 0 else "B"
	log_label.append_text("\nVencedor: %s\n" % nome_vencedor)
	log_label.append_text("Golpes: %s" % str(resultado.hits))

	clash_button.disabled = true
	await stage.play(resultado, skill_a, skill_b)
	clash_button.disabled = false


func faiscas_texto(lit: Array) -> String:
	var texto := ""
	for acendeu in lit:
		if acendeu:
			texto += "*"
		else:
			texto += "·"
	return texto
	

func ler_skills() -> void:
	skill_a = SkillData.make(&"golpe", int(power_a.value), int(sparks_a.value), int(bonus_a.value), SkillData.Stone.RED)
	skill_b = SkillData.make(&"aperto", int(power_b.value), int(sparks_b.value), int(bonus_b.value), SkillData.Stone.BLACK)