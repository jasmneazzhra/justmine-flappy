require("ui")
require("characters")
require("skin")
require("save")
require("effects")
require("powerups")
require("sky")
require("music")
require("player")
require("pipe")
require("menu")

-- Medali di layar Game Over (+ bonus koin)
MEDALS = {
	{ name = "PERUNGGU", min = 10, bonus = 5 },
	{ name = "PERAK",    min = 20, bonus = 10 },
	{ name = "EMAS",     min = 40, bonus = 20 },
}

function medal_for(s)
	local m = 0
	for i, md in ipairs(MEDALS) do
		if s >= md.min then m = i end
	end
	return m
end


function love.load()
	-- Keep pixel art crisp
	love.graphics.setDefaultFilter('nearest', 'nearest')
	UI.load()

	-- Load Sounds
	slap_sfx = love.audio.newSource("assets/slap.wav", "static")
	score_sfx = love.audio.newSource("assets/score.wav", "static")
	coin_sfx = love.audio.newSource("assets/coin-pickup.wav", "static")
	power_sfx = score_sfx:clone()
	power_sfx:setPitch(0.8)

	-- Load Images
	bg_img = love.graphics.newImage('assets/background.png')
	ground_img = love.graphics.newImage('assets/ground.png')

	Save.load()        -- skor tertinggi, koin, barang yang dibeli, mute
	Skin.load()        -- pilihan karakter terakhir
	Skin.ensureOwned()
	Sky.load()
	Music.load()
	apply_mute()
	Player:load()
	Pipes:load()
	Menu:load()

	-- Variable Setup
	score = 0
	run_coins = 0      -- koin yang diambil di permainan ini
	bg_x_pos = 0
	ground_x_pos = 0
	bg_scroll_spd = 0.5
	ground_scroll_spd = 1
	has_moved = false
	state = "play"     -- "play", "pause", "dead" (game over), atau "menu" (ganti gaya)
	dying = false      -- karakter sedang jatuh setelah kalah
	dead_timer = 0
	new_best = false
	medal = 0
	medal_bonus = 0
	popup_text = ""
	popup_timer = 0
	score_pop = 0

	-- Tombol-tombol
	mute_btn = { x = 84, y = 12, w = 40, h = 40 }
	go_panel = { x = 40, y = 140, w = 320, h = 270 }
	go_retry = { x = 64, y = 336, w = 160, h = 46 }
	go_style = { x = 236, y = 336, w = 100, h = 46 }
	pause_panel = { x = 60, y = 180, w = 280, h = 230 }
	pause_resume = { x = 90, y = 256, w = 220, h = 46 }
	pause_style = { x = 90, y = 318, w = 220, h = 46 }

end


function checkCollision(x1,y1,w1,h1, x2,y2,w2,h2)
	return x1 < x2+w2 and
		x2 < x1+w1 and
		y1 < y2+h2 and
		y2 < y1+h1
end


local function hex(h)
	return { tonumber(h:sub(1, 2), 16) / 255, tonumber(h:sub(3, 4), 16) / 255, tonumber(h:sub(5, 6), 16) / 255 }
end


function show_popup(text)
	popup_text = text
	popup_timer = 1.6
end


function apply_mute()
	love.audio.setVolume(Save.mute and 0 or 1)
end


function toggle_mute()
	Save.mute = not Save.mute
	apply_mute()
	Save.write()
end


function love.update(dt)
	dt = math.min(dt, 1 / 30)  -- cegah lompatan besar kalau game sempat macet
	local k = dt * 60           -- 1 = satu frame di 60fps

	if state == "pause" then
		Menu:update(dt)
		return
	end

	local speed = Power.speedMul()

	-- Background & Ground Scrolling (berhenti saat game over)
	if state ~= "dead" then
		bg_x_pos = bg_x_pos - bg_scroll_spd * speed * k
		ground_x_pos = ground_x_pos - ground_scroll_spd * speed * k
	end

	-- Reset Background & Ground's positions
	if bg_x_pos <= -400 then
		bg_x_pos = bg_x_pos + 400
	end

	if ground_x_pos <= -400 then
		ground_x_pos = ground_x_pos + 400
	end

	Player:animate(dt)
	Menu:update(dt)
	FX.update(dt)
	Sky.update(dt, score)
	popup_timer = math.max(0, popup_timer - dt)
	score_pop = math.max(0, score_pop - dt * 5)

	if state == "menu" then
		return
	end

	if state == "dead" then
		update_death(dt)
		return
	end

	Pipes:tick(dt)
	if has_moved == true then
		Player:update(dt)
		Pipes:update(dt, speed)
		Power.update(dt)
	end

	local px, py, pw, ph = Player:hitbox()
	local pcx, pcy = Player:center()

	-- Game over if too high or touching the ground
	if Player.y < -64 or py + ph > 536 then
		game_over()
		return
	end

	local pipe_w = pipe_up_img:getWidth()
	for _, p in ipairs(Pipes.list) do

		-- Check if player is touching Pipe
		if Power.invuln <= 0 and (checkCollision(px, py, pw, ph, p.x, p.y - 360, pipe_w, 360) or checkCollision(px, py, pw, ph, p.x, p.y + p.gap, pipe_w, 360)) then
			if Power.active.shield then
				-- perisai pecah, kebal sebentar
				Power.active.shield = nil
				Power.invuln = 1.2
				FX.addShake(6)
				FX.burst(pcx, pcy, 14, { Power.INFO.shield.color, UI.WHITE }, 3.5, 6, 0.6, 0.1)
				FX.text("PERISAI PECAH!", pcx, pcy - 50, Power.INFO.shield.color)
				love.audio.play(slap_sfx)
			else
				game_over()
				return
			end
		end

		-- Magnet: tarik koin mendekat
		if Power.active.magnet and not p.coin.taken then
			local cx, cy = Pipes:coinPos(p)
			local dx, dy = pcx - cx, pcy - cy
			local dist = math.sqrt(dx * dx + dy * dy)
			if dist < 190 and dist > 0 then
				local step = math.min(dist, 7 * k)
				p.coin.ox = p.coin.ox + dx / dist * step
				p.coin.oy = p.coin.oy + dy / dist * step
			end
		end

		-- Ambil koin (karakter malam dapat 2x saat malam)
		if not p.coin.taken then
			local cx, cy = Pipes:coinPos(p)
			if checkCollision(px, py, pw, ph, cx - 12, cy - 12, 24, 24) then
				p.coin.taken = true
				local value = (Player:ability().night and Sky.isNight()) and 2 or 1
				run_coins = run_coins + value
				love.audio.stop(coin_sfx)
				love.audio.play(coin_sfx)
				FX.burst(cx, cy, 8, { UI.YELLOW, { 1, 0.95, 0.69 }, UI.WHITE }, 2.5, 5, 0.4, 0.05)
				FX.text("+" .. value, cx, cy - 30)
			end
		end

		-- Ambil power-up
		if p.item and not p.item.taken then
			local ix, iy = Pipes:itemPos(p)
			if checkCollision(px, py, pw, ph, ix - 15, iy - 15, 30, 30) then
				p.item.taken = true
				local info = Power.INFO[p.item.kind]
				Power.activate(p.item.kind)
				love.audio.stop(power_sfx)
				love.audio.play(power_sfx)
				FX.burst(ix, iy, 12, { info.color, UI.WHITE }, 3, 6, 0.5, 0.05)
				FX.text(info.name .. "!", ix, iy - 34, info.color)
			end
		end

		-- Increase Score
		if not p.scored and Player.x > p.x then
			score = score + 1
			score_pop = 1
			love.audio.play(score_sfx)
			p.scored = true

			-- Setiap 15 poin ganti siang/malam, setiap 5 poin makin susah
			if score % 15 == 0 then
				show_popup(Sky.isNightScore(score) and "MALAM TIBA!" or "PAGI TIBA!")
			elseif score == 10 then
				show_popup("AWAS, PIPA GERAK!")
			elseif score % 5 == 0 then
				show_popup("MAKIN CEPAT!")
			end
		end
	end

end


-- Setelah kalah: karakter jatuh berputar dulu, baru panel Game Over muncul
function update_death(dt)
	if dying then
		death_time = death_time + dt
		if Player:fall(dt) or death_time > 1.5 then
			dying = false
			dead_timer = 0
			local cx, cy = Player:center()
			FX.addShake(4)
			FX.burst(cx, 532, 10, { hex("8a5a2b"), hex("6fd65a") }, 2.5, 5, 0.5, 0.15)
		end
	else
		dead_timer = dead_timer + dt
	end
end


function love.focus(focused)
	-- jendela ditinggal saat main → otomatis jeda
	if not focused and state == "play" and has_moved then
		pause_game()
	end
end


function love.keypressed(key, scancode, isrepeat)
	if key == "m" then
		toggle_mute()
		return
	end

	if state == "menu" then
		if Menu:keypressed(key) == "start" then
			start_game()
		end
		return
	end

	if state == "pause" then
		if key == "p" or key == "escape" or key == "space" or key == "return" then
			resume_game()
		elseif key == "c" then
			open_menu()
		end
		return
	end

	if state == "dead" then
		if dying or dead_timer < 0.4 then return end -- jeda biar tidak kepencet
		if key == "space" or key == "return" or key == "kpenter" then
			retry()
		elseif key == "c" or key == "escape" then
			open_menu()
		end
		return
	end

	-- Sedang terbang: P / ESC = jeda
	if has_moved and (key == "p" or key == "escape") then
		pause_game()
		return
	end

	-- Sebelum terbang: C / ESC = menu ganti gaya
	if not has_moved and (key == "c" or key == "escape") then
		open_menu()
		return
	end

	if has_moved == false then
		has_moved = true
	end

	if key == "space" then
		Player:jump()
	end
end


function love.mousepressed(x, y, button)
	if state == "menu" then
		if Menu:mousepressed(x, y) == "start" then
			start_game()
		end
	elseif state == "pause" then
		if UI.inside(x, y, pause_resume) then
			resume_game()
		elseif UI.inside(x, y, pause_style) then
			open_menu()
		elseif UI.inside(x, y, mute_btn) then
			toggle_mute()
		end
	elseif state == "dead" then
		if dying or dead_timer < 0.4 then return end
		if UI.inside(x, y, go_retry) then
			retry()
		elseif UI.inside(x, y, go_style) then
			open_menu()
		end
	elseif button == 1 then
		if not has_moved then
			if Menu:buttonHit(x, y) then
				open_menu()
				return
			elseif UI.inside(x, y, mute_btn) then
				toggle_mute()
				return
			end
		end
		has_moved = true
		Player:jump()
	end
end


function pause_game()
	state = "pause"
	Music.pause()
end


function resume_game()
	state = "play"
	Music.resume()
end


function open_menu()
	if state == "pause" then Music.resume() end
	reset_round()
	state = "menu"
end


function start_game()
	if not Skin.allOwned() then
		Menu:blockedStart()
		return
	end
	Skin.save()
	reset_round()
	state = "play"
end


function retry()
	reset_round()
	state = "play"
end


function reset_round()
	score = 0
	run_coins = 0
	has_moved = false
	dying = false
	popup_timer = 0
	Power.reset()
	Sky.reset()
	FX.reset()
	Player:reset()
	Pipes:reset()
end


function game_over()
	love.audio.play(slap_sfx)
	state = "dead"
	dying = true
	death_time = 0
	dead_timer = 0
	Player.velocity = -5 -- terpental sedikit sebelum jatuh

	new_best = score > Save.best
	if new_best then Save.best = score end
	medal = medal_for(score)
	medal_bonus = (medal > 0) and MEDALS[medal].bonus or 0
	Save.coins = Save.coins + run_coins + medal_bonus
	Save.write()

	-- tabrakan: getar, kilat, bulu berterbangan
	local cx, cy = Player:center()
	local s = Skin.current
	FX.addShake(10)
	FX.flash = 0.15
	FX.burst(cx, cy, 18, { hex(Colors[s.body].main), hex(Colors[s.wing].main), UI.WHITE }, 4, 8, 1.2, 0.12)
end


-- Koin di pojok kanan atas
function draw_coin_counter()
	local total = (state == "dead") and Save.coins or (Save.coins + run_coins)
	local text = tostring(total)
	local w = UI.mid:getWidth(text)
	local r = { x = 388 - w - 40, y = 14, w = w + 40, h = 32 }
	UI.box(r, UI.WHITE, 4)
	UI.coin(r.x + 16, r.y + 16, 2.5, 1)
	love.graphics.setFont(UI.mid)
	love.graphics.setColor(UI.INK)
	love.graphics.print(text, r.x + 30, r.y + 10)
	love.graphics.setColor(1, 1, 1)
end


function draw_mute_button()
	local mx, my = love.mouse.getPosition()
	local hover = UI.inside(mx, my, mute_btn)
	local x, y = UI.box(mute_btn, hover and UI.YELLOW or UI.WHITE, 4, hover and 2 or 0)
	UI.speaker(x + 7, y + 8, 3, Save.mute)
end


function draw_score()
	local text = tostring(score)
	local sc = 1 + 0.35 * score_pop
	local f = UI.huge
	local ox, oy = f:getWidth(text) / 2, f:getHeight() / 2
	love.graphics.setFont(f)
	love.graphics.setColor(UI.INK)
	love.graphics.print(text, 204, 76, 0, sc, sc, ox, oy)
	love.graphics.setColor(UI.WHITE)
	love.graphics.print(text, 200, 72, 0, sc, sc, ox, oy)
	love.graphics.setColor(1, 1, 1)
end


function draw_game_over()
	-- gelapkan layar
	love.graphics.setColor(0.106, 0.122, 0.231, 0.45)
	love.graphics.rectangle("fill", 0, 0, 400, 600)

	-- muncul dari bawah
	local slide = math.max(0, 1 - dead_timer * 4)
	love.graphics.push()
	love.graphics.translate(0, math.floor(slide * 80))

	UI.box(go_panel, UI.CREAM, 6)
	UI.shadowText("GAME OVER", UI.big, go_panel.x, go_panel.y + 22, go_panel.w, UI.RED)

	-- Medali, skor & terbaik
	local mbox = { x = 56, y = 190, w = 84, h = 70 }
	UI.box(mbox, UI.WHITE, 4)
	love.graphics.setFont(UI.small)
	love.graphics.setColor(UI.MUTED)
	love.graphics.printf("MEDALI", mbox.x, mbox.y + 10, mbox.w, "center")
	UI.medal(medal, mbox.x + mbox.w / 2, mbox.y + 44, 3)

	local boxes = {
		{ { x = 150, y = 190, w = 94, h = 70 }, "SKOR", score },
		{ { x = 254, y = 190, w = 90, h = 70 }, "TERBAIK", Save.best },
	}
	for _, b in ipairs(boxes) do
		UI.box(b[1], UI.WHITE, 4)
		love.graphics.setFont(UI.small)
		love.graphics.setColor(UI.MUTED)
		love.graphics.printf(b[2], b[1].x, b[1].y + 14, b[1].w, "center")
		love.graphics.setFont(UI.big)
		love.graphics.setColor(UI.INK)
		love.graphics.printf(tostring(b[3]), b[1].x, b[1].y + 36, b[1].w, "center")
	end
	if new_best and score > 0 then
		local tag = { x = 292, y = 178, w = 58, h = 20 }
		if math.floor(dead_timer * 4) % 2 == 0 then
			UI.box(tag, UI.YELLOW, 3)
			love.graphics.setFont(UI.small)
			love.graphics.setColor(UI.INK)
			love.graphics.printf("BARU!", tag.x, tag.y + 6, tag.w, "center")
		end
	end

	-- Koin yang didapat (+ bonus medali)
	love.graphics.setFont(UI.small)
	local coinLine = "+" .. run_coins .. " koin"
	if medal_bonus > 0 then coinLine = coinLine .. "  +" .. medal_bonus .. " medali " .. MEDALS[medal].name:lower() end
	local lw = UI.small:getWidth(coinLine)
	local lx = 200 - (lw + 22) / 2
	UI.coin(lx + 8, 286, 2, math.max(0.25, math.abs(math.cos(dead_timer * 4))))
	love.graphics.setColor(UI.INK)
	love.graphics.print(coinLine, lx + 22, 282)
	love.graphics.setColor(UI.MUTED)
	love.graphics.printf("total " .. Save.coins .. " koin", 0, 302, 400, "center")

	-- Tombol
	local mx, my = love.mouse.getPosition()
	my = my - math.floor(slide * 80)
	local x, y = UI.box(go_retry, UI.YELLOW, 4, UI.inside(mx, my, go_retry) and 2 or 0)
	love.graphics.setFont(UI.mid)
	love.graphics.setColor(UI.INK)
	love.graphics.printf("MAIN LAGI", x, y + 17, go_retry.w, "center")
	x, y = UI.box(go_style, UI.WHITE, 4, UI.inside(mx, my, go_style) and 2 or 0)
	love.graphics.setColor(UI.INK)
	love.graphics.printf("GAYA", x, y + 17, go_style.w, "center")

	love.graphics.pop()

	if slide == 0 then
		love.graphics.setFont(UI.small)
		love.graphics.setColor(1, 1, 1)
		love.graphics.printf("SPASI: main lagi   C: gaya", 0, 430, 400, "center")
	end
	love.graphics.setColor(1, 1, 1)
end


function draw_pause()
	love.graphics.setColor(0.106, 0.122, 0.231, 0.55)
	love.graphics.rectangle("fill", 0, 0, 400, 600)

	UI.box(pause_panel, UI.CREAM, 6)
	UI.shadowText("JEDA", UI.big, pause_panel.x, pause_panel.y + 24, pause_panel.w, UI.YELLOW)

	local mx, my = love.mouse.getPosition()
	local x, y = UI.box(pause_resume, UI.YELLOW, 4, UI.inside(mx, my, pause_resume) and 2 or 0)
	love.graphics.setFont(UI.mid)
	love.graphics.setColor(UI.INK)
	love.graphics.printf("LANJUT >", x, y + 17, pause_resume.w, "center")
	x, y = UI.box(pause_style, UI.WHITE, 4, UI.inside(mx, my, pause_style) and 2 or 0)
	love.graphics.setColor(UI.INK)
	love.graphics.printf("GANTI GAYA", x, y + 17, pause_style.w, "center")

	love.graphics.setFont(UI.small)
	love.graphics.setColor(UI.MUTED)
	love.graphics.printf("P / ESC: lanjut   M: suara", pause_panel.x, pause_panel.y + 200, pause_panel.w, "center")

	draw_mute_button()
	love.graphics.setColor(1, 1, 1)
end


function love.draw()

	if state == "menu" then
		love.graphics.draw(bg_img,bg_x_pos,0)
		love.graphics.draw(bg_img,bg_x_pos + 400,0)
		love.graphics.draw(ground_img,ground_x_pos,536)
		love.graphics.draw(ground_img,ground_x_pos + 400,536)
		Menu:draw()
		return
	end

	love.graphics.push()
	FX.applyShake()

	-- Draw Background
	love.graphics.draw(bg_img,bg_x_pos,0)
	love.graphics.draw(bg_img,bg_x_pos + 400,0)

	-- Draw Ground
	love.graphics.draw(ground_img,ground_x_pos,536)
	love.graphics.draw(ground_img,ground_x_pos + 400,536)

	-- Malam: langit gelap, bintang, bulan
	Sky.draw()

	-- Draw Player
	Player:draw()

	-- Draw Pipes
	Pipes:draw()

	-- Partikel & tulisan melayang
	FX.draw()

	love.graphics.pop()

	if state == "dead" and not dying then
		draw_game_over()
		return
	end

	draw_score()
	if state == "dead" then return end

	draw_coin_counter()
	Power.drawHud(388, 54)

	if state == "pause" then
		draw_pause()
		return
	end

	-- Tulisan "MAKIN CEPAT!" dll
	if popup_timer > 0 then
		local rise = (1.6 - popup_timer) * 12
		UI.shadowText(popup_text, UI.mid, 0, 124 - rise, 400, UI.YELLOW)
	end

	if not has_moved then
		love.graphics.setFont(UI.small)
		love.graphics.setColor(Sky.textColor())
		love.graphics.printf("SPASI / KLIK: terbang", 0, 140, 400, "center")
		love.graphics.printf("C: ganti gaya   M: suara", 0, 158, 400, "center")
		if Save.best > 0 then
			love.graphics.printf("TERBAIK: " .. Save.best, 0, 176, 400, "center")
		end
		love.graphics.setColor(1, 1, 1)
		Menu:drawButton()
		draw_mute_button()
	end
	love.graphics.setColor(1, 1, 1)

end
