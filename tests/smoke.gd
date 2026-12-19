extends SceneTree
var game
var failed := false
func check(condition: bool, label: String) -> void:
 print(("PASS " if condition else "FAIL ") + label)
 if not condition: failed = true
func _init() -> void:
 call_deferred("run")
func run() -> void:
 game = load("res://scenes/main.tscn").instantiate()
 root.add_child(game)
 await process_frame
 check(game.screen == "menu", "main menu loads")
 check(game.missions.size() == 5, "five mission definitions loaded")
 game.show_story()
 check(game.screen == "story", "story menu")
 game.show_workshop()
 check(game.screen == "workshop", "workshop menu")
 game.coop = true
 for i in range(5):
  game.start_level(i)
  check(game.screen == "game" and game.enemies.size() == int(game.missions[i].count), "stage %d loads with enemies" % (i+1))
  check(game.players.size() == 2, "stage %d two players exist" % (i+1))
  check(game._blocked(game.blocks[0].get_center()), "stage %d obstacle collision" % (i+1))
  check(not game._line_clear(game.blocks[0].position-Vector2(10,-20),game.blocks[0].position+Vector2(game.blocks[0].size.x+10,20)), "stage %d projectile obstacle test" % (i+1))
  game._process(0.016)
  await process_frame
 game.start_level(0)
 var before = game.bullets.size()
 game._fire(Vector2(200,200),Vector2.RIGHT,true,25)
 check(game.bullets.size() == before+1, "shooting creates projectile")
 game.players[0].hp = 10
 game.drops.append({"pos":game.players[0].pos,"type":0,"value":4})
 game._update_drops([0,1])
 check(game.players[0].hp == 45, "health pickup")
 game.players[0].ammo = 0
 game.players[0].reserve = 20
 game._reload(game.players[0])
 game._process(1.3)
 for i in range(30): game._process(0.05)
 check(game.players[0].ammo > 0, "reload")
 game._game_over()
 check(game.screen == "gameover", "game-over menu")
 game.start_level(0)
 game._finish()
 check(game.unlocked >= 1 and game.screen == "complete", "completion unlocks next stage")
 game.save_progress()
 check(FileAccess.file_exists(game.SAVE), "save file exists")
 print("SMOKE TEST END")
 quit(1 if failed else 0)
