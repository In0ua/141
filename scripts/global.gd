extends Node

signal language_changed

const LANGS := ["ru", "kk", "en"]
var lang := "ru"
var chapter := 1
var music_on := true
var outro_stats := ""

const STR := {
	"title": {"ru": "Щелкунчик: Снежное спасение", "kk": "Щелкунчик: Қарлы құтқару", "en": "Nutcracker: Snowy Rescue"},
	"subtitle": {"ru": "Всё решает снег", "kk": "Бәрін қар шешеді", "en": "Snow decides everything"},
	"play": {"ru": "Играть", "kk": "Ойнау", "en": "Play"},
	"language": {"ru": "Язык: Русский", "kk": "Тіл: Қазақша", "en": "Language: English"},
	"music_on": {"ru": "Музыка: вкл", "kk": "Музыка: қосулы", "en": "Music: on"},
	"music_off": {"ru": "Музыка: выкл", "kk": "Музыка: өшірулі", "en": "Music: off"},
	"quit": {"ru": "Выход", "kk": "Шығу", "en": "Quit"},
	"story": {
		"ru": "Крёстный Дроссельмейер подарил Мари щелкунчика и снежный шар. В рождественскую ночь Мышиный король похитил Мари и украл снег Нюрнберга.\nСнег из шара гасит мышиный огонь. Это единственное оружие.",
		"kk": "Дроссельмейер атасы Мариге шақшақ пен қар шарын сыйлады. Рождество түнінде Тышқан патшасы Мариді ұрлап, Нюрнбергтің қарын әкетті.\nШардағы қар тышқан отын сөндіреді. Бұл жалғыз қару.",
		"en": "Godfather Drosselmeyer gave Marie a nutcracker and a snow globe. On Christmas night the Mouse King kidnapped Marie and stole the snow of Nuremberg.\nSnow from the globe puts out mouse fire. It is the only weapon."},
	"controls": {
		"ru": "A/D или стрелки — ходьба   Пробел/W — прыжок   J/X — снежок (держать — большой ком, у сугроба — копать)   Esc — пауза",
		"kk": "A/D немесе бағыт пернелері — жүру   Бос орын/W — секіру   J/X — кесек (ұстау — үлкен кесек, үйіндіде — қазу)   Esc — үзіліс",
		"en": "A/D or arrow keys — move   Space/W — jump   J/X — snowball (hold for a big one, dig at drifts)   Esc — pause"},
	"resume": {"ru": "Продолжить", "kk": "Жалғастыру", "en": "Resume"},
	"globe_help": {"ru": "Потряси шар: тяни мышью или жми стрелки", "kk": "Шарды сілкіле: тышқанмен тарт немесе бағыттарды бас", "en": "Shake the globe: drag it or press the arrow keys"},
	"hooray": {"ru": "Ура!", "kk": "Жасасын!", "en": "Hooray!"},
	"cage_free": {"ru": "Снежинка свободна!", "kk": "Қар ұшқыны азат!", "en": "Snowflake freed!"},
	"cp_saved": {"ru": "Чекпоинт!", "kk": "Сақталды!", "en": "Checkpoint!"},
	"checkpoint": {"ru": "К чекпоинту (если застрял)", "kk": "Бақылау нүктесіне (тұрып қалсаң)", "en": "Back to checkpoint (if stuck)"},
	"menu": {"ru": "В меню", "kk": "Мәзірге", "en": "Main menu"},
	"retry": {"ru": "Ещё раз", "kk": "Қайтадан", "en": "Try again"},
	"paused": {"ru": "Пауза", "kk": "Үзіліс", "en": "Paused"},
	"win": {"ru": "Мари спасена!", "kk": "Мари құтқарылды!", "en": "Marie is saved!"},
	"win_sub": {"ru": "Снег решил всё. С Рождеством!", "kk": "Бәрін қар шешті. Рождество құтты болсын!", "en": "Snow decided everything. Merry Christmas!"},
	"lose": {"ru": "Щелкунчик сломан...", "kk": "Щелкунчик сынды...", "en": "The Nutcracker is broken..."},
	"lose_sub": {"ru": "Мыши победили в этот раз.", "kk": "Бұл жолы тышқандар жеңді.", "en": "The mice won this time."},
	"snow": {"ru": "Снег", "kk": "Қар", "en": "Snow"},
	"boss": {"ru": "Мышиный король", "kk": "Тышқан патшасы", "en": "The Mouse King"},
	"boss2": {"ru": "Мышильда, мать Короля", "kk": "Мышильда, Патшаның анасы", "en": "Mousilda, the King's Mother"},
	"mousilda_taunt": {"ru": "Хи-хи! Догони, деревяшка!", "kk": "Хи-хи! Қуып жет, ағаш қуыршақ!", "en": "Tee-hee! Catch me, woodenhead!"},
	"true_form": {"ru": "Истинный облик Мышиного короля!", "kk": "Тышқан патшасының шын бейнесі!", "en": "The Mouse King's true form!"},
	"boss3": {"ru": "Мышиный король: истинный облик", "kk": "Тышқан патшасы: шын бейнесі", "en": "The Mouse King: True Form"},
	"time": {"ru": "Время", "kk": "Уақыт", "en": "Time"},
	"hint1": {"ru": "A/D — идти, Пробел — прыгать. Стой на снегу, чтобы набрать снег (шкала слева вверху).",
		"kk": "A/D — жүру, Бос орын — секіру. Қар жинау үшін қардың үстінде тұр (сол жақтағы шкала).",
		"en": "A/D to walk, Space to jump. Stand on snow to gather snow (meter, top-left)."},
	"hint2": {"ru": "Коротко нажми J — маленький снежок. Он замораживает мышь, и на неё можно встать!",
		"kk": "J-ні қысқа бас — кішкене кесек. Ол тышқанды мұздатады, оның үстіне тұруға болады!",
		"en": "Tap J for a small snowball. It freezes a mouse — and you can stand on it!"},
	"hint3": {"ru": "Лёд скользкий! Не разгоняйся у края.",
		"kk": "Мұз тайғақ! Шетке жақын жылдамдама.",
		"en": "Ice is slippery! Don't speed up near the edge."},
	"hint4": {"ru": "Держи J, чтобы слепить БОЛЬШОЙ ком. Он катится, сбивает мышей и становится ступенькой.",
		"kk": "Үлкен кесек жасау үшін J-ні ұстап тұр. Ол домалап, тышқандарды құлатып, баспалдаққа айналады.",
		"en": "Hold J to roll a BIG snowball. It knocks mice over and becomes a step."},
	"hint5": {"ru": "Свечи растапливают снег. Потуши свечу маленьким снежком — но станет темнее.",
		"kk": "Шамдар қарды ерітеді. Шамды кішкене кесекпен сөндір — бірақ қараңғырақ болады.",
		"en": "Candles melt snow. Put one out with a small snowball — but it gets darker."},
	"hint6": {"ru": "Камин загораживает путь. Закати в него большой ком, чтобы потушить!",
		"kk": "Камин жолды жауып тұр. Сөндіру үшін оған үлкен кесекті домалат!",
		"en": "A fireplace blocks the way. Roll a big snowball into it to put it out!"},
	"hint7": {"ru": "Мышиный король! Только большие комы ранят его. Мари в клетке справа.",
		"kk": "Тышқан патшасы! Оны тек үлкен кесектер жаралайды. Мари оң жақтағы торда.",
		"en": "The Mouse King! Only big snowballs hurt him. Marie is caged on the right."},
	"hint9": {"ru": "Сугроб! Упрись в него и держи J — раскопаешь путь и наберёшь снега. Так же можно разобрать свою ступеньку.",
		"kk": "Үйінді қар! Оған тіреліп, J-ні ұстап тұр — жол ашылады, қар жиналады. Өз баспалдағыңды да осылай бұзуға болады.",
		"en": "A snowdrift! Push into it and hold J to dig through and gather snow. Works on your own steps too."},
	"hinta": {"ru": "Метель! Ветер сносит тебя и снежки. Зато в метель снег копится где угодно.",
		"kk": "Боран! Жел сені де, кесектерді де ұшырады. Есесіне боран кезінде қар кез келген жерде жиналады.",
		"en": "Blizzard! Wind pushes you and your snowballs. But during a storm snow gathers anywhere."},
	"hintb": {"ru": "Комбо: заморозь мышь, потом разбей её большим комом — получишь снег назад.",
		"kk": "Комбо: тышқанды мұздат, сосын үлкен кесекпен қират — қарың қайтады.",
		"en": "Combo: freeze a mouse, then smash it with a big snowball to get snow back."},
	"storm": {"ru": "МЕТЕЛЬ", "kk": "БОРАН", "en": "BLIZZARD"},
	"storm_soon": {"ru": "Ветер усиливается...", "kk": "Жел күшейіп келеді...", "en": "The wind is rising..."},
	"skip": {"ru": "Пробел — пропустить", "kk": "Бос орын — өткізіп жіберу", "en": "Press Space to skip"},
	"intro1": {"ru": "Рождественская ночь. Мари не спит — она сторожит свой подарок.",
		"kk": "Рождество түні. Мари ұйықтамай, сыйлығын күзетіп отыр.",
		"en": "Christmas night. Marie can't sleep — she is guarding her gift."},
	"intro2": {"ru": "В полночь часы пробили двенадцать... и погасли все свечи.",
		"kk": "Түн ортасында сағат он екіні соқты... және барлық шам сөнді.",
		"en": "At midnight the clock struck twelve... and every candle died."},
	"intro3": {"ru": "Под камином треснул цоколь, и из норы полезли мыши.", "kk": "Камин астындағы іргетас жарылып, іннен тышқандар шықты.", "en": "The fireplace base cracked, and mice poured out of a hole."},
	"intro4": {"ru": "Мышиный король схватил Мари и утащил её в нору под камином.", "kk": "Тышқан патшасы Мариді ұстап, оны камин астындағы інге сүйреп әкетті.", "en": "The Mouse King grabbed Marie and dragged her into the hole under the fireplace."},
	"intro5": {"ru": "Но в тишине деревянная игрушка ожила — совсем маленькая, ростом с игрушку.\nЩелкунчик прыгает в нору следом!",
		"kk": "Бірақ тыныштықта ағаш ойыншық тіріліп кетті — кішкентай, ойыншықтай.\nЩелкунчик соңынан інге секірді!",
		"en": "But in the silence the wooden toy came alive, still as small as a toy.\nThe Nutcracker dives into the hole after them!"},
	"hint8": {"ru": "Снежинки пополняют запас снега.",
		"kk": "Қар ұшқындары қар қорын толтырады.",
		"en": "Snowflakes refill your snow."},
	"hintc": {"ru": "Снежная шуба! Набирай снег, даже когда шкала полна — излишек утепляет шубу (снежинки вверху слева). Шуба держит удары, а огонь её топит.",
		"kk": "Қар тоны! Шкала толы болса да қар жина — артығы тонды қалыңдатады (сол жақ жоғарыдағы қар ұшқындары). Тон соққыға шыдайды, ал от оны ерітеді.",
		"en": "Snow coat! Keep gathering snow when the meter is full — the extra thickens your coat (flakes, top left). The coat absorbs hits, fire melts it."},
	"hintd": {"ru": "Орехи: 100 штук — ещё одна жизнь. Короны спрятаны — ищи наверху, строй ступеньки из снега.",
		"kk": "Жаңғақтар: 100 дана — тағы бір өмір. Тәждер жасырылған — жоғарыдан ізде, қардан баспалдақ сал.",
		"en": "Walnuts: 100 give an extra life. Crowns are hidden — look up high and build snow steps."},
	"hinte": {"ru": "Вода! Брось снежок над водой — он замёрзнет и станет ледяным мостом. Мост тает через несколько секунд, а у огня быстрее.",
		"kk": "Су! Судың үстіне кесек лақтыр — ол қатып, мұз көпірге айналады. Көпір бірнеше секундта ериді, от жанында тезірек.",
		"en": "Water! Throw a snowball over it to freeze an ice bridge. The bridge melts in a few seconds, faster near fire."},
	"coat_up": {"ru": "Шуба теплее!", "kk": "Тон жылырақ!", "en": "Coat thicker!"},
	"coat_melt": {"ru": "Шуба тает!", "kk": "Тон еріп жатыр!", "en": "Coat is melting!"},
	"life_up": {"ru": "+1 жизнь", "kk": "+1 өмір", "en": "+1 life"},
	"nuts": {"ru": "Орехи", "kk": "Жаңғақтар", "en": "Walnuts"},
	"crowns": {"ru": "Короны", "kk": "Тәждер", "en": "Crowns"},
	"krakatuk": {"ru": "Кракатук", "kk": "Кракатук", "en": "Krakatuk"},
	"krakatuk_found": {"ru": "Золотой орех Кракатук!", "kk": "Алтын жаңғақ Кракатук!", "en": "The golden nut Krakatuk!"},
	"yes": {"ru": "найден", "kk": "табылды", "en": "found"},
	"king_flees": {"ru": "Он бежит к окну!", "kk": "Ол терезеге қашып барады!", "en": "He's running for the window!"},
	"chapter_done": {"ru": "Глава 1 пройдена", "kk": "1-тарау аяқталды", "en": "Chapter 1 complete"},
	"teaser1": {"ru": "Король разбил окно и унёс Мари по ночным крышам Нюрнберга. Его побег прикрывает мать — колдунья Мышильда...\nВ погоню!",
		"kk": "Патша терезені сындырып, Мариді Нюрнбергтің түнгі шатырлары арқылы алып кетті. Оның қашуын анасы — сиқыршы Мышильда қорғайды...\nҚуып жет!",
		"en": "The King smashed the window and carried Marie over the night roofs of Nuremberg. His mother, the witch Mousilda, covers his escape...\nAfter him!"},
	"teaser2": {"ru": "Мышильда растаяла в зелёном дыму. Над городом встаёт замок Мышиного короля: там Мари и украденный снег.\nМари ждёт.",
		"kk": "Мышильда жасыл түтінге айналып жоғалды. Қаланың үстінде Тышқан патшасының қамалы: онда Мари мен ұрланған қар.\nМари күтіп тұр.",
		"en": "Mousilda vanished in green smoke. Above the city rises the Mouse King's castle, holding Marie and the stolen snow.\nMarie is waiting."},
	"sled1": {"ru": "Мышильда растаяла, а из её дыма выпали рождественские санки.", "kk": "Мышильда еріп кетті, ал оның түтінінен Рождество шанасы түсті.", "en": "Mousilda melted away, and Christmas sleds dropped out of her smoke."},
	"sled2": {"ru": "Вниз по крышам — к замку Мышиного короля!", "kk": "Шатырлармен төмен — Тышқан патшасының қамалына!", "en": "Down the roofs, to the Mouse King's castle!"},
	"next": {"ru": "Дальше", "kk": "Әрі қарай", "en": "Next"},
	"go_marie": {"ru": "Клетка открыта!", "kk": "Тор ашылды!", "en": "The cage is open!"},
	"story_done": {"ru": "Мари спасена!", "kk": "Мари құтқарылды!", "en": "Marie is saved!"},
	"story_sub": {"ru": "Семь голов, семь корон — и всё решил снег. Украденный снег вернулся в Нюрнберг. С Рождеством!",
		"kk": "Жеті бас, жеті тәж — бәрін қар шешті. Ұрланған қар Нюрнбергке оралды. Рождество құтты болсын!",
		"en": "Seven heads, seven crowns — and snow decided everything. The stolen snow is back in Nuremberg. Merry Christmas!"},
	"chapter_btn": {"ru": "Глава: %d", "kk": "Тарау: %d", "en": "Chapter: %d"},
	"title_ch2": {"ru": "Глава 2. Крыши Нюрнберга", "kk": "2-тарау. Нюрнберг шатырлары", "en": "Chapter 2. The Roofs of Nuremberg"},
	"title_ch3": {"ru": "Глава 3. Замок Мышиного короля", "kk": "3-тарау. Тышқан патшасының қамалы", "en": "Chapter 3. The Mouse King's Castle"},
	"h2_1": {"ru": "Мыши с факелами бросают огонь — он топит шубу. Сбей огонь снежком!",
		"kk": "Шамшырақты тышқандар от лақтырады — ол тонды ерітеді. Отты кесекпен сөндір!",
		"en": "Torch mice throw fire — it melts your coat. Knock it out with a snowball!"},
	"h2_2": {"ru": "Летучие мыши: заморозь снежком — упадут и разобьются. Или прыгни сверху.",
		"kk": "Жарқанат-тышқандар: кесекпен мұздат — құлап, сынады. Немесе үстінен секір.",
		"en": "Bat-mice: freeze them with a snowball and they fall and shatter. Or stomp them."},
	"h2_3": {"ru": "Между крышами вода. Намораживай ледяные мосты снежками.",
		"kk": "Шатырлардың арасында су. Кесекпен мұз көпір жаса.",
		"en": "Water between the roofs. Freeze ice bridges with snowballs."},
	"h2_4": {"ru": "Из трубы бьёт огонь и чёрный дым — не пройти. Закати в трубу большой ком!",
		"kk": "Мұржадан от пен қара түтін шығып тұр — өту мүмкін емес. Оған үлкен кесек домалат!",
		"en": "Fire and black smoke burst from the chimney — no way through. Roll a big snowball into it!"},
	"h2_5": {"ru": "Мышильда, мать Мышиного короля! Её ранят только большие комы. Она зовёт летучих мышей.",
		"kk": "Мышильда, Тышқан патшасының анасы! Оны тек үлкен кесектер жаралайды. Ол жарқанаттарды шақырады.",
		"en": "Mousilda, the Mouse King's mother! Only big snowballs hurt her. She summons bat-mice."},
	"h3_1": {"ru": "Во рвах кипит смола! Снежок остужает её в корку, но корка быстро прогорает. Стражников замораживай и бей комом.",
		"kk": "Орларда шайыр қайнап жатыр! Кесек оны қабыққа айналдырады, бірақ қабық тез күйеді. Күзетшілерді мұздат та, кесекпен ұр.",
		"en": "Boiling tar in the moats! A snowball cools it into a crust, but the crust burns away fast. Freeze guards, then smash them."},
	"h3_2": {"ru": "Жаровни топят шубу — туши их снежком. В клетках король держит украденный снег Нюрнберга: три снежка, и снежинка свободна!",
		"kk": "Мангалдар тонды ерітеді — кесекпен сөндір. Торларда Нюрнбергтің ұрланған қары: үш кесек, және қар ұшқыны азат!",
		"en": "Braziers melt your coat — put them out. The King keeps the stolen snow of Nuremberg caged: three snowballs set a snowflake free!"},
	"h3_3": {"ru": "Кипящий котёл загораживает путь — большой ком его остудит.",
		"kk": "Қайнап тұрған қазан жолды жауып тұр — үлкен кесек оны суытады.",
		"en": "A boiling cauldron blocks the way — a big snowball will cool it."},
	"h3_4": {"ru": "В своём замке Король сбросил маску: он Семиглавый! Каждый большой ком сбивает голову. Мари в клетке у трона.",
		"kk": "Өз қамалында Патша бетпердесін шешті: ол жеті басты! Әр үлкен кесек бір басты ұшырады. Мари тақтың жанында торда.",
		"en": "In his castle the King drops his disguise: he has seven heads! Each big snowball knocks off a head. Marie is caged by the throne."},
}

func t(key: String) -> String:
	if STR.has(key):
		return STR[key].get(lang, STR[key]["en"])
	return key

func cycle_language() -> void:
	lang = LANGS[(LANGS.find(lang) + 1) % LANGS.size()]
	language_changed.emit()

func _ready() -> void:
	_detect_language()
	_setup_input()

func _detect_language() -> void:
	var loc := OS.get_locale_language()
	if loc in LANGS:
		lang = loc

func _add_key(action: String, keys: Array) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action, 0.3)
	for k in keys:
		var ev := InputEventKey.new()
		ev.physical_keycode = k
		InputMap.action_add_event(action, ev)

func _add_joy(action: String, button: int) -> void:
	var ev := InputEventJoypadButton.new()
	ev.button_index = button
	InputMap.action_add_event(action, ev)

func _setup_input() -> void:
	_add_key("left", [KEY_A, KEY_LEFT])
	_add_key("right", [KEY_D, KEY_RIGHT])
	_add_key("jump", [KEY_SPACE, KEY_W, KEY_UP, KEY_K, KEY_Z])
	_add_key("throw", [KEY_J, KEY_X, KEY_SHIFT])
	_add_key("pause", [KEY_ESCAPE, KEY_P])
	_add_joy("jump", JOY_BUTTON_A)
	_add_joy("throw", JOY_BUTTON_X)
	_add_joy("pause", JOY_BUTTON_START)
	_add_joy("left", JOY_BUTTON_DPAD_LEFT)
	_add_joy("right", JOY_BUTTON_DPAD_RIGHT)
	var axl := InputEventJoypadMotion.new()
	axl.axis = JOY_AXIS_LEFT_X
	axl.axis_value = -1.0
	InputMap.action_add_event("left", axl)
	var axr := InputEventJoypadMotion.new()
	axr.axis = JOY_AXIS_LEFT_X
	axr.axis_value = 1.0
	InputMap.action_add_event("right", axr)

func is_touch() -> bool:
	return DisplayServer.is_touchscreen_available()
