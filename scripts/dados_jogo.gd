extends Node

# ---------------------------------------------------------------
# Dados globais (autoload "DadosJogo")
# ---------------------------------------------------------------

signal moedas_mudaram

const XP_POR_MOEDA : int = 100   # GDD: 100 XP = 1 moeda

# Saldo global de moedas
var moedas : int = 0
# Maior pontuação já feita (em pontos exibidos na tela)
var recorde : int = 0
# XP acumulado que ainda não virou moeda (sempre < 100)
var xp : int = 0

# Volumes (0.0 a 1.0), salvos em user://config.cfg
var volume_musica : float = 0.8
var volume_sfx : float = 0.8
const ARQUIVO_CONFIG : String = "user://config.cfg"

const MUSICA_MENU : String = "res://audios/trilhasSonoras/menu.ogg"
const MUSICA_JOGO : String = "res://audios/trilhasSonoras/jogo.ogg" # <-- AJUSTE O NOME DO ARQUIVO AQUI SE NECESSÁRIO

var _player_menu : AudioStreamPlayer
var _player_jogo : AudioStreamPlayer
var _quer_musica_menu : bool = false

# Itens da loja. São consumíveis: "quantidade" é quanto o jogador
# tem guardado para usar durante a corrida.
var itens := {
	"item_1": {"nome": "Maçã Dourada",      "preco": 50, "quantidade": 0},
	"item_2": {"nome": "Escudo de Proteção", "preco": 25, "quantidade": 0},
	"item_3": {"nome": "Relógio do Tempo",   "preco": 10, "quantidade": 0},
}


func _ready() -> void:
	_registrar_atalhos()
	_carregar_config()
	_configurar_cursor()

func _configurar_cursor() -> void:
	var caminho := "res://sprites/cursor/cursor.png" 
	var caminho_absoluto := ProjectSettings.globalize_path(caminho)
	
	var img := Image.new()
	var erro := img.load(caminho_absoluto)
	if erro != OK:
		push_warning("Não foi possível carregar o cursor em: " + caminho)
		return

	img.convert(Image.FORMAT_RGBA8)

	for y in range(img.get_height()):
		for x in range(img.get_width()):
			var cor : Color = img.get_pixel(x, y)
			var eh_neutro : bool = absf(cor.r - cor.g) < 0.08 and absf(cor.g - cor.b) < 0.08
			if eh_neutro and cor.r > 0.25:
				img.set_pixel(x, y, Color(0, 0, 0, 0))


	var area_util : Rect2i = img.get_used_rect()
	if area_util.has_area():
		img = img.get_region(area_util)

	img.resize(32, 32, Image.INTERPOLATE_NEAREST)

	var nova_tex := ImageTexture.create_from_image(img)
	Input.set_custom_mouse_cursor(nova_tex, Input.CURSOR_ARROW, Vector2(2, 2))
	# Aplica também para quando passar o mouse em cima de botões (CURSOR_POINTING_HAND)
	Input.set_custom_mouse_cursor(nova_tex, Input.CURSOR_POINTING_HAND, Vector2(2, 2))

# Ganha XP e converte automaticamente em moedas (100 XP = 1 moeda)
func adicionar_xp(qtd: int) -> void:
	xp += qtd
	while xp >= XP_POR_MOEDA:
		xp -= XP_POR_MOEDA
		moedas += 1
	moedas_mudaram.emit()


# Teclas de atalho para usar os itens (1, 2, 3) e extras de movimento (W / S)
func _registrar_atalhos() -> void:
	var teclas := {
		"usar_item_1": [KEY_1, KEY_KP_1],
		"usar_item_2": [KEY_2, KEY_KP_2],
		"usar_item_3": [KEY_3, KEY_KP_3],
	}
	for acao in teclas:
		if not InputMap.has_action(acao):
			InputMap.add_action(acao)
		for tecla in teclas[acao]:
			_adicionar_tecla(acao, tecla)

	_adicionar_tecla("ui_up", KEY_W)
	_adicionar_tecla("ui_down", KEY_S)


func _adicionar_tecla(acao: String, tecla: Key) -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode = tecla
	InputMap.action_add_event(acao, ev)


# ---------------------------------------------------------------
# Áudio. O volume é aplicado direto em cada player (volume_db), sem barramentos
# criados por código, porque eles não funcionam no modo de áudio "Sample" do
# export Web sem threads.
# ---------------------------------------------------------------
func _db(valor: float) -> float:
	return -80.0 if valor <= 0.001 else linear_to_db(valor)


func volume_musica_db() -> float:
	return _db(volume_musica)


# Chamada quando um slider muda: atualiza a música que estiver tocando
func aplicar_volumes() -> void:
	if _player_menu != null:
		_player_menu.volume_db = volume_musica_db()
	if _player_jogo != null:
		_player_jogo.volume_db = volume_musica_db()


func salvar_config() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "musica", volume_musica)
	cfg.set_value("audio", "sfx", volume_sfx)
	cfg.save(ARQUIVO_CONFIG)


func _carregar_config() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(ARQUIVO_CONFIG) == OK:
		volume_musica = clampf(float(cfg.get_value("audio", "musica", 0.8)), 0.0, 1.0)
		volume_sfx = clampf(float(cfg.get_value("audio", "sfx", 0.8)), 0.0, 1.0)


const TEMPO_FADE_MUSICA : float = 0.6 # duração da transição em segundos

func _fazer_fade_audio(player: AudioStreamPlayer, volume_final_db: float, parar_ao_fim: bool = false) -> void:
	if player == null:
		return
	var tw := create_tween()
	tw.tween_property(player, "volume_db", volume_final_db, TEMPO_FADE_MUSICA)
	if parar_ao_fim:
		tw.tween_callback(player.stop)


func tocar_musica_menu() -> void:
	parar_musica_jogo()
	_quer_musica_menu = true
	if _player_menu == null:
		if not ResourceLoader.exists(MUSICA_MENU):
			return
		_player_menu = AudioStreamPlayer.new()
		_player_menu.stream = load(MUSICA_MENU)
		ativar_loop(_player_menu.stream)
		add_child(_player_menu)

	if not _player_menu.playing:
		_player_menu.volume_db = -40.0 # começa baixinho
		_player_menu.play()
	_fazer_fade_audio(_player_menu, volume_musica_db(), false)


func parar_musica_menu() -> void:
	_quer_musica_menu = false
	if _player_menu != null and _player_menu.playing:
		_fazer_fade_audio(_player_menu, -40.0, true) # abaixa suavemente e para


func tocar_musica_jogo() -> void:
	parar_musica_menu()
	if _player_jogo == null:
		if not ResourceLoader.exists(MUSICA_JOGO):
			return
		_player_jogo = AudioStreamPlayer.new()
		_player_jogo.stream = load(MUSICA_JOGO)
		ativar_loop(_player_jogo.stream)
		add_child(_player_jogo)

	if not _player_jogo.playing:
		_player_jogo.volume_db = -40.0 # começa baixinho
		_player_jogo.play()
	_fazer_fade_audio(_player_jogo, volume_musica_db(), false)


func parar_musica_jogo() -> void:
	if _player_jogo != null and _player_jogo.playing:
		_fazer_fade_audio(_player_jogo, -40.0, true)

# Navegadores só liberam o áudio depois de um clique/tecla: se a música do menu
# ainda não começou, tenta de novo na primeira interação do jogador.
func _input(event: InputEvent) -> void:
	if not _quer_musica_menu or _player_menu == null or _player_menu.playing:
		return
	if (event is InputEventMouseButton or event is InputEventKey) and event.is_pressed():
		_player_menu.play()


# Liga o loop em um áudio (mp3/ogg/wav) sem precisar mexer na importação
func ativar_loop(stream: AudioStream) -> void:
	if stream is AudioStreamMP3 or stream is AudioStreamOggVorbis:
		stream.loop = true


# Efeito sonoro simples. Ignora se o arquivo não existir.
func tocar_sfx(nome: String) -> void:
	var caminho := "res://audios/efeitosSonoros/sfx_%s.wav" % nome
	if not ResourceLoader.exists(caminho):
		return
	var p := AudioStreamPlayer.new()
	p.stream = load(caminho)
	p.volume_db = _db(volume_sfx)
	add_child(p)
	p.finished.connect(p.queue_free)
	p.play()
var _camada_transicao : CanvasLayer
var _tela_preta : ColorRect
var _em_transicao : bool = false

func mudar_cena(caminho_cena: String) -> void:
	if _em_transicao:
		return
	_em_transicao = true

	# Cria a cortina preta na primeira vez que for usada (Layer 100 fica por cima de tudo)
	if _camada_transicao == null:
		_camada_transicao = CanvasLayer.new()
		_camada_transicao.layer = 100
		_tela_preta = ColorRect.new()
		_tela_preta.color = Color(0, 0, 0, 0)
		_tela_preta.set_anchors_preset(Control.PRESET_FULL_RECT)
		_tela_preta.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_camada_transicao.add_child(_tela_preta)
		add_child(_camada_transicao)

	# Bloqueia cliques enquanto a tela escurece (0.3 segundos)
	_tela_preta.mouse_filter = Control.MOUSE_FILTER_STOP
	var tween_out := create_tween()
	tween_out.tween_property(_tela_preta, "color:a", 1.0, 0.6)
	await tween_out.finished

	# Garante que o jogo não fique pausado caso venha do Game Over
	get_tree().paused = false
	get_tree().change_scene_to_file(caminho_cena)

	# Clareia a nova tela suavemente (0.3 segundos)
	var tween_in := create_tween()
	tween_in.tween_property(_tela_preta, "color:a", 0.0, 0.6)
	await tween_in.finished

	_tela_preta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_em_transicao = false
