# BIPF5600-1 -  DERU Sébastien
**Git:** https://github.com/Seb-deru/DERU_Sebastien_git

## **Concept**
Ce jeu est un prototype de typing game destiné à apprendre les différents "alphabets" japonais. Des ennemis appelés Yokai apparaissent à interval régulier, chacun d'eux transporte un caractère japonais (kana). taper le romaji correspondant au kana transporté permet de défaire le yokai et d'augmenter son score.

Voici quelques kana et leur romaji afin de tester le prototype:

あ - a

い - i

う - u

え - e

お - o

か - ka

き - ki


## **Features obligatoires**

### *Modification de coordonnées:* 

Dans le script `Yokai.gd` associé à la scène `Yokai.tscn`. deux variables et une constante ont été définies afin de gérer le déplacement: 

`@export var speed: float = 60.`, `var viewport: Rect2` et `const DIRECTION : Vector2 = Vector2.DOWN`

La valeur récupérée par l'appel à la méthode `get_viewport_rect`est affectée à la variable `viewport` dans la méthode `_ready`.

Dans la méthode `_process` on va calculer le position de la scène à chaque frame grâce à l'opération suivante `global_position += DIRECTION * speed * delta`. Cette opération va ajouter à la position courante le vecteur de direction multiplier par la vitesse mais aussi par le delta afin d'être indépendant de nombre de frames écoulées. Notre noeud se déplacera vers le bas de l'écran à chaque frame en fonction de la vitesse paramètrée.

Afin que le noeud s'arrête lorsqu'il atteint le bas de l'écran, juste après l'opération précédente, on va limiter la valeur y de la position pour qu'elle ne dépasse pas la taille en y du viewport moins une largeur paramètrable: `global_position.y = clampf(global_position.y, -1000, viewport.size.y - margin)`. On aurait également pu utiliser l'opération suivante: `global_position.y = minf(global_position.y, viewport.size.y - margin)`

### *Paramètre réglable depuis l’extérieur d’un noeud:*
Le script `yokai_spawner.gd` contient de nombreux paramètres exportés:

```
@export var hiragana_yokai_scene: PackedScene
@export var katakana_yokai_scene: PackedScene
@export var kanji_yokai_scene: PackedScene
@export var spawn_lanes: Array[float] = [45, 105, 165]
@export var kana_folders: Array[String] = ["res://data/hiragana"]
```

Ces paramètres permettent de modifier rapidement le comportement du jeu car on peut leur affecter des valeurs directement depuis l'inspecteur. Cela a été fait durant la phase de développement afin de tester le prototype et d'itérer rapidement.

Ces paramètres pourraient être utilisés pour modifier le comportement du spawner d'un niveau à un autre, par exemple avoir un niveau focaliser uniquement sur les hiraganas, un niveau uniquement sur les katakanes, etc., sans changer le code du spawner ni implémenter différent spawner d'un niveau à l'autre.

### *Input paramètré:*
Un Input paramètré "remove_character" a été ajouté. Celui-ci est mappé sur la touche ESPACE du clavier et est utilisé pour détecter si le joueur souhaite supprimer le dernier caractère tapé au clavier.

**main.gd** :
```
if eventKey.is_action_pressed("remove_character"):
    input_buffer = input_buffer.left(-1)
```

### *Condition IF:*
De nombreuses conditions IF sont présentes dans le projet. En voici deux dans la méthode `compute_damage`:

```
func compute_damage() -> void:
	if elapsed_time < damage_delay:
		return
		
	elapsed_time = 0
	if should_take_damage():
		take_damage()
```

Le premier IF évalue si le temps écoulé est inférieur au délais d'application de dégats défini, si c'est le cas on fait un early return car aucun dégat ne doit être appliquer pour le moment. Si le temps écoulé est supérieur ou égale au délais défini on passe à la suite de la fonction dont la première instruction est de réinitialiser le temps écoulé à zéro.

On rencontre ensuite une deuxième condition IF qui va évaluer ce que retourne la méthode `should_take_damage`, si celle-ci renvoie comme valeur de booléen `True` alors on va appeler la méthode `take_damage`, sinon on ne fait rien.

Ces deux conditions sont de simples conditions IF. On peut retrouver dans le script `yokai_spawner.gd` l'utilisation de conditions IF ... ELSE (ELIF dans ce cas précis) permettant d'implémenter des instructions dans le cas où le condition du IF est fausse.

```
func instantiate_yokai(type: Kana.KANA_TYPE) -> Yokai:
	if type == Kana.KANA_TYPE.HIRAGANA:
		return hiragana_yokai_scene.instantiate()
	elif type == Kana.KANA_TYPE.KATAKANA:
		return katakana_yokai_scene.instantiate()
	elif type == Kana.KANA_TYPE.KANJI:
		return kanji_yokai_scene.instantiate()
		
	return hiragana_yokai_scene.instantiate()
```

ELIF permet de combiner le ELSE avec une autre condition IF au lieu d'alourdir le code avec la syntaxe suivante:

```
if type == Kana.KANA_TYPE.HIRAGANA:
    return hiragana_yokai_scene.instantiate()
else: 
    if type == Kana.KANA_TYPE.KATAKANA:
        return katakana_yokai_scene.instantiate()
    else:
        if type == Kana.KANA_TYPE.KANJI:
            return kanji_yokai_scene.instantiate()

    return hiragana_yokai_scene.instantiate()
```

On voit que le ELIF permet de rendre le code beaucoup plus lisible et donc maintenable.

Ici, le code aurait pu être optimisé en utilisant un switch ou en retirant un IF grâce à l'implémentation suivante:

```
func instantiate_yokai(type: Kana.KANA_TYPE) -> Yokai:
	if type == Kana.KANA_TYPE.KATAKANA:
		return katakana_yokai_scene.instantiate()
	elif type == Kana.KANA_TYPE.KANJI:
		return kanji_yokai_scene.instantiate()
		
	return hiragana_yokai_scene.instantiate()
```

Mais j'ai préféré rendre les trois conditions explicites et répéter le retour `hiragana_yokai_scene.instantiate()` deux fois.


### *Boucle FOR:*
Plusieurs boucles FOR sont présentes dans le projet. Voici la méthode `check_buffer` du script `main.gd` qui contient deux boucles FOR:

```
func check_buffer() -> void:
	var yokais: Array[Yokai] = get_yokais()
	for yokai in yokais:
		if yokai.romaji == input_buffer:
			yokai.defeat()
			input_buffer = ""
			return
			
	var has_prefix := false
	for yokai in yokais:
		if yokai.romaji.begins_with(input_buffer):
			has_prefix = true
	if not has_prefix:
		input_buffer = ""
```

Les deux boucles parcourent le tableau yokais déclaré en début de fonction. La première boucle permet d'évaluer pour chacun des yokais si son romaji équivaut à celui présent dans le buffer, C'est à dire, au mot tapé par le joueur. Si c'est le cas on appelle la méthode defeat de la classe Yokai et ensuite on vide le buffer car le mot a été "consommé". Ensuite on fait un return car on n'a plus besoin de continuer à parcourir le tableau et on n'a pas besoin non plus d'accéder au reste du code présent dans la méthode. 

Dans la deuxième boucle, pour chaque yokai on va regarder si le début de son romaji correspond au texte présent dans le buffer, si c'est le cas on l'indique en affectant la valeur True à la variable has_prefix. A la fin de la boucle, on regarde la valeur de la variable qui indique si au moins un yokai possède un romaji commençant par la valeur du buffer. si ce n'est pas le cas, on vide le buffer. Cela permet d'éviter un buffer qui gonfle indéfiniment. En amélioration, on pourrait appliquer un comportement à la place de simplement vider le buffer, par exemple faire perdre des points de vie au joueur.

### *Classe avec variable de membre et fonction de membre:*
La classe Yokai existe. Elle possède plusieurs variables de membres ainsi que des fonctions.

exemple:
```
var kana: String = "あ"
var romaji: String = "a"
```

Ces deux variables représentent le symbole japonais (kana) déténu par l'instance de yokai et sa correspondance romaji. Chaque instance de yokai aura sa propre valeur de kana et de romaji. Aucune fonction `_init` n'a été définie dans cette classe car le script est associé à la scène `yokai.tscn` et cette scène est instanciée dans le kana_spawner (pas d'appel à `Yokai.new`) 

```
func defeat() -> void:
	defeated.emit(score())
	queue_free()

func stop() -> void:
	queue_free()

func score() -> int:
	return 1
```

Ces trois méthodes permettent aux scripts extérieurs à la classe d'appeler des comportements définis dans la classe elle-même.

La méthode score peut sembler spéciale mais elle est overridée par les classes héritant de la classe Yokai afin de retourner un score différent.

### *Enum:*
Une énumération `enum KANA_TYPE {HIRAGANA, KATAKANA, KANJI}` a été créée afin d'indiquer quel est le type de kana déténu par un yokai. Cette énumération permet de ne pas hardcoder les valeurs 'hiragana', 'katakana', 'kanji' à plein d'endroits dans le code afin de ne pas devoir adapter le code partout en cas de modification. Cela serait pénible et surtout peu fiable car un oubli est vite arrivé. Le compilateur ne
soulèverait également aucune erreur en cas d'incohérence.

### *Signal:*
Il y a plusieurs signals dans le projet. Ceux-ci permettent de découpler le code et donc le rendre plus maintenable et stable. 
Voici un signal implémenté dans le script `yokai_spawner.gd`: `signal yokai_spawned(yokai: Yokai)`

Ce signal permet de prévenir quand un yokai a été intancié et ajouté à l'arbre de noeud. Il est émit dans la méthode `spawn_one` du script: 
```
func spawn_one() -> void:
	var kana_resource: Kana = kanas.pick_random()
	var yokai: Yokai = instantiate_yokai(kana_resource.type)
	yokai.kana_resource = kana_resource
	get_tree().current_scene.add_child(yokai)
	yokai.global_position = Vector2(spawn_lanes.pick_random(), -60)
	yokai_spawned.emit(yokai)
```

La scène `main`, via son script `main.gd`, référence la scène enfante `yokai_spawner.tscn`: `@onready var yokai_spawner: YokaiSpawner = %YokaiSpawner`. Ensuite, elle va connecter le signal `yokai_spawned` à sa méthode `on_yokai_spawned` afin de l'éxécuter lorsque le signal est émis.

```
func connect_signals() -> void:
	hud.game_started.connect(start_game)
	yokai_spawner.yokai_spawned.connect(on_yokai_spawned)
```

## Features supplémentaires
### *Resource*
Afin d'alimenter le prototype avec plein de kana, j'ai choisi de créer une Resource `Kana`.

```
class_name Kana
extends Resource

enum KANA_TYPE {HIRAGANA, KATAKANA, KANJI}

@export var kana: String
@export var romaji: String
@export var type: KANA_TYPE = KANA_TYPE.HIRAGANA
```

J'aurais pu retenir tous les kanas directement dans un tableau (tableau que je crée d'ailleurs en allant lire toutes les ressources dans le dossier kana et ses sous dossiers, voir méthode `load_kanas` du `yokai_spawner.gd`) mais je souhaitais tester le système de Resource de godot. 

```
func load_kanas() -> void:
	var filePaths : Array[String] = []
	for folder in kana_folders:
		var dir: DirAccess = DirAccess.open(folder)
		if dir:
			var files: PackedStringArray = dir.get_files()
			for file in files:
				filePaths.append(dir.get_current_dir() + "/" + file)
			
	for filePath in filePaths:
		kanas.append(load(filePath))
```

## Architecture globale
Le coeur du prototype vit dans le script main.gd, c'est lui qui détecte et stock dans un buffer les caractères tapés par le joueur.

La scène yokai_spawner est responsable d'instancier les yokais.

La scène yokai est responsable de représenter un kana et son romaji correspondant. Ce sont les "ennemis" dont il faut se débarraser. Différentes sous classes de Yokai existent et permettent de modifier son comportement (ici la valeur du score et la texture utilisée pour le Sprite2D).

La scène yokai_detection_zone a simplement comme responsabilité de détecter les yokais qui sont dans sa collision shape. Cela permet d'appliquer, à un rythme définit, des dégats en fonction du nombre de yokais dans la zone.

La scène hud a comme responsabilité d'afficher des informations à l'utilisateur comme le score, sa barre de vie et aussi le contenu du buffer.

C'est la scène main qui agit comme un orchestrateur (gameManager). Elle garde en mémoire le score du joueur ainsi que ses points de vies et prévient l'HUD quand celui-ci doit se mettre à jour.
