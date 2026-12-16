pico-8 cartridge // http://www.pico-8.com
version 43
__lua__
function _init()
	version="1.0.4"
	screen = "introanim"
	--screen="initial"
	initial_lifes=9
	initial_enemylife=10
	initial_discards=1
	position=user_positions[1]
	enemymove=1
	enemydebuff=0
	current_enemy=1
	bag_max_size=6
	still_alive=true
	immune=false
	powerup=""
	change_to_enemydialog=false
	change_to_game=false
	skip_enemy_dialog=false
	cls(0)
	palt(0,false) 
	palt(11,true)
	animations={}
end

function _draw()
 if screen=="introanim" then
  introanim()
 end
	if screen=="menu" then
	 removeanim("walking")
	 removeanim("abducting")
	 removeanim("goout")
	 removeanim("text")
		loadintro()
		skip_enemy_dialog=false
		end
	if screen=="initial" then
		initialsetup()
		screen="enemydialog"
		end
	if screen=="enemydialog" then
		loadenemydialog()
		end
	if screen=="game" then
		loadmainscene()
		end
	if screen=="finishedgame" then
		finishedscene(still_alive)
		end
	if screen=="showinfo" and position==user_positions[3] then
		showinfo(defuffs_texts[enemydebuff])
		end
end

function _update()
-- for i=0,5 do
-- 	if(btnp(i)) then
--   --debug text
-- 	end
-- end
 if btnp(button_accept) and screen=="menu" then
		music(-1)
		screen="initial"
	end
	if btnp(button_accept) and screen=="introanim" then
		introanim_button_release=false
		end
	if not btn(button_accept) and screen=="introanim" and introanim_button_release==false then
	 introanim_button_release=true
	 sfx(-1)
	 music(0)
	 add(animations,{timer=30,name="intro"})
		screen="menu"
		end
	if not btn(button_accept) and screen=="enemydialog" then
	 enemy_dialog_button_release=true
		end
	if btnp(button_accept) and screen=="enemydialog" then	
			if(skip_enemy_dialog==true) then
			 skip_enemy_dialog=false
			 change_to_game=true
			end
			if(skip_enemy_dialog==false) then
			 skip_enemy_dialog=true
			end
	end
	if btnp(button_accept) and screen=="finishedgame" then
		if current_enemy<#enemies then
		 if(still_alive) then
				setupnewround()
				change_to_enemydialog=true
			else
			 add(animations,{timer=30,name="intro"})
				screen="menu"
			end
		else
		 add(animations,{timer=30,name="intro"})
		 screen="menu"
		end
	end
	if(not btnp(button_accept) and change_to_enemydialog==true and screen=="finishedgame") then
		--this avoids missclic in starting hand
		change_to_enemydialog=false
		skip_enemy_dialog=false
		screen="enemydialog"
	end
	if(not btnp(button_accept) and change_to_game==true and screen=="enemydialog") then
		--this avoids missclic in starting hand
		change_to_game=false
		screen="game"
	end
 if(screen=="game" or screen=="showinfo") then
	 currentpositionelected()
 end
 --animations handler
 for anim in all(animations) do
  anim.timer -= 1
  if anim.timer <= 0 then
   del(animations, anim)
  end
 end
end

function getanimtimer(name)
 for anim in all(animations) do
  if anim.name == name then
   return anim.timer
  end
 end
end

function removeanim(name)
 for anim in all(animations) do
  if anim.name == name then
   del(animations, anim)
  end
 end
end
-->8
--dawing functions
function drawhand(hand,x,y)
 local x_1 = 35
 local timer_1=getanimtimer("move_card_1")
 if(timer_1!=nil) then
 		local add_1 = 5
   if(timer_1<6) then
   	add_1=timer_1
   	end
   x_1 += add_1*4
  end
 local x_2 = 55
 local timer_2=getanimtimer("move_card_2")
 if(timer_2!=nil) then
   local add_2 = 5
   if(timer_2<6) then
   	add_2=timer_2
   	end
   x_2 += add_2*4
 	end
 local x_3 = 75
 local timer_3=getanimtimer("move_card_3")
 if(timer_3!=nil) then
   local add_3 = 127
   if(timer_3<6) then
   	add_3=timer_3
   	end
   x_3 += add_3*4
  end
	if cardinhandselected == 1 and position==user_positions[2] then
			drawcard(deck[hand[1]],x_1,80)
			drawhint(deck[hand[1]].move+1,39,97)
		else
			drawcard(deck[hand[1]],x_1,90)
		end
	if cardinhandselected == 2 and position==user_positions[2] then
			drawcard(deck[hand[2]],x_2,80)
			drawhint(deck[hand[2]].move+1,59,97)
		else
			drawcard(deck[hand[2]],x_2,90)
		end
	if cardinhandselected == 3 and position==user_positions[2] then
			drawcard(deck[hand[3]],x_3,80)
			drawhint(deck[hand[3]].move+1,79,97)
		else
			drawcard(deck[hand[3]],x_3,90)
		end
	if cardinhandselected == 4 and position==user_positions[2] then
		print("\#0"..#deck_todraw.." left",95,95,7)
		end
	if cardinhandselected==0 and position==user_positions[2] then
  spr(36,14,106)
  if(btn(button_secondary)) then
   showdiscardpile()
   end
		end		 
end

function drawkeybinds()
 if (position==user_positions[3]) then
  drawblackbox(2)
  print(button_accept_s.." see",1,117,7)
  print("⬇️ back",1,123,7)
  return
  end
 if (position==user_positions[4]) then
  drawblackbox(2)
  print(button_accept_s.." use",1,117,7)
  print("⬆️ back",1,123,7)
  return
  end
	if (cardinhandselected>0 and cardinhandselected <4) then
  drawblackbox(3)
  print(button_accept_s.." play",1,111,7)
  print(button_secondary_s.." dis ("..discards_remaining..")",1,117,7)
  print("⬇️ bag",1,123,7)
  end
 if cardinhandselected==0 then
 	drawblackbox(2)
  print(button_secondary_s.." show",1,117,7)
  print("⬆️ debuff",1,123,7)
  end
end

function drawblackbox(rows)
 box_y={122,116,110,104}
 rectfill(0,box_y[rows],45,127)
end

function drawmap()
	local _map=enemies[current_enemy]._map
	if _map==1 then
		map(0,0,0,0,16,16)
		return
	end
	if _map==2 then
	 cls(7)
	 map(16,0,0,0,16,16)
	 line(0,71,127,71,5)
		return
	end
	if _map==3 then
	 cls(13)
	 map(32,0,0,0,16,16)
		return
	end
map(0,0,0,0,16,16)
end

function drawlife(life)
 local local_x=111
 local local_y=69
 rectfill(local_x+14,local_y+13,local_x+15,local_y+50,0)
	spr(8,local_x,local_y,2,2)
	print(life,local_x+6,local_y+6,0)
	--shield if immune
	if(immune==true) then
		spr(149,local_x+9,local_y+10)
		end
	--drawing losing lives
	drawlosinglive(local_x,local_y)
end

function drawcard(card,x,y)
	local colorbyvalue={11,10,8}
	spr(6,x,y,2,2)
	spr(card.move*2,x,y,2,2)
	circfill(x+1,y+2,3,colorbyvalue[card.value])
	print(card.value+extra_power,x,y,0)
end

function drawhint(user,x,y)
 local timer_1=getanimtimer("move_card_1")
 local timer_2=getanimtimer("move_card_2")
 local timer_3=getanimtimer("move_card_3")
 if(
 timer_1!=nil or 
 timer_2!=nil or
 timer_3!=nil) 
 then
  return
  end
 local result = calculatewinmove(user,enemymove)
 if(result=="win") then
 	spr(196,x,y)
 	end
 if(result=="lose") then
 	spr(197,x,y)
 	end
 if(result=="tie") then
 	spr(198,x,y)
 	end
 if(result=="invalid") then
  spr(199,x,y)
  end
end

function drawenemy(enemy)
	x=32
	y=15
	local timer=getanimtimer("enemylosinglives")
 if(timer!=nil) then
  local anim_x = x - (timer%4)
  --drawing body
  spr(78,43,70,2,2)
  rectfill(59,70,67,86,12)
  spr(110,68,70,2,2)
  --drawing arms
  sspr(96,32,16,32,anim_x-16,y,32,64)
		sspr(96,32,16,32,anim_x+48,y,32,64,true)
		--drawing face
		sspr(enemies[enemy].mask,32,32,16,anim_x,y,64,32)
		sspr(enemies[enemy].face,48,32,16,anim_x,y+32,64,32)
 else
  --drawing body
  spr(78,43,70,2,2)
  rectfill(59,70,67,86,12)
  spr(110,68,70,2,2)
  --drawing arms
		armposition=y+(6+5*(flr(time() * 2) % 2))
		sspr(96,32,16,32,x-16,armposition,32,64)
		sspr(96,32,16,32,x+48,armposition,32,64,true)
		--drawing face
		headposition=(2*(flr(time() * 2) % 2))
		sspr(enemies[enemy].mask,32,32,16,x,y+headposition,64,32)
		sspr(enemies[enemy].face,48,32,16,x,y+headposition+32,64,32)
		end
	--drawing moves
	drawenemymove()
	--drawing life
	drawenemylife()
	--drawing debuffs
	drawenemydebuffs()
	--drawing enemy damage
	drawenemyinfo(enemies[enemy].force)
	--animation changing move
	drawchangeenemymove()
end

function drawenemymove()
	local spr_texture = move_sprite[enemymove]
	circfill(15,35,10,6)
	spr(spr_texture,8,27,2,2,false,true)
	circ(15,35,10,0)
end

function drawenemyinfo(damage)
-- spr(35,0,0)
-- local enemy_live_x=9
-- if(enemylife>9) then
--	 enemy_live_x=6
--	 end
-- print(" "..enemylife,enemy_live_x,1)
 local localx=3
 local local_y=2
 rect(localx-2,local_y-1,localx+14,local_y+18,0)
 rectfill(localx-1,local_y,localx+13,local_y+17,6)
 print("hit",localx+1,local_y+1,0)
 spr(52,localx,local_y+9)
 print(damage,localx+10,local_y+10,0)
end

function drawenemydebuffs()
	local spr_texture = debuffs_sprites[enemydebuff]
	circfill(112,35,10,6)
	if(enemydebuff==2) then
		local blocked_move=(((enemymove+1)%3)+1)
		spr(move_sprite[blocked_move],105,27,2,2)
	 end
	spr(spr_texture,105,28,2,2)
	circ(112,35,10,0)
	if(position==user_positions[3]) then
	 circ(112,35,11,7)
	 circ(112,35,12,7)
	 end
end

function drawenemylife()
 print(enemies[current_enemy].name..":",5,6,0)
 local timer=getanimtimer("enemylosinglives")
 if(timer!=nil) then
  pal(8,1)
 end
	for i=1,enemylife do
		spr(35,10+(i*9),5,1,1)
	end
	pal(8,8)
end

function drawtable()
 local table_sprite=32
 local _map=enemies[current_enemy]._map
	if _map==1 then
		table_sprite=32
	end
	if _map==2 then
	 table_sprite=33
	end
	if _map==3 then
	 table_sprite=34
	end
	for y = 80, 120, 8 do
		for x =8, 112, 8 do
			spr(table_sprite,x,y)
			end
		end
	drawdiscardpile()
	drawdrawpile()
end

function drawbag()
 rectfill(62,116,125,125,9)
 rect(61,115,126,126,0)
 print("\#0bag",115,109,7)
 for i=1,#bag do
  local local_x=55+(i*10)
 	spr(powerups_sprites[bag[i]],local_x,117)
 end
 for i=1,6-#bag do
  local local_x=127-(i*10)
 	line(local_x-1,120,local_x+4,120)
 	line(local_x-1,121,local_x+4,121)
 end
 if position==user_positions[4] then
  local local_x = 54
  local_x = local_x+bag_item_selected*10
  rect(local_x,116,local_x+9,125,7)
 end
end

function drawdrawpile()
	if #deck_todraw == 0 then
		spr(40,100,90,2,2)
	else
		spr(38,100,90,2,2)
	end
end

function drawdiscardpile()
	if #discardpile == 0 then
		spr(40,10,90,2,2)
	else
		drawcard(deck[discardpile[#discardpile]],10,90)
		spr(42,10,90,2,2)
	end
end

function showdiscardpile()
	rectfill(30,25,100,110,0)
 print("discards",48,30,7)
	print("card   value",40,38,7)
	local y=0
	for c in all(discardpile) do
		print(move[deck[c].move+1],40,50+(10*y),7)
		print(deck[c].value+extra_power,80,50+(10*y),7)
		y=y+1
	end
end

function drawlosinglive(x,y)
	 local timer=getanimtimer("losinglives")
	 if(timer!=nil) then
	  if(timer<16 and timer > 12) then
			 cls(8)
			 return
			 end
			local local_y = y+15 - (timer)
			if(local_y<y+15) then
					spr(10,x,local_y,2,2)
					if(losing_lives_amount!=nil)then
						print("-"..losing_lives_amount
									,x+4,local_y+8)
					else
					 print("-"..enemies[current_enemy].force
									,x+4,local_y+8)
					end
			end
		end
end

function drawchangeenemymove()
	 local timer=getanimtimer("drawchangeenemymove")
	 if(timer!=nil) then
			local local_x = 10 - (timer%4)
		 -- move
			circfill(15,35,10,6)
			spr(12,local_x,27,2,2,false,true)
		 circ(15,35,10,0)
		 -- debuff
		 circfill(112,35,10,6)
		 spr(44,105,28,2,2)
		 circ(112,35,10,0)
		end
end

function drawselectpowerup()
	rect(6,16,21,31,7)
	spr(powerups_sprites[random_powerup_1],10,20)
	print(powerups_texts[random_powerup_1][2],25,25)

	rect(6,46,21,61,7)
	spr(powerups_sprites[random_powerup_2],10,50)
	print(powerups_texts[random_powerup_2][2],25,55)
	
	rect(6,76,21,91,7)
	spr(powerups_sprites[random_powerup_3],10,80)
	print(powerups_texts[random_powerup_3][2],25,85)
	
	if(poweupselected==1) then
	 powerup=powerups[random_powerup_1]
	 rect(4,14,110,33,7)
	 end
	if(poweupselected==2) then
	 powerup=powerups[random_powerup_2]
	 rect(4,44,110,63,7)
	 end
	if(poweupselected==3) then
	 powerup=powerups[random_powerup_3]
	 rect(4,74,110,93,7)
	 end
	if(#bag>5) then 
		print("bag is full!!!",25,100)
		if(
		 powerup==powerups[2] or 
		 powerup==powerups[3] or 
		 powerup==powerups[5]) then
			print("\#8item wont be added",25,107)
		 end
		end
	 
	print("\#0"..powerups_texts[random_powerup_1][1],25,14)
	print("\#0"..powerups_texts[random_powerup_2][1],25,44)
	print("\#0"..powerups_texts[random_powerup_3][1],25,74)
 
 print(button_accept_s.." select",1,123)
end
-->8
--load main scene
function loadmainscene()
cls(6)
drawmap()
drawenemy(current_enemy)
drawtable()
drawhand(hand)
drawlife(lifes)
drawkeybinds()
drawbag()
end

function initialsetup()
still_alive=true
immune=false
current_enemy=1
bag={}
enemylife=initial_enemylife
lifes=initial_lifes
round_discards=initial_discards
discards_remaining=initial_discards
extra_power=0
hand={}
shuffledeck()
getcard()
getcard()
getcard()
enemymove=getrandomenemymove()
enemydebuff=getrandomenemydebuff()
music(-1)
end
-->8
--load intro
function loadintro()
local intro_y = 15
local timer=getanimtimer("intro")
cls(0)

if(timer!=nil) then
	intro_y=intro_y-(timer*2)
	end
	
sspr(0,96,32,32,35,intro_y,64,64)

if(intro_y>14) then
		print("welcome to",20,80,7)
		print("scissors cards",20,92)
		print("a rock and paper game",20,104)
		print("please press "..button_accept_s.." button",20,116)
		print(version,105,0)
	end
end
-->8
--game core
deck_todraw={}
discardpile={}
hand={}
bag={}
cardinhandselected=0
discards_remaining=1
poweupselected=1
bag_item_selected=1
round_discards=1
extra_power=0

function shuffledeck()
deck_todraw={1,2,3,4,5,6,7,8,9}

deck_todraw=filtrar_array(deck_todraw,hand)

discardpile={}
	for i = #deck_todraw, 2, -1 do
 	local j = flr(rnd(i)) + 1
  deck_todraw[i], deck_todraw[j] = deck_todraw[j], deck_todraw[i]
	end
end

function getcard()
 if #deck_todraw == 0 then
 	shuffledeck()
 	end
	add(hand,deli(deck_todraw,1))
	add(animations,{timer=7,name="move_card_3"})
	if cardinhandselected==1 then
		add(animations,{timer=5,name="move_card_1"})
	end
	if cardinhandselected<3 then
		add(animations,{timer=6,name="move_card_2"})
	end
end

function discardcard(card)
	add(discardpile,card)
end

function currentpositionelected()
	if(btnp(button_up) and position==user_positions[2] and screen=="game") then
		position=user_positions[3]
		end
	if(btnp(button_down) and position==user_positions[2] and screen=="game") then
		position=user_positions[4]
		end
	if(position==user_positions[4]) and screen=="game" then
		if(btnp(button_up)) then
			position=user_positions[2]
			end
		if(btnp(button_right) and bag_item_selected<#bag) then
			bag_item_selected+=1
			end
		if(btnp(button_left) and bag_item_selected>1) then
			bag_item_selected-=1
			end
		if(btnp(button_accept) and screen=="game") then
		 local bag_item = bag[bag_item_selected]
		 if(enemydebuff==3 and bag_item==5) then
   		sfx(effects_sfx["not_allowed"])
				return
		 end
		 deli(bag,bag_item_selected)
		 activatebagitem(bag_item)
		 end
		return
		end
	if(position==user_positions[3]) then
		if(btnp(button_down)) then
		 position=user_positions[2]
		 end
		if(btn(button_accept)) then
		 screen="showinfo"
		else
		 screen="game"
		 end
		return
		end
	if(btnp(button_right)) and cardinhandselected < 4 then
		sfx(effects_sfx["card_move"])
		cardinhandselected=cardinhandselected+1
		end
	if(btnp(button_left)) and cardinhandselected > 0 then
		sfx(effects_sfx["card_move"])
		cardinhandselected=cardinhandselected-1
		end
	if btnp(button_accept) and cardinhandselected>0 and cardinhandselected <4  and screen=="game" then
		playcard()
		end
	if btnp(button_secondary) and cardinhandselected>0 and cardinhandselected <4 then
		if(enemydebuff==6 or discards_remaining==0) then
   		sfx(effects_sfx["not_allowed"])
		elseif(discards_remaining>0) then
		 discards_remaining=discards_remaining-1
		 sfx(effects_sfx["dicard"])
		 discardcard(deli(hand,cardinhandselected))
	  getcard()
	  end
		end	
	if(position==user_positions[1]) then
		for i = 0, 3 do
   if (btn(i)) then
    position=user_positions[2]
    cardinhandselected=1
    end
   end
		end					
end

function playcard()
 local cardplayed=deck[hand[cardinhandselected]]
 local card_damage=cardplayed.value
 local won = calculatewinmove(cardplayed.move+1,enemymove)
	if(won=="invalid") then
		local card1 = deck[hand[1]]
		local card2 = deck[hand[2]]
		local card3 = deck[hand[3]]
		--this avoids block hand
		if(card1.move!=card2.move or card1.move!=card3.move) then
			sfx(effects_sfx["not_allowed"])
			return
		end
		won="lose"
	end
	if(won=="win") then
	 if(enemydebuff==4) then
	  if(immune==true) then
	  	immune=false
	  	sfx(effects_sfx["shield"])
	  else
	   lifes-=1
	   losing_lives_amount=1
			 add(animations,{timer=15,name="losinglives"})
	  	end
		end
		if(enemydebuff==5) then
			card_damage-=1
			if(card_damage<0) then
				card_damage=0
			end
		end
		local damage_deal=card_damage+extra_power
		if(enemydebuff==3) then
		 sfx(effects_sfx["shield"])
			damage_deal=0
		end
		if(damage_deal>0) then
		 enemylife=enemylife-damage_deal
		 sfx(effects_sfx["enemy_damage"])
		 add(animations,{timer=10,name="enemylosinglives"})	
		end
	elseif(won=="lose") then
	 if(immune==true) then
	  	immune=false
	  	sfx(effects_sfx["user_shield"])
	 else
	 	lifes=lifes-enemies[current_enemy].force
	 	losing_lives_amount=enemies[current_enemy].force
	 	sfx(effects_sfx["lose_lifes"])
	 	add(animations,{timer=15,name="losinglives"})
	  end
	end
	discardcard(deli(hand,cardinhandselected))
	getcard()
	enemymove=getrandomenemymove()
	enemydebuff=getrandomenemydebuff()
	checkendhand()
end

function activatebagitem(bag_item)
 if(bag_item==2) then
  sfx(effects_sfx["liveup"])
  lifes+=2
	 if(lifes>initial_lifes) then
	  lifes=initial_lifes
	  end
	 return
 end
 if(bag_item==3) then
  enemydebuff=1
	 return
 end
 if(bag_item==5) then
 	sfx(effects_sfx["enemy_damage"])
		add(animations,{timer=10,name="enemylosinglives"})
  enemylife-=2
  checkendhand()
	 return
 end
 if(bag_item==6) then
  immune=true
	 return
 end
end

function checkendhand()
	if(lifes<1) then
		still_alive=false
		get3randompowerup()
		screen="finishedgame"
	end
	if(enemylife<1) then
	 get3randompowerup()
		screen="finishedgame"
	end
end

--aux function to filter array
function filtrar_array(original, remove)
	local new_array = {}
		for v in all(original) do
			if not includes(remove, v) then
   	add(new_array, v)
    end
   end 
 return new_array
end

function includes(table, value)
	for v in all(table) do
		if v == value then return true end
  end
	return false
end

function calculatewinmove(user,enemy)
	if(user==enemy) then
		return "tie"
	elseif(user==1 and enemy==2) then
		if(enemydebuff==2) then
			return "invalid"
		end
		return "win"
	elseif(user==2 and enemy==3) then
		if(enemydebuff==2) then
			return "invalid"
		end
		return "win"
	elseif(user==3 and enemy==1) then
		if(enemydebuff==2) then
			return "invalid"
		end
		return "win"
	else
		return "lose"
	end
end

function getrandomenemymove()
 add(animations,{timer=10,name="drawchangeenemymove"})
	return flr(rnd(3)) + 1
end

function getrandomenemydebuff()
	enemydebuffs = enemies[current_enemy].debuffs
	enemydebuffs_probs=enemies[current_enemy].debuffs_probs
	probs=0
	-- sum all probs to create a probability pool
	for i=1,#enemydebuffs_probs do
	 --do not repeat enemy debuff
	 if(enemydebuffs[i]!=enemydebuff) then
  	probs=probs+enemydebuffs_probs[i]
  	end
  end 
 debuff_prob=flr(rnd(probs))
 
 -- substract points until it reached 0 or below
 -- to take the random debuff
 for i=1,#enemydebuffs_probs do
  --do not repeat enemy debuff
  if(enemydebuffs[i]!=enemydebuff) then
 		debuff_prob=debuff_prob-enemydebuffs_probs[i]
  	if(debuff_prob<0) then
   	return enemydebuffs[i]
  	end
  end
 end
 
	return enemydebuffs[flr(rnd(#enemydebuffs))+1]
end

function get3randompowerup()
 local local_powerups={}
 local to_return = {}
 local local_powerups_probs = {}
 local powerup=1
 
 for i=1,#powerups do
  add(local_powerups,i)
  add(local_powerups_probs,powerups_probs[i])
 end
 -- no more than 2 extra power allowed
 if(extra_power>0) then
  local_powerups_probs[4] = 0
 end
 -- no extra power in first boss
 if current_enemy<4 then
  local_powerups_probs[4] = 0
 end

 for i=1,3 do
  local local_probs = 0
  local end_loop = false
  --sum all probs to create a probability pool
	 for y=1,#local_powerups_probs do
	  	local_probs=local_probs+local_powerups_probs[y]
	 end
	 local powerup_prob=flr(rnd(local_probs))

	 -- substract points until it reached 0 or below
	 -- to take the random powerup
	 for n=1,#local_powerups_probs do
 		powerup_prob=powerup_prob-local_powerups_probs[n]
  	if(powerup_prob<0 and end_loop==false) then
   	powerup=n
   	end_loop=true
  	end
	 end
	 
  add(to_return,local_powerups[powerup])
  deli(local_powerups,powerup)
  deli(local_powerups_probs,powerup)
 end
 
 random_powerup_1=to_return[1]
 random_powerup_2=to_return[2]
 random_powerup_3=to_return[3]
end

function setupnewround()
	cardinhandselected=1
	current_enemy+=1
	bag_item_selected=1
	poweupselected=1
	immune=false
	enemylife=initial_enemylife
	enemymove=getrandomenemymove()
	enemydebuff=getrandomenemydebuff()
	hand={}
	shuffledeck()
	getcard()
	getcard()
	getcard()
	--if bag is full do not add it
	if(#bag<6) then
	 if(powerup==powerups[2]) then
		 add(bag,2)
			end
		if(powerup==powerups[3]) then
		 add(bag,3)
			end
		if(powerup==powerups[5]) then
	 	add(bag,5)
			end
		if(powerup==powerups[6]) then
	 	add(bag,6)
			end
	end
	if(powerup==powerups[1]) then
	 round_discards+=1
	 end
	if(powerup==powerups[4]) then
	 extra_power+=1
	end
	powerup=""
	position=user_positions[2]
	discards_remaining=round_discards
end
-->8
--constants
button_right=1
button_left=0
button_up=2
button_down=3
button_accept=4
button_accept_s="🅾️"
button_secondary=5
button_secondary_s="❎"
text_to_wait="                            "

dialogs={
-- 1
" al: \tif i win you'll\n"..
		 "\t\tface the experiment."..
		 text_to_wait..
		 "\n\n"..
" you: \tok, but if i win\n"..
		 "\t\tyou'll tell me how\n"..
		 "\t\tto comeback home."..
		 text_to_wait..
		 "\n\n"..
" al: \tseems fair.",
--2
" al: \tyou have to talk with\n"..
		 "\t\tthe chief engineer."..
		 text_to_wait..
		 "\n\n"..
" you: \twhere is him?"..
		 text_to_wait..
		 "\n\n"..
" al: \tthat's another game.",
--3
" you: \twhere is the\n"..
		 "\t\tchief engineer?"..
		 text_to_wait..
		 "\n\n"..
" al: \ton the bridge.\n"..
		 "\t\tbut i won't let\n"..
		 "\t\tyou leave."..
		 text_to_wait..
		 "\n\n"..
" you: \tif i beat you once\n"..
   "\t\tmore you will.",
--4
" bo: \tmust stop you.\n"..
		 "\t\tlose, face the\n"..
		 "\t\texperiment."..
		 text_to_wait..
		 "\n\n"..
" you: \tif i win, do\n"..
   "\t\twhat i ask.",
--5
" you: \tdon't stop me.\n"..
"\t\ti need to pass\n"..
"\t\tthe door"..
   text_to_wait..
		 "\n\n"..
" bo: \tdoor not open\n"..
		 text_to_wait..
		 "\n\n"..
" you: \tlooks like\n"..
			"\t\tit's time to play...",
--6
" you: \twhere is the\n"..
			"\t\tchief engineer?"..
   text_to_wait..
		 "\n\n"..
" bo: \tcan let you there\n"..
			"\t\tif i loose"..
		 text_to_wait..
		 "\n\n"..
" you: \tthis is insane...\n",
--7
" ed: \tso, you want comeback\n"..
"\t\thome?"..
   text_to_wait..
		 "\n\n"..
" you: \tyes."..
   text_to_wait..
		 "\n\n"..
" ed: \tbeat me to know\n"..
		"\t\tthe answer.",
--8
" ed: \tyou'll need the\n"..
"\t\tship."..
   text_to_wait..
		 "\n\n"..
" you: \tcool, where is it?"..
   text_to_wait..
		 "\n\n"..
" ed: \tthat information\n"..
		"\t\thas a price.",
--9
" ed: \tship is at the\n"..
"\t\tdock but you don't\n"..
"\t\tknow how to use it."..
   text_to_wait..
		 "\n\n"..
" you: \tif i win this\n"..
"\t\tlast match set\n"..
"\t\tthe autopilot.\n"..
"\t\ti need leave this\n"..
"\t\tplace..."
}

user_positions={
"init",
"hand",
"debuffs",
"bag"
}

deck={
	{move=0,value=1},
	{move=0,value=2},
	{move=0,value=3},
	{move=1,value=1},
	{move=1,value=2},
	{move=1,value=3},
	{move=2,value=1},
	{move=2,value=2},
	{move=2,value=3}
}

move={
"stone",
"scissors",
"paper"
}

powerups={
"discard",
"lives",
"remove_debuff",
"power",
"bomb",
"shield"
}

powerups_probs={
--discard
75,
--lives
100,
--remove_debuff
50,
--power
30,
--bomb
100,
--shield
100
}

powerups_texts={
--1
 {"+1 discard",
 "gain 1 per round"},
--2
 {"live potion",
 "gain 2 lives (max 9)"},
--3
 {"stop",
 "remove enemy effect"},
--4
 {"power",
 "+1 in card strenght"},
--5
 {"bomb",
 "-2 to enemy life"},
--6
 {"shield",
 "immune for 1 hit\n"}
}

defuffs_texts={
--1
"nothing\n\n"..
 "play free",
--2
"avoid losing\n\n"..
 "winning move can not be \n"
 .."played",
--3
"shield\n\n"..
	"enemy can not lose lifes",
--4
"spines\n\n"..
	"if you win\n"..
	"you will lose 1 live",
--5
"powerless\n\n"..
	"your cards\n"..
	"make -1 damage",
--6
"no discards\n\n"..
	"you cannot use\n"
	.."discard action\n"
}

enemies = {
	[1] = {
	 name="al",
		mask=0,
		face=0,
		force=1,
		debuffs={1,3,5},
		debuffs_probs={75,30,15},
		_map=1,
		text=dialogs[1]
		},
	[2] = {
	 name="al",
		mask=0,
		face=32,
		force=2,
		debuffs={1,3,4,5},
		debuffs_probs={50,50,25,25},
		_map=1,
		text=dialogs[2]
	},
	[3] = {
	 name="al",
		mask=0,
		face=64,
		force=3,
		debuffs={1,3,4,5},
		debuffs_probs={30,50,30,30},
		_map=1,
		text=dialogs[3]
	},
	[4] = {
	 name="bo",
		mask=32,
		face=0,
		force=3,
		debuffs={1,3,4,5,6},
		debuffs_probs={25,50,50,75,75},
		_map=2,
		text=dialogs[4]
	},
	[5] = {
	 name="bo",
		mask=32,
		face=32,
		force=3,
		debuffs={1,3,4,5,6},
		debuffs_probs={20,40,50,75,60},
		_map=2,
		text=dialogs[5]
	},
	[6] = {
	 name="bo",
		mask=32,
		face=64,
		force=5,
		debuffs={1,2,3,4,5,6},
		debuffs_probs={50,25,40,40,75,75},
		_map=2,
		text=dialogs[6]
	},
	[7] = {
	 name="ed",
		mask=64,
		face=0,
		force=5,
		debuffs={2,3,4,5,6},
		debuffs_probs={30,50,25,75,75},
		_map=3,
		text=dialogs[7]
	},
	[8] = {
	 name="ed",
		mask=64,
		face=32,
		force=5,
		debuffs={2,3,4,5,6},
		debuffs_probs={75,40,25,50,50},
		_map=3,
		text=dialogs[8]
	},
	[9] = {
	 name="ed",
		mask=64,
		face=64,
		force=9,
		debuffs={2,3,4,5,6},
		debuffs_probs={100,50,20,20,10},
		_map=3,
		text=dialogs[9]
	}
}

--sprites
move_sprite={0,2,4}

debuffs_sprites={160,162,164,166,168,170}

powerups_sprites={144,145,146,147,148,149}

--sfx
effects_sfx={
card_move=0,
lose_lifes=2,
enemy_damage=1,
not_allowed=3,
dicard=4,
shield=5,
liveup=6,
write=7,
walk=8,
ship_in=9,
ship_out=10,
beam=11,
jump=13,
user_shield=14
}

init_text=
"\n"..
"\tabducted.\n"..
"                  \n"..
"\tneed you for an experiment\n"..
"\t-and it has to be voluntary.\n"..
"                  \n"..
"\tso they made a deal:\n"..
"\tplay a game.\n"..
"                  \n"..
"\twin, and get whatever you\n"..
"\twant. lose, and you're done.\n"..
"                  \n"..
"\tfunny thing is,\n"..
"\tyou know this game.\n"..
"\t                                                 \n"..
"\talmost.\n"..
"\t\n"
-->8
--load finishedgame scene
function finishedscene()
 cls(0)
 if(current_enemy==#enemies and still_alive) then
  winanim()
 elseif(still_alive) then
 	if(btnp(button_down) and poweupselected <3) then
 	 poweupselected+=1
 	 end
 	if(btnp(button_up) and poweupselected >1) then
 	 poweupselected-=1
 	 end
 	drawselectpowerup()
 else
 	endanim()
 	if(btnp(button_secondary))then
			screen="menu"
		end
 end
end

-- endanim
function endanim()
  local current_music=stat(24)
  if(current_music!=2) then
  	music(2)
  	end
  local moveanim=(flr(time()*2) % 4)
  if(moveanim>2) then
   moveanim=(moveanim-4)*-1
  end
  local anim_y = 39 + moveanim
  spr(202,80,40,2,4)
  spr(206,80,anim_y,2,4)
  print("you lost...",35,64,7)
 	print(button_accept_s.." restart?",42,110)
end

-- load winanim
win_anim_step="init"

function winanim()
cls(0)
if win_anim_step=="text" then
 local current_music=stat(24)
 if(current_music!=1) then
  	music(1)
  end
 spr(14,56,52,2,4)
 print("you won",50,40,7)
 end
if(win_anim_step!="text") then
 map(48,0,0,0,16,16)
 end
print("🅾️ skip",1,123,7)

local shipin_timer=getanimtimer("shipin")
local left_timer=getanimtimer("left")
local goout_timer=getanimtimer("goout")
local jumping_timer=getanimtimer("jumping")

--timers
if jumping_timer==nil and win_anim_step=="jumping" then
 win_anim_step="text"
 end
if goout_timer==nil and win_anim_step=="goout" then
 add(animations,{timer=64,name="jumping"})
 win_anim_step="jumping"
 end
if left_timer==nil and win_anim_step=="left" then
 add(animations,{timer=64,name="goout"})
 win_anim_step="goout"
 end
if shipin_timer==nil and win_anim_step=="shipin" then
 add(animations,{timer=64,name="left"})
 win_anim_step="left"
 end
if shipin_timer==nil and win_anim_step=="init" then
 add(animations,{timer=64,name="shipin"})
 win_anim_step="shipin"
 end

--shipin 
if shipin_timer!=nil and win_anim_step=="shipin" then
 ship_in(shipin_timer)
 end
 
--left
if left_timer!=nil and win_anim_step=="left" then
 beam(left_timer)
 if(left_timer<50) then
  spr(134,61,64)
  end
 ship_in(0)
 end
 
--goout
if goout_timer!=nil and win_anim_step=="goout" then
 spr(134,61,64)
 ship_out(goout_timer)
 end

--jumping
if jumping_timer!=nil and win_anim_step=="jumping" then
 local local_timer = jumping_timer%32
 if local_timer>16 then
  local y_jump = 8-(32-local_timer)
  if y_jump<0 then
   y_jump=y_jump*-1
   end
  if(y_jump==0) then
   sfx(effects_sfx["jump"])
   end
  spr(136,61,56+y_jump)
 else
  spr(134,61,64)
  end
 end
 

end
-->8
-- load infoscene
function showinfo(text)
cls(0)
print(text,10,60)
end

-- loadenemydialog
function loadenemydialog()
cls(0)
local	x=48
local	y=10
local timer=getanimtimer("dialogtext")
local text = enemies[current_enemy].text
sspr(enemies[current_enemy].mask,32,32,16,x,y,32,16)
sspr(enemies[current_enemy].face,48,32,16,x,y+16,32,16)
--spr(64,48,10,4,2)
--spr(96,48,26,4,2)
if(skip_enemy_dialog==false and timer==nil) then
 add(animations,{timer=#text,name="dialogtext"})	
	end
if(not skip_enemy_dialog) then
 print("🅾️ skip",1,123,7)
 end
if(skip_enemy_dialog) then
	removeanim("dialogtext")
 print("🅾️ play",1,123,7)
 end
if(timer==1) then
	skip_enemy_dialog=true
	end
printtext(text)
end

function printtext(text)
local timer=getanimtimer("dialogtext")
local text_size = #text
if(timer!=nil and not skip_enemy_dialog) then
 text_size = #text-timer
 if(timer%2==0) then
  if(sub(text,text_size,text_size)!=" ") then
   sfx(effects_sfx["write"])
   end
  end
	end
 print(sub(text,1,text_size),0,45)
end
-->8
-- load introanim
intro_step="init"

function introanim()
cls(0)
if intro_step=="text" then
 printintrotext(init_text)
 end
if(intro_step!="text") then
 map(48,0,0,0,16,16)
 end
print("🅾️ skip",1,123,7)
local walking_timer=getanimtimer("walking")
local abducting_timer=getanimtimer("abducting")
local goout_timer=getanimtimer("goout")

--timers
if goout_timer==nil and intro_step=="goout" then
 add(animations,{timer=#init_text,name="text"})
 intro_step="text"
 end
if abducting_timer==nil and intro_step=="abducting" then
 add(animations,{timer=64,name="goout"})
 intro_step="goout"
 end
if walking_timer==nil and intro_step=="walking" then
 add(animations,{timer=64,name="abducting"})
 intro_step="abducting"
 end
if walking_timer==nil and intro_step=="init" then
 add(animations,{timer=64,name="walking"})
 intro_step="walking"
 end
 
--walking 
if walking_timer!=nil and intro_step=="walking" then
 walking(walking_timer)
 ship_in(walking_timer)
 end
 
--abducting
if abducting_timer!=nil and intro_step=="abducting" then
 beam(abducting_timer)
 p_abducting(abducting_timer)
 ship_in(0)
 end
 
--goout
if goout_timer!=nil and intro_step=="goout" then
 ship_out(goout_timer)
 end

end

function walking(position)
 local local_x=61-position
 if (position%4 == 1) then 
  sfx(effects_sfx["walk"])
 end
 local sprs={134,135,136}
 spr(sprs[(local_x%3)+1],local_x,64)
 end
 
function p_abducting(timer)
 local local_h=0
 if(timer<45) then
  local_h=-45+(timer)
  end
 local local_x=61
 local local_y=64+local_h
 spr(
  134,
  local_x,
  local_y)
 end
 
function ship_in(timer)
 local local_x=48-timer*2
 local local_y=15-timer/4
 if(timer==48) then
  sfx(effects_sfx["ship_in"])
  end
 if(timer<48) then
  spr(140,local_x,local_y,4,2)
 	end
 end
 
function ship_out(timer)
 local local_x=48+(63-timer)
 local local_y=15-(63-timer)/4
 if timer == 63 then
  sfx(effects_sfx["ship_out"])
  end
 spr(140,local_x,local_y,4,2)
 end

function beam(timer)
 local pixels_beam_down=0
 if timer == 50 then
  sfx(effects_sfx["beam"])
  end
 if(timer>50) then
  pixels_beam_down=(timer-50)*4
  end
 if(timer<40) then
  pixels_beam_down=40-timer
  end
 local local_x=61-(timer%4)/2
 local local_w=7+timer%4
 local local_y=25
 local local_h=47-pixels_beam_down
 rectfill(
  local_x,
  local_y,
  local_x+local_w,
  local_y+local_h,
  9)
 
 end

function printintrotext(text)
local timer=getanimtimer("text")
local text_size = #text
if timer!=nil then
 text_size = #text-timer
 if(timer%2==0) then
  if(sub(text,text_size,text_size)!=" ") then
   sfx(effects_sfx["write"])
   end
  end
	end
 print(sub(text,1,text_size),0,0)
end
__gfx__
bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb77777777bbbbbb000000000000bbbbbbbbb00bbbbbbbbbbbbbbbbbbbbbbbb00000000000000b
bbbbbbbbbbbbbbbbbbbbb0bbb0bbbbbbbbbbbbb0bbbbbbbbbbb7777777777bbbb00ee000000ee00bbbbbbb0880bbbbbbbbbb11011011bbbb0049979999944400
bbbbbb00b00bbbbbbbbbbc0bbcbbbbbbbbbbb00c00bbbbbbbb777777777777bb00eeee0000eeee00bbbbbb0880bbbbbbbb10dd1dd1dd1bbb0404444444000090
bbbb001c0cc0bbbbbbbbbc0b0cbbbbbbbbbb0c010c0bbbbbbb777777777777bb0eeeeee00eeeeee0bbbbb088880bbbbbb110dd1dd1dd1bbb0049779999444900
bbb0cc0c1cc0bbbbbbbbb1cb0cbbbbbbbbb00101010bbbbbbb777777777777bb0eeeeeeeeeeeeee0bbbbb088880bbbbbb110111111111bbbb04977799994490b
bbb0cc0c1cc0bbbbbbbbb0c0c0bbbbbbbb0c0101010bbbbbbb777777777777bb0eeeeeeeeeeeeee0bbbb08888880bbbbb110110110110bbbb04977799994490b
bbb0cccc0000bbbbbbbbb010c0bbbbbbbb010101010b0bbbbb777777777777bb0eeeeeeeeeeeeee0bbb0888888880bbbb000000ddddd1bbbb04977799994490b
bbb00ccc0ccc0bbbbbbb0c011cbbbbbbbb010ccccc0c1bbbbb777777777777bb0eeeeeeeeeeeeee0bbb0888888880bbbb0111101ddddd1bbb04977799994490b
bbb01000001c0bbbbbbb01c0ccbbbbbbbb01cccccccc0bbbbb777777777777bb0eeeeeeeeeeeeee0bb088888888880bbb01dddd0001dd1bbb04977799994490b
bbb01ccccccc0bbbbbbb0c011cbbbbbbbbb0ccccccc0bbbbbb777777777777bb00eeeeeeeeeeee00bb088888888880bbb01dddd111ddd1bbb04977799994490b
bbb011ccccc0bbbbbbbb011cccbbbbbbbbb0cccccc10bbbbbb777777777777bb000eeeeeeeeee000bb088888888880bbb01dddddddddd1bbb04977799994490b
bbbb0111110bbbbbbbbb01ccc0bbbbbbbbbb0cccc10bbbbbbb777777777777bb0000eeeeeeee0000bb088888888880bbb01ddddddddd10bbb04977799994490b
bbbb0ccccc0bbbbbbbbbb01110bbbbbbbbbbb0ccc0bbbbbbbb777777777777bb00000eeeeee00000bb088888888880bbbb01111111110bbbb04977999994490b
bbbb000000bbbbbbbbbbb00000bbbbbbbbbbb01110bbbbbbbb777777777777bb000000eeee000000bbb0888888880bbbbbb000000000bbbbb04977999994490b
bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb00000bbbbbbbbb7777777777bbbb000000ee000000bbbbb08888880bbbbbbbbbbbbbbbbbbbbb04997999994440b
bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb77777777bbbbbb000000000000bbbbbbb000000bbbbbbbbbbbbbbbbbbbbbbb049799994440bb
000000006555555622222222b00bb00bbbbbbbbb00000000bbbb77777777bbbbbbbb77777777bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb049999994440bb
444499f4565555652111111c08800880bbbaabbb00000000bbb7777777777bbbbbb7777777777bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb004999944400bb
44444444556556552111111c08888880bbaaaabb00000000bb777777777777bbbb777777777777bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb004499944400bb
44444444555555552111111c08888880baaaaaab00000000bb777777777777bbbb777777777777bbbbbbbbbbbbbbbbbbbbbbb000000bbbbbbbb0044444400bbb
00000000555555552111111c08888880aaaaaaaa00000000bb777777777777bbbb778777777877bbbbbbbb888bbbbbbbbbbb07f4fff0bbbbbbbb00444400bbbb
44444444556556552111111cb088880bbbbbbbbb00000000bb777777777777bbbb777877778777bbbbbbb88888bbbbbbbbb07f4feeef0bbbbbbbb000000bbbbb
f9944444565555652111111cbb0880bbbbbbbbbb00000000bb777771177777bbbb777787787777bbbbbb8887888bbbbbbb07f47eeffef0bbbbbbb049940bbbbb
44444444655555562cccccccbbb00bbbbbbbbbbb00000000bb77771cc17777bbbb777778877777bbbbb888878888bbbbbb0f47effeffe0bbbbbbb049940bbbbb
00000000000000000000000066666666b111111b00000000bb77771cc17777bbbb777778877777bbbbb888878888bbbbbb0f4fefffeee0bbbbbbbb0000bbbbbb
0000000000000000000000006666666611dddd1100000000bb777771177777bbbb777787787777bbbbb888888888bbbbbb0e4eeeeee440bbbbbbb099990bbbbb
000000000000000000000000666666661dc77cd100000000bb777777777777bbbb777877778777bbbbbb8887888bbbbbbbb00eeeee4e0bbbbbbbb044440bbbbb
000000000000000000000000666666661d7777d100000000bb777777777777bbbb778777777877bbbbbbb88888bbbbbbbbbbb0000000bbbbbbbbbb0000bbbbbb
000000000000000000000000666666661d7777d100000000bb777777777777bbbb777777777777bbbbbbbb888bbbbbbbbbbbbbbbbbbbbbbbbbbb00494400bbbb
000000000000000000000000666666661dc77cd100000000bb777777777777bbbb777777777777bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb004979944900bb
0000000000000000000000006666666611dddd1100000000bbb7777777777bbbbbb7777777777bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb04997999944490b
00000000000000000000000066666666b111111b00000000bbbb77777777bbbbbbbb77777777bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb00000000000000b
bbb0000000000bbbbbbbbbbbbbb000bbbbbbbbbbbbb0000000000bbbbbbbbbbbbbbbbbbbbbb0000000000bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb0ccccccccccc
bbb00000000000bbbb000000000000bbbbbbbbbbbbb0000000000bbbbbbbbbbbbbbbbbb0000cccccccccc000bbbbbbbbbbbbbbbbbbbbbbbbbbbb0ccccccccccc
000bb00000000000000000000000bbbbbbbbbbbb0005555555555000bbbbbbbbb88bbb011ccccccccccccc110bbbb88bbbbbbbbbbbbbbbbbbbb0cccccccccccc
000bb000000000011000000000000000bbbbbbbb0005655666665000bbbbbbbbb88bbb011ccccccccccccc110bbbb88bbbbbbbbbbbbbbbbbbbb0cccccccccccc
bb000000000000011000000000000000bbbbbb00665565566656566600bbbbbbb00bbb0cc1ccccccccccc1cc0bbbb00bbbbbbbbbbbbbbbbbbb0c1ccccccccccc
000000000000000110000000000000bbbbbbbb00665566666666566600bbbbbbb00bbb0cc1ccccccccccc1cc0bbbb00bbbbbbbbbbbbbbbbbbb0cc1cccccccccc
00000000000000000000000000000000bbbb005666556666666656666500bbbbb00b00000000000000000000000bb00bbbbbbbbbbbbbbbbbb0cccc1ccccccccc
b0000000000000000000000000000000bbbb005666556556665656666500bbbbb000000000000000000000000000000bbbbbbbbb000bbbbbb0ccccc1cccccccc
b00000000000000110000000000000bbbbbb005566556556666656655500bbbb000d001ddddd6776ddddddddd110d000bbbbbb00ccc0bbbbb0cccccc1ccccccc
bb000000dddddd0110dddddd000000bbbb0055555000005555000005555500bb00dd011dddd6776dddddddd00000dd00bbbbb0cccccc0bbbb0cccccccccccccc
bb0000ddcccccc0000ccccccdd0000bbbb0055550000005555000000555500bb001101dddd6776ddddddd000a0001100bbbb0cccc77cc0bbb0cccccccccccccc
b00000ccccccccddddcccccccc00000bbb0055500ddddd0000ddddd0055500bb001101ddd6776dddddddd00000001100bbb01ccc7777c0bbb0cccccccccccccc
000000ccc7777cccccc7777ccc00000000605550c7777c0000c7777c05550600b00101dd6776ddd00dddd0080030100bbbb01ccc777cc0bbb0cccccccccccccc
0c00ddccc7007cccccc7007cccdd00c006705550c7007cddddc7007c05550760bbb001dd776ddd0cc0ddd00000000bbbbbb01cccccccc0bbb0cccccccccccccc
0c00ccccc7007cccccc7007ccccc00c006605550c7007cccccc7007c05550660bbb00111111110cccc01111111100bbbbbb01ccccccc10bbb0cccccccccccccc
0c00ccccc7777cccccc7777ccccc00c006605550c7777cccccc7777c05550660bbbbb000000000cccc000000000bbbbbbbb011cccccc00bbb0cccccccccccccc
bbb0cccccccccccccccccccccccc0bbbbbb0cccccccccccccccccccccccc0bbbbbb0cccccccccccccccccccccccc0bbbbbbb011cccc10bbbccccccccccc0bbbb
bbb0c0000cccccccccccccc0000c0bbbbbb0cccccccccccccccccccccccc0bbbbbb0ccccccc0000000000ccccccc0bbbbbb0111ddd1c0bbbccccccccccc0bbbb
bbb0c00e00cccccccccccc00e00c0bbbbbb0cccccccccccccccccccccccc0bbbbbb0ccccc000777777770000cccc0bbbbbb01dd111c70bbbcccccccccccc0bbb
bbb0c007700cccccccccc007700c0bbbbbb0ccccc00000000000000ccccc0bbbbbb0ccc000777000000778000ccc0bbbbbb01ccc1cc70bbbcccccccccccc0bbb
bbb0c007770000ccccc00077700c0bbbbbb0cccc00e0ee0ee0ee0e00cccc0bbbbbb0cc00777000000000078800cc0bbbbbb01c7cdcc70bbbccccccccccc1c0bb
bbb0c0007777700000007777000c0bbbbbb0cccc0070770770770700cccc0bbbbbb0cc007700cccccccc007800cc0bbbbbb0017cdccc0bbbcccccccccc1cc0bb
bbb0ccc000777777777777000ccc0bbbbbb0cccc0070770770770700cccc0bbbbbb0cc00000cccccccccc00000cc0bbbbbbb01ccdccc0bbbccccccccc1cccc0b
bbbb00cc0000777777770000cc00bbbbbbbb00cc0070770770770700cc00bbbbbbbb00cc00cccccccccccc0ccc00bbbbbbbb0d1cdcc0bbbbcccccccc1ccccc0b
bbbb00cccc000000000000cccc00bbbbbbbb00cc00e0ee0ee0ee0e00cc00bbbbbbbb00cccccccccccccccccccc00bbbbbbbb0d1cdcc0bbbbccccccc1cccccc0b
bbbb00dccccc00000000cccccd00bbbbbbbb00dcc00000000000000ccd00bbbbbbbb00dccccccccccccccccccd00bbbbbbbb0dccdcc0bbbbcccccccccccccc0b
bbbbbb00cccccccccccccccc00bbbbbbbbbbbb00cccccccccccccccc00bbbbbbbbbbbb00cccccccccccccccc00bbbbbbbbbb0111dccc00bbcccccccccccccc0b
bbbbbb00dccccccccccccccd00bbbbbbbbbbbb00dccccccccccccccd00bbbbbbbbbbbb00dccccccccccccccd00bbbbbbbbbb0d1ddddccc0bcccccccccccccc0b
bbbbbbbb000cccccccccc000bbbbbbbbbbbbbbbb000cccccccccc000bbbbbbbbbbbbbbbb000cccccccccc000bbbbbbbbbbbb0dd1111ddcc0cccccccccccccc0b
bbbbbbbb000dccccccccd000bbbbbbbbbbbbbbbb000dccccccccd000bbbbbbbbbbbbbbbb000dccccccccd000bbbbbbbbbbbbb01dddddddd0cccccccccccccc0b
bbbbbbbbbbb0000000000bbbbbbbbbbbbbbbbbbbbbb0000000000bbbbbbbbbbbbbbbbbbbbbb0000000000bbbbbbbbbbbbbbbbb0011111110cccccccccccccc0b
bbbbbbbbbbb0000000000bbbbbbbbbbbbbbbbbbbbbb0000000000bbbbbbbbbbbbbbbbbbbbbb0000000000bbbbbbbbbbbbbbbbbb000000000cccccccccccccc0b
bbbbbbbbbbb66bbb0000000000000000bbbbbbbbbbb66bbbbbbbbbbbbbbbbbbbbbbbbbbbbbb66bbb0000000000000000bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb
bbbb00bbbb6bb6bb00000000000000000000000000000000bbbeebbbbbbeebbbbbbeebbb000000000000000000000000bbbbbbbbbbb1111111111bbbbbbbbbbb
bbbbb0bbbbbbb6bb00000000000000000000000000000000bbbeebbbbbbeebbbbbbeebbb000000000000000000000000bbbbbbbbbb111111111111bbbbbbbbbb
bb0bb0bbb555555b00000000000000000000000000000000bbbebbbbbbbebbbbbbbebbbb000000000000000000000000bbbbbbbbb11111111111111bbbbbbbbb
b000b0bbb55bb55b00000000000000000000000000000000bbeeebbbbbbebbbbbbbebbbb000000000000000000000000bbbbbbbb1111111111111111bbbbbbbb
bb0bb0bbb55aa55b00000000000000000000000000000000bbbebbbbbbbebbbbbbbebbbb000000000000000000000000bbbbbbbb1111111111111111bbbbbbbb
bbbb000bb555555b00000000000000000000000000000000bbebebbbbbbebbbbbbbebbbb000000000000000000000000bbbbbbb555555555555555555bbbbbbb
bbbbbbbbbbbbbbbb00000000000000000000000000000000bebbbebbbbebebbbbbbebbbb000000000000000000000000bbb55555525555522555552555555bbb
bbb88bbbb000000bbb8888bbbb8888bbbbbbb8bb1111111166666666666666665555555500000000cccccccc00000000b555555525555552255555525555555b
b888888bb088880bb888888bb888008bbbbb6bbb1dddccc16aa66aa66aa66aa65555555500777700cccccccc0000000055555552555555522555555525555555
bb8bb8bbbb0880bb8888888888088088bbb67bbb1dddccc16aa66aa66aa66aa65555555500000000cccccccc0000000055555525555555522555555552555555
bb8bb8bbb008800b8877778880008088bb7007bb1cccddd166666666666666665555555500000000cccccccc00000000b555555555555552255555555555555b
bb8bb8bb088888808877778888088088b707007b11ccdd1166666666666666665555555577777777cccccccc00000000bbb55555555555555555555555555bbb
bb8bb8bb088888808888888888880008b700007bb11cd11b6aa66aa6666666665555555500000000cccccccc00000000bbbbbbb555555555555555555bbbbbbb
bb8888bbb088880bb888888bb888888bbb7007bbbb1111bb6aa66aa6666446665555555500777700cccccccc00000000bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb
bbbbbbbbbb0000bbbb8888bbbb8888bbbbb77bbbbbb11bbb66666666666446665555555500000000cccccccc00000000bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb
bbbbbbbbbbbbbbbbbbbbbbbbbbbbbb8bbb00000000000bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb000bbb8b00000000000000000000000000000000
bbbbbbbbbbbbbbbbbbbbbbbbbbbbb888b0777666666660bbbbb75bbb75bbb75bbbbbbbbbbbbbbbbbbbbbbbb00000b88800000000000000000000000000000000
bbbbbbbbbbbbbbbbbbbbbbbbbbbb888bb0769944444460bbbbb75bbb75bbb75bbbbbb00000bbbbbbbb0bbbb00000888b00000000000000000000000000000000
bbbbbbbbbbbbbbbbbbbbbbbbbbb888bb076999444444460bbbb75bbb75bbb75bbbbb0888880bbbbbbb0bbbb0000888bb00000000000000000000000000000000
bbbbbbbbbbbbbbbbbbbbbbbbbb888bbb079994494444460bbbb75bbb75bbb75bbbb088800880bbbbbb0bbbb000888bbb00000000000000000000000000000000
888888888888888bbbbbbbbbb888bbbb079949944444460bbb765bb765bb765bbb08888808880bbb0b0b0bbb0888bbbb00000000000000000000000000000000
888888888888888bbbbbbbbb888bbbbb079944444444460bbb765bb765bb765bbb08888808880bbbb000bbbb888bbbbb00000000000000000000000000000000
888888888888888bbbbbbbb888bbbbbb077944444444460bbb765bb765bb765bbb08000808880bbbbb0bbbb888bbbbbb00000000000000000000000000000000
888888888888888bbbbbbb888bbbbbbbb0799494444460bbbb765bb765bb765bbb08888808880bbbbbbbbb888bbbbbbb00000000000000000000000000000000
888888888888888bbbbbb888bbbbbbbbbb07949444460bbbb7665b7665b7665bbb08888000880bbbbbbbb88800bbbbbb00000000000000000000000000000000
bbbbbbbbbbbbbbbbbbbb888bbbbbbbbbbb07994444460bbbb7665b7665b7665bbbb088888880bbbbbbbb88800000bbbb00000000000000000000000000000000
bbbbbbbbbbbbbbbbbbb888bbbbbbbbbbbbb079444460bbbbb7665b7665b7665bbbbb0888880bbbbbbbb888b0bb0bbbbb00000000000000000000000000000000
bbbbbbbbbbbbbbbbbb888bbbbbbbbbbbbbb079944460bbbbb7665b7665b7665bbbbbb00000bbbbbbbb888bb0bb0bbbbb00000000000000000000000000000000
bbbbbbbbbbbbbbbbb888bbbbbbbbbbbbbbbb0769460bbbbbb7665b7665b7665bbbbbbbbbbbbbbbbbb888bbb0bb0bbbbb00000000000000000000000000000000
bbbbbbbbbbbbbbbb888bbbbbbbbbbbbbbbbbb06660bbbbbbb7665b7665b7665bbbbbbbbbbbbbbbbb888bbbb0bb0bbbbb00000000000000000000000000000000
bbbbbbbbbbbbbbbbb8bbbbbbbbbbbbbbbbbbbb000bbbbbbbb7775b7775b7775bbbbbbbbbbbbbbbbbb8bbbbb0000bbbbb00000000000000000000000000000000
bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb0000bbbb0000bbbb0000bbbb0000bbbbb0000000000bbbbbb0000000000bbbb00000000000000bbbbbbbbbbbbbbbbb
bbbbbbbbbbbbbbb00bbbbbbbbbbbbbbbb033330bb088880bb055550bb000000bbb088888888880bbbb0cccccccccc0bb0446644664466440bbbbbbbbbbbbbbbb
bbbbbbbbbbbb000cc000bbbbbbbbbbbb03333370087887800555555000700700bb088e8888e880bbb0cccccccccccc0b041661166aa66a40bbbbbbbbbbbbbbbb
bbbbbbbbbbb0cc0cc0cc00bbbbbbbbbb03333730088778800556655000770700b088ee8ee8ee880b0cccccccccccccc0041661166aa66a40bbbbbbbbbbbbbbbb
bbbbbbbbb000cc0cc0cc0c0bbbbbbbbb03737330088778800556655000707700b08888e88e88880b0cccccccccccccc00416611661a66a40bbbbbbbbeeeebbbb
bbbbbbbb0cc0cc0c10cc0c0bbbbbbbbb03373330087887800555555000700700b08888e88e88880b0cccccccccccccc00416611661166a40bbbbbbbbeeeebbbb
bbbbbbb00cccc10c10cc0c10bbbbbbbbb033330bb088880bb055550bb000000bb08888e88e88880b0cccccccccccccc00416611661166140bbbbbbbee11eebbb
bbbbbbb0cc00c10c10cc0c10bbbbbbbbbb0000bbbb0000bbbb0000bbbb0000bbb08888e88e88880b0cccccccccccccc00416611661166140bbbbbbbeeeeeebbb
bbbbbbb0ccc0000000000c10bbbbbbbb00000000000000000000000000000000b088ee8ee8ee880b0cccccccccccccc00416611661166140bbbbbbe1eeee1bbb
bbbbbbbb0cccccc100cccc10bbbbbbbb00000000000000000000000000000000b0888e8888e8880b0cccccccccccccc00416611661166140bbbbbee11ee1bbbb
bbbbbbbb00cccccc0ccccc0bbbbbbbbb00000000000000000000000000000000b08888888888880b0cccccccccccccc00416611661166140bbbbbeee1111bbbb
bbbbbbbbb10ccccc0cccc10bbbbbbbbb00000000000000000000000000000000b00000000000000b0cccccccccccccc00416611661166140bbbbeeeeebbbbbbb
bbbbbbbbbb00ccc010cc00bbbbbbbbbb00000000000000000000000000000000b05555555555550b0cccccccccccccc00416611661166140bbbbeeeeebbbbbbb
bbbbbbb00bb0000ccc000bbbb0bbbbbb0000000000000000000000000000000005555555555555500cccccccccccccc00416611661166140bbbbeeeeebbbbbbb
bbbb00b1c0b0cccccccc0bbb1c0bbbbb0000000000000000000000000000000005555555555555500cccccccccccccc00446644664466440bbbbeeeeeeeebbbb
bbb0c101c100000000000bb1cc0bb00b0000000000000000000000000000000005555555555555500cccccccccccccc0b00000000000000bbbbbeeeeeeeeebbb
bbb0cc00cc0bbbbbbbbbbb0cc0bb1c0b2222322222232222bbbbbbb8bbbbbbbb55555555555555550cccccccccccccc04444444033434440bbbbee1eeeee1bbb
b0c00cc01c0bbbbbbbbbb01c0bb0cc0b2222333333332222bbbbbb888bbbbbbb55dddddddddddd550cccccccccccccc04434444044443430bbbbeee11111bbbb
b0cc00c10ccbbb00bbbbb0cc0b0cc0bb2223333333333222bbbbb66666bbbbbb5dd6666666666dd50cccccccccccccc04344444044444340bbbbeeeeebbbbbbb
b01cc0cc0cc0b0cc0bb001c000cc0bbb2233311111133322bbbb6666666bbbbb5d666666666666d50cccccccccccccc00000000000000000bbbbeeeeebbbbbbb
bb01cc0cccc101c10b0cc0100cc0bbbb3333111111113333bbbb6661166bbbbb5d666666666666d50cccccccccccccc04440443444404444bbbbeeeeebbbbbbb
b0c00ccccccc1cc0b0c1cc01cc0bbbbb2331111111111332bbbb6661166bbbbb5d666666666666d50cccccccccccccc04330443444404344bbbbeeeeeeebbbbb
bb0c10cccc11cc10b0cc0cc001c0bbbb23311a1111111332bbbb6666666bbbbb5d666666666666d50cccccccccccccc04440434444403444bbbbeeeeeeee1bbb
bbb0ccccc11ccc0b0ccc10001cc0bbbb2331111111a11332bbbb6666666bbbbb5d666666666666d50cccccccccccccc00000000000000000bbb1ee1eeeee1bbb
bbbb0ccc111ccc0b0cccc10cc10c0bbb2331111111111332bbb666666666bbbb5d666666666666d50cccccccccccccc04344444044444440bbb1eee1eee11bbb
bbbbb0cccc1ccc0b0cccc01000cc0bbb2331111111111332bbb666666666bbbb5d666666666666d50cccccccccccccc04344444044444440bbb1eee1111bbbbb
bbbbbb0cccccc11001cc0cc0cc10bbbb233111a111111332bbb666666666bbbb5d666666666666d50cccccccccccccc04444444044444440bbb1ee1bbbbbbbbb
bbbbbbb0cccccc100ccccccc100bbbbb3333111111113333bbb666666666bbbb5d666666666666d50cccccccccccccc00000000000000000bbb1ee1bbbbbbbbb
bbbbbbbb01ccc00bb01cccc00bbbbbbb2233311111133322bbb666666666bbbb5d666666666666d50cccccccccccccc04440443344404444bbbb11bbbbbbbbbb
bbbbbbbbb0110bbbbb01100bbbbbbbbb2223333333333222bb55bb777bb55bbb5dd6666666666dd5b0cccccccccccc0b4440444444404444bbbbbbbbbbbbbbbb
bbbbbbbbbb00bbbbbbb000bbbbbbbbbb2222333333332222b555b77777b555bb55dddddddddddd55bb0cccccccccc0bb4440444444404444bbbbbbbbbbbbbbbb
bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb22223222222322225555bbbbbbb5555b5555555555555555bbb0000000000bbb0000000000000000bbbbbbbbbbbbbbbb
__label__
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000cccc00000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000cccc00000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000cccc00cccc00cccc00000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000cccc00cccc00cccc00000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000cccc00cccc00cccc00cc0000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000cccc00cccc00cccc00cc0000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000cccc00cccc00cc1100cccc00cc0000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000cccc00cccc00cc1100cccc00cc0000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000cccccccc1100cc1100cccc00cc1100000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000cccccccc1100cc1100cccc00cc1100000000000000000000000000000000000000000000000
000000000000000000000000000000000000000000000000000cccc0000cc1100cc1100cccc00cc1100000000000000000000000000000000000000000000000
000000000000000000000000000000000000000000000000000cccc0000cc1100cc1100cccc00cc1100000000000000000000000000000000000000000000000
000000000000000000000000000000000000000000000000000cccccc00000000000000000000cc1100000000000000000000000000000000000000000000000
000000000000000000000000000000000000000000000000000cccccc00000000000000000000cc1100000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000cccccccccccc110000cccccccc1100000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000cccccccccccc110000cccccccc1100000000000000000000000000000000000000000000000
0000000000000000000000000000000000000000000000000000000cccccccccccc00cccccccccc0000000000000000000000000000000000000000000000000
0000000000000000000000000000000000000000000000000000000cccccccccccc00cccccccccc0000000000000000000000000000000000000000000000000
000000000000000000000000000000000000000000000000000001100cccccccccc00cccccccc110000000000000000000000000000000000000000000000000
000000000000000000000000000000000000000000000000000001100cccccccccc00cccccccc110000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000cccccc001100cccc00000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000cccccc001100cccc00000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000cccccc000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000cccccc000000000000000000000000000000000000000000000000000000000
000000000000000000000000000000000000000000000000011cc000000cccccccccccccccc0000000011cc00000000000000000000000000000000000000000
000000000000000000000000000000000000000000000000011cc000000cccccccccccccccc0000000011cc00000000000000000000000000000000000000000
0000000000000000000000000000000000000000000cc110011cc110000000000000000000000000011cccc00000000000000000000000000000000000000000
0000000000000000000000000000000000000000000cc110011cc110000000000000000000000000011cccc00000000000000000000000000000000000000000
0000000000000000000000000000000000000000000cccc0000cccc00000000000000000000000000cccc00000011cc000000000000000000000000000000000
0000000000000000000000000000000000000000000cccc0000cccc00000000000000000000000000cccc00000011cc000000000000000000000000000000000
000000000000000000000000000000000000000cc0000cccc0011cc00000000000000000000000011cc00000000cccc000000000000000000000000000000000
000000000000000000000000000000000000000cc0000cccc0011cc00000000000000000000000011cc00000000cccc000000000000000000000000000000000
000000000000000000000000000000000000000cccc0000cc1100cccc0000000000000000000000cccc000000cccc00000000000000000000000000000000000
000000000000000000000000000000000000000cccc0000cc1100cccc0000000000000000000000cccc000000cccc00000000000000000000000000000000000
00000000000000000000000000000000000000011cccc00cccc00cccc000000cccc000000000011cc000000cccc0000000000000000000000000000000000000
00000000000000000000000000000000000000011cccc00cccc00cccc000000cccc000000000011cc000000cccc0000000000000000000000000000000000000
0000000000000000000000000000000000000000011cccc00cccccccc110011cc11000000cccc00110000cccc000000000000000000000000000000000000000
0000000000000000000000000000000000000000011cccc00cccccccc110011cc11000000cccc00110000cccc000000000000000000000000000000000000000
000000000000000000000000000000000000000cc0000cccccccccccccc11cccc000000cc11cccc0011cccc00000000000000000000000000000000000000000
000000000000000000000000000000000000000cc0000cccccccccccccc11cccc000000cc11cccc0011cccc00000000000000000000000000000000000000000
00000000000000000000000000000000000000000cc1100cccccccc1111cccc11000000cccc00cccc000011cc000000000000000000000000000000000000000
00000000000000000000000000000000000000000cc1100cccccccc1111cccc11000000cccc00cccc000011cc000000000000000000000000000000000000000
0000000000000000000000000000000000000000000cccccccccc1111cccccc000000cccccc1100000011cccc000000000000000000000000000000000000000
0000000000000000000000000000000000000000000cccccccccc1111cccccc000000cccccc1100000011cccc000000000000000000000000000000000000000
000000000000000000000000000000000000000000000cccccc111111cccccc000000cccccccc1100cccc1100cc0000000000000000000000000000000000000
000000000000000000000000000000000000000000000cccccc111111cccccc000000cccccccc1100cccc1100cc0000000000000000000000000000000000000
00000000000000000000000000000000000000000000000cccccccc11cccccc000000cccccccc0011000000cccc0000000000000000000000000000000000000
00000000000000000000000000000000000000000000000cccccccc11cccccc000000cccccccc0011000000cccc0000000000000000000000000000000000000
0000000000000000000000000000000000000000000000000cccccccccccc1111000011cccc00cccc00cccc11000000000000000000000000000000000000000
0000000000000000000000000000000000000000000000000cccccccccccc1111000011cccc00cccc00cccc11000000000000000000000000000000000000000
000000000000000000000000000000000000000000000000000cccccccccccc110000cccccccccccccc110000000000000000000000000000000000000000000
000000000000000000000000000000000000000000000000000cccccccccccc110000cccccccccccccc110000000000000000000000000000000000000000000
0000000000000000000000000000000000000000000000000000011cccccc000000000011cccccccc00000000000000000000000000000000000000000000000
0000000000000000000000000000000000000000000000000000011cccccc000000000011cccccccc00000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000001111000000000000001111000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000001111000000000000001111000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000

__map__
00000000000000000000000000cccd0000000000000000000000000000c8c90000000000000000000000000000e6e7009a9a9a9a9a9a9a9a9a9a9a9a9a9a9a9a00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000dcdd0000000000000000000000000000d8d90000000000000000000000000000f6f7009a9a9a9a9a9a9a9a9a9a9a9a9a9a9a9a00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
fdfdfdfdfdfdfdfcfdfdfdfdfdfdfdfde9e8e9e8e9e8e9e8e9e8e9e8e9e8e9e8e4e5e4e5e4e5e4e5e4e5e4e5e4e5e4e59a9a9a9a9a9a9a9a9a9a9a9a9a9a9a9a00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
fdfdedfdfdfdfdfdfdfdfdfdfdfdfdecf9f8f9f8f9f8f9f8f9f8f9f8f9f8f9f8f4f5f4f5f4f5f4f5f4f5f4f5f4f5f4f59a9a9a9a9a9a9a9a9a9a9a9a9a9a9a9a00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
fdfdfdfdfdfdfdfdfdfdfdfdfdfdfdfde8e9e8e9e8e9e8e9e8e9e8e9e8e9e8e9e4e5e4e5e4e5e4e5e4e5e4e5e4e5e4e5969a9a9a9a9a9a9a96969a9a9a9a969600000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
fdfdfdfdfdfdfdfdfdfdfdfdfdfdfdfdf8f9f8f9f8f9f8f9f8f9f8f9f8f9f8f9f4f5f4f5f4f5f4f5f4f5f4f5f4f5f4f596969a969a9a9a9a96969a969a9a969600000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
fdfdfdfdfdfdfdfdfdfdfdfdfdfdfdfde9e8e9e8e9e8e9e8e9e8e9e8e9e8e9e8e4e5e4e5e4e5e4e5e4e5e4e5e4e5e4e596969a969696969a96969a969696969600000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
fdecfdfdfdfdfdfdfdfdfdfdfdfdedfdf9f8f9f8f9f8f9f8f9f8f9f8f9f8f9f8f4f5f4f5f4f5f4f5f4f5f4f5f4f5f4f59796969797969696969796979697969700000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
fdfdfdfdfdfdfdfdfdfdfdfdfdfdfdfde8e9e8e9e8e9e8e9e8e9e8e9e8e9e8e9000000000000000000000000000000009898989898989898989898989898989800000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000009999999999999999999999999999999900000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
__sfx__
000100003a0503a0503a0503905039050390503905038050380503805000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00030000203501e3511c3511b3512a202292022720225202241022d3022b3021f20226302203021f3021d3021b302144021b30211402163020b202123020f4020e4020e4020c4020c4020c4020c4010c4010c001
0004000000000104500e4500d4500c4500b4500a4000840007400054000a6000a6000e6000a6000a6000a6000a6000a6000a6000a6000a6000a6000a600000000000000000000000000000000000000000000000
000200001f4001e4002b3002630021300073500735007350073500735007350104000f4000e4000d4000c4000c400000000000000000000000000000000000000000000000000000000000000000000000000000
00040000223501f3501b350143501f3001b30014300103000c3000930003300000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000500003c2703f26437252302422d632000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000200000b2500e25010250142501b25022250182001a2001e2002320000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00010000000001f0501f0500000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000400001c2401f6001f6001f6001f6001f6001f6001f6001f6001f6001f6001f6001f6001f6001f6000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00060000300502c05028050260502405023050210501f0501c0501b0501a0501805017050150501505013050120501105011050100500f0500f0500e0500d0500d0500d0500d0500000000000000000000000000
000500000d0500d0500e0500e0500f050100501105012050120501405015050160501705017050180501a0501b0501d0501f050210502305026050280502b0502e0503205035050380503b050000000000000000
00050000336202f6202c6202a6202862025620226201f6201c620196201662014620126201162010620106200f6200e6200e6200e6200f620116201462016620186201b6201e6202162025620296202d62032620
0005000035750327502d750297502675023750207501d7501a7501875015750127501175011750107500f7500e7500e7500e7500e7500f75010750127501475016750197501c7502075024750297502f75034750
000100000c1500e15013150171501b1501d1500000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
010900000f1500d400000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000c0500800000000000001305000000000000000016050000000000000000110500000000000000000c050080000000000000130500000000000000001605000000000000000011050000000000000000
0010000030000000000000000000000002d100370000000018030000000000000000000002d1001f0300000000000000000000000000260300000000000000002103000000000000000000000000000000000000
001000000000000000000000000000000000000000000550000000000000000000000000000000000000055000000000000000000000000000000000000005500000000000000000000000000000000000000550
001000001a60014600000000000000000000000000000000000601460000000000000000000000000000000000060000000000000000000000000000000000000000000000000000000000000000000000000000
000b000000000000000c8000c8000e8002d0000f80010800210000e8000e8002000000000000000e8000e8000e8000c8000c8000c8000c8000c8000c80010800128001d800128000d8000f8000c0002000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000002b15418100301503400434150171003715400000351503e10434150000003715430150000003700400000000003400432000000003000400000000000000000000000000000000000000000000000000
0010000024052280502b0522805024052280502b05200000393021f05023052260502405200000393020000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000c537000000000000000135300000000000000000a5071353000000000000c53000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000d706000000d1060000000000000000d5000364019606000000d106000000000000000000000000003640196000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000c1500c1300c1300c1300c1300c1300c1300c150141301413014130141301413014130141301413011150111301113011130111301113011130111301315013130131301313013130131301313013130
001000001f0401f0401f0401f040000000000000000000001b0401b0401b0401b040000000000000000000001a0301a0301a0301a030180401804018040180400000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000600001805018050180501805018030180301803018030130501305013050130501303013030130301303015050150501505015050110301103011030110301305013050130501305018050180501805018050
000600002423024230242302825028250282502b2502b2502b2500000000000000002d2502d2502d2502d2502b2302b2302b2302b230282302823028230282302623026230262302425024250242502425024250
__music__
03 14151617
04 5e1f2061
03 28294344
00 32334344

