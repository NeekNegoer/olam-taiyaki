# Testes escritos pelo Claude (Plano 4, Tarefa 6b: palco toca os eventos da rodada).
extends GutTest

const FIGHTER_SCENE := preload("res://scenes/combat/fighter.tscn")


func _event(kind: String, winner: int, actor: Combatant, target: Combatant) -> Dictionary:
	var r := ClashResult.new()
	r.winner = winner
	return {"kind": kind, "actor": actor, "target": target, "result": r}


func _fighter() -> Fighter:
	var f: Fighter = FIGHTER_SCENE.instantiate()
	add_child_autofree(f)
	return f


func test_golpe_livre_atacante_fica_na_esquerda():
	var ben := Combatant.new("Ben", 20)
	var sombra := Combatant.new("Sombra", 20)
	var lados := ClashStage.sides(_event("hit", 0, ben, sombra))
	assert_eq(lados[0], ben)
	assert_eq(lados[1], sombra)


func test_confronto_ganho_pelo_lado_a():
	var ben := Combatant.new("Ben", 20)
	var sombra := Combatant.new("Sombra", 20)
	# actor = quem ganhou. winner 0 = o lado A ganhou, entao A e o actor.
	var lados := ClashStage.sides(_event("clash", 0, ben, sombra))
	assert_eq(lados[0], ben)
	assert_eq(lados[1], sombra)


func test_confronto_ganho_pelo_lado_b():
	var ben := Combatant.new("Ben", 20)
	var sombra := Combatant.new("Sombra", 20)
	# winner 1 = o lado B ganhou, entao o actor (quem ganhou) fica na direita.
	var lados := ClashStage.sides(_event("clash", 1, sombra, ben))
	assert_eq(lados[0], ben)
	assert_eq(lados[1], sombra)


func test_bind_mostra_o_nome():
	var f := _fighter()
	f.bind(Combatant.new("Tzizah", 20))
	assert_eq(f.name_label.text, "Tzizah")


func test_bind_de_apagado_escurece():
	var f := _fighter()
	var c := Combatant.new("Ben", 20)
	c.take_damage(20)
	f.bind(c)
	assert_eq(f.modulate, Fighter.DOWN_COLOR)


func test_bind_de_quem_esta_de_pe_tira_o_escuro():
	var f := _fighter()
	var c := Combatant.new("Ben", 20)
	c.take_damage(20)
	f.bind(c)
	c.reset()
	f.bind(c)
	assert_eq(f.modulate, Color.WHITE)
