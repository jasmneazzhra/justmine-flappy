-- Layar ganti gaya: pilih karakter, warna badan, warna sayap, dan aksesoris.
-- Barang terkunci bisa dicoba, lalu dibeli dengan koin (klik sekali lagi / tombol B).

Menu = { sel = 1, t = 0, pop = 0 }

local INK, CREAM, YELLOW, RED, WHITE, MUTED = UI.INK, UI.CREAM, UI.YELLOW, UI.RED, UI.WHITE, UI.MUTED
local inside, box = UI.inside, UI.box

local LEFT = 16
local SECTION_Y = { 222, 292, 362, 432 }
local SECTION_NAME = { "KARAKTER", "WARNA BADAN", "WARNA SAYAP", "AKSESORIS" }
local FIELDS = { "char", "body", "wing", "acc" }

local function wrap(v, n) return (v - 1) % n + 1 end

local function hexColor(h)
	return { tonumber(h:sub(1, 2), 16) / 255, tonumber(h:sub(3, 4), 16) / 255, tonumber(h:sub(5, 6), 16) / 255 }
end

-- body & wing sama-sama memakai daftar warna
local function kindOf(field)
	if field == "body" or field == "wing" then return "color" end
	return field
end

local function itemName(kind, i)
	if kind == "char" then return Characters[i].name
	elseif kind == "acc" then return Accessories[i]
	else return Colors[i].name end
end

local function countFor(field)
	if field == "char" then return #Characters elseif field == "acc" then return #Accessories else return #Colors end
end


function Menu:load()
	self.preview = { x = LEFT, y = 16, w = 180, h = 180 }
	self.bubble  = { x = 212, y = 16, w = 172, h = 62 }
	self.acak    = { x = 212, y = 94, w = 80, h = 34 }
	self.reset   = { x = 304, y = 94, w = 80, h = 34 }
	self.start   = { x = 212, y = 146, w = 172, h = 46 }

	-- Tombol pilihan karakter & aksesoris (lebar ikut panjang tulisan)
	local function chips(names, y)
		local list, x = {}, LEFT
		for i, name in ipairs(names) do
			local text = name:upper()
			local w = UI.small:getWidth(text) + 16
			list[i] = { x = x, y = y, w = w, h = 30, text = text }
			x = x + w + 8
		end
		return list
	end
	local charNames = {}
	for i, c in ipairs(Characters) do charNames[i] = c.name end
	self.charChips = chips(charNames, SECTION_Y[1] + 16)
	self.accChips = chips(Accessories, SECTION_Y[4] + 16)

	-- Kotak-kotak warna
	local function swatches(y)
		local list = {}
		for i = 1, #Colors do
			list[i] = { x = LEFT + (i - 1) * 34, y = y, w = 28, h = 28 }
		end
		return list
	end
	self.bodySwatches = swatches(SECTION_Y[2] + 18)
	self.wingSwatches = swatches(SECTION_Y[3] + 18)

	self:say("Mau ganti gaya?", "Pilih outfit-ku!")
end


-- Tombol kecil di pojok layar game untuk membuka menu ini
Menu.button = { x = 12, y = 12, w = 60, h = 60 }

function Menu:drawButton()
	local r = self.button
	local mx, my = love.mouse.getPosition()
	local hover = inside(mx, my, r)
	local x, y = box(r, hover and YELLOW or WHITE, 4, hover and 2 or 0)
	love.graphics.setColor(UI.SKY)
	love.graphics.rectangle("fill", x + 3, y + 3, r.w - 6, r.h - 6)
	love.graphics.setColor(1, 1, 1)
	local bob = math.floor(math.sin(self.t * 3) * 1.5) * 2
	Player:drawAt(x + r.w / 2, y + r.h / 2 + bob, 2, 0)

	-- label "GAYA" di bawah tombol
	love.graphics.setFont(UI.small)
	local tag = { x = r.x + 6, y = r.y + r.h + 6, w = r.w - 12, h = 18 }
	box(tag, YELLOW, 3)
	love.graphics.setColor(INK)
	love.graphics.printf("GAYA", tag.x, tag.y + 6, tag.w, "center")
	love.graphics.setColor(1, 1, 1)
end

function Menu:buttonHit(mx, my)
	return inside(mx, my, self.button)
end


function Menu:say(a, b)
	self.msg = { a, b }
	self.pop = 1
end


-- Pasang pilihan ke karakter (tanpa cek beli)
function Menu:apply(field, value)
	local s = Skin.current
	if field == "char" then
		s.char = value
		s.body = Characters[value].defaultBody
		s.wing = Characters[value].defaultWing
	else
		s[field] = value
	end
	Player:applySkin()
	Player:reset()
end


-- Pilih barang. Kalau terkunci: dicoba dulu; klik sekali lagi untuk membeli.
function Menu:choose(field, value, viaClick)
	local kind = kindOf(field)
	local key = kind .. value
	local wasPending = (self.pendingKey == key)
	self:apply(field, value)

	if Save.isOwned(kind, value) then
		self.pendingKey = nil
		if field == "char" then
			if Characters[value].ability.night then
				self:say("Aku " .. Characters[value].name:upper() .. "!", "Malam: koin x2~")
			else
				self:say("Halo! Aku", Characters[value].name:upper() .. "!")
			end
		elseif field == "body" then
			self:say("Warna " .. Colors[value].name:lower() .. "?", "Aku suka!")
		elseif field == "wing" then
			self:say("Sayap baru!", "Keren kan?")
		elseif value == 1 then
			self:say("Polos juga", "tetap lucu~")
		else
			self:say("Cocok nggak", "pakai " .. Accessories[value]:lower() .. "?")
		end
	elseif viaClick and wasPending then
		self:buy()
	else
		self.pendingKey, self.pendingKind, self.pendingValue = key, kind, value
		self:say(itemName(kind, value):upper(), "Beli? " .. Save.price(kind, value) .. " koin")
	end
end


function Menu:buy()
	if not self.pendingKey then
		self:say("Pilih barang", "yang terkunci~")
		return
	end
	local kind, value = self.pendingKind, self.pendingValue
	if Save.buy(kind, value) then
		self.pendingKey = nil
		self:say("Yay! " .. itemName(kind, value), "jadi milikmu!")
		Player:applySkin()
	else
		self:say("Koinmu kurang!", "Butuh " .. Save.price(kind, value) .. " koin")
	end
end


-- Acak, tapi hanya dari barang yang sudah dimiliki
function Menu:randomize()
	local function pick(kind, n)
		local list = {}
		for i = 1, n do if Save.isOwned(kind, i) then list[#list + 1] = i end end
		return list[love.math.random(#list)]
	end
	local s = Skin.current
	s.char = pick("char", #Characters)
	s.body = pick("color", #Colors)
	s.wing = pick("color", #Colors)
	s.acc = pick("acc", #Accessories)
	self.pendingKey = nil
	Player:applySkin()
	Player:reset()
	self:say("Wah, kejutan!", "Hihi~")
end


function Menu:resetSkin()
	local s = Skin.current
	if not Save.isOwned("char", s.char) then s.char = 1 end
	s.body = Characters[s.char].defaultBody
	s.wing = Characters[s.char].defaultWing
	s.acc = 1
	self.pendingKey = nil
	Player:applySkin()
	Player:reset()
	self:say("Kembali ke", "gaya awal!")
end


-- Dipanggil kalau MULAI ditekan tapi masih ada barang yang belum dibeli
function Menu:blockedStart()
	self:say("Eits! Ada yang", "belum dibeli~")
end


-- Mengembalikan "start" kalau pemain mau mulai main
function Menu:keypressed(key)
	if key == "up" or key == "w" then
		self.sel = wrap(self.sel - 1, 5)
	elseif key == "down" or key == "s" then
		self.sel = wrap(self.sel + 1, 5)
	elseif (key == "left" or key == "a" or key == "right" or key == "d") and self.sel <= 4 then
		local d = (key == "left" or key == "a") and -1 or 1
		local field = FIELDS[self.sel]
		self:choose(field, wrap(Skin.current[field] + d, countFor(field)), false)
	elseif key == "r" then
		self:randomize()
	elseif key == "b" then
		self:buy()
	elseif key == "return" or key == "kpenter" or key == "space" or key == "escape" then
		return "start"
	end
end


function Menu:mousepressed(mx, my)
	if inside(mx, my, self.start) then return "start" end
	if inside(mx, my, self.acak) then self:randomize() return end
	if inside(mx, my, self.reset) then self:resetSkin() return end
	if inside(mx, my, self.preview) then self:say("Hehe, geli!", "Jangan dicolek~") return end

	local groups = {
		{ self.charChips, "char", 1 }, { self.bodySwatches, "body", 2 },
		{ self.wingSwatches, "wing", 3 }, { self.accChips, "acc", 4 },
	}
	for _, g in ipairs(groups) do
		for i, r in ipairs(g[1]) do
			if inside(mx, my, r) then
				self.sel = g[3]
				self:choose(g[2], i, true)
				return
			end
		end
	end
end


function Menu:update(dt)
	self.t = self.t + dt
	self.pop = math.max(0, self.pop - dt * 4)
end


local function drawChips(list, kind, selectedIndex, mx, my)
	love.graphics.setFont(UI.small)
	for i, r in ipairs(list) do
		local on = (i == selectedIndex)
		local owned = Save.isOwned(kind, i)
		local lift = (not on and inside(mx, my, r)) and 2 or 0
		local fill = on and YELLOW or (owned and WHITE or UI.LOCKED)
		local x, y = box(r, fill, 3, lift)
		love.graphics.setColor(owned and INK or MUTED)
		love.graphics.print(r.text, x + 8, y + 11)

		if not owned then -- label harga di pojok
			local text = tostring(Save.price(kind, i))
			local tw = UI.small:getWidth(text)
			local badge = { x = x + r.w - tw - 18, y = y - 9, w = tw + 22, h = 16 }
			box(badge, YELLOW, 0)
			UI.coin(badge.x + 8, badge.y + 8, 1, 1)
			love.graphics.setColor(INK)
			love.graphics.print(text, badge.x + 14, badge.y + 4)
		end
	end
end


local function drawSwatches(list, selectedIndex, mx, my)
	for i, r in ipairs(list) do
		local on = (i == selectedIndex)
		local owned = Save.isOwned("color", i)
		local lift = (not on and inside(mx, my, r)) and 2 or 0
		if on then -- garis ganda untuk warna yang dipilih
			love.graphics.setColor(INK)
			love.graphics.rectangle("fill", r.x - 5, r.y - 5, r.w + 10, r.h + 10)
			love.graphics.setColor(CREAM)
			love.graphics.rectangle("fill", r.x - 3, r.y - 3, r.w + 6, r.h + 6)
		end
		local x, y = box(r, hexColor(Colors[i].main), on and 0 or 3, lift)
		if not owned then
			love.graphics.setColor(1, 1, 1, 0.55)
			love.graphics.rectangle("fill", x + 3, y + 3, r.w - 6, r.h - 6)
			UI.lock(x + 10, y + 9, 2)
		end
	end
end


function Menu:draw()
	local mx, my = love.mouse.getPosition()
	local s = Skin.current

	-- Latar krem (tanah game tetap terlihat di bawah)
	love.graphics.setColor(CREAM)
	love.graphics.rectangle("fill", 0, 0, 400, 536)
	love.graphics.setColor(INK)
	love.graphics.rectangle("fill", 0, 532, 400, 4)

	-- Kotak karakter
	local p = self.preview
	box(p, UI.SKY, 6)
	love.graphics.setColor(1, 1, 1)
	love.graphics.rectangle("fill", p.x + 130, p.y + 30, 24, 8)
	love.graphics.rectangle("fill", p.x + 124, p.y + 38, 40, 8)
	love.graphics.rectangle("fill", p.x + 18, p.y + 140, 32, 8)
	love.graphics.rectangle("fill", p.x + 10, p.y + 148, 48, 8)
	local bob = math.floor(math.sin(self.t * 3) * 2) * 3
	local scale = 6 * (1 + 0.12 * self.pop)
	love.graphics.setColor(1, 1, 1)
	Player:drawAt(p.x + p.w / 2, p.y + p.h / 2 + 8 + bob, scale, math.sin(self.t * 2) * 0.06)

	-- Kemampuan karakter
	love.graphics.setFont(UI.small)
	local ab = Characters[s.char].ability
	local abText = ab.label .. (ab.night and " +MALAM" or "")
	local aw = UI.small:getWidth(abText) + 16
	local abBox = { x = p.x + (p.w - aw) / 2, y = p.y + p.h - 30, w = aw, h = 20 }
	box(abBox, YELLOW, 3)
	love.graphics.setColor(INK)
	love.graphics.print(abText, abBox.x + 8, abBox.y + 6)

	-- Jumlah koin
	love.graphics.setFont(UI.small)
	local coinText = tostring(Save.coins)
	local cb = { x = p.x + 8, y = p.y + 8, w = UI.small:getWidth(coinText) + 30, h = 22 }
	box(cb, WHITE, 0)
	UI.coin(cb.x + 12, cb.y + 11, 2, 1)
	love.graphics.setColor(INK)
	love.graphics.print(coinText, cb.x + 22, cb.y + 8)

	-- Balon ucapan
	local b = self.bubble
	love.graphics.setColor(INK)
	love.graphics.rectangle("fill", b.x - 8, b.y + 22, 8, 8)
	love.graphics.rectangle("fill", b.x - 4, b.y + 30, 4, 4)
	box(b, { 0.165, 0.224, 0.420 }, 4)
	love.graphics.setFont(UI.small)
	love.graphics.setColor(WHITE)
	love.graphics.print(self.msg[1], b.x + 10, b.y + 16)
	love.graphics.print(self.msg[2], b.x + 10, b.y + 34)

	-- Tombol ACAK, RESET, MULAI
	for _, item in ipairs({ { self.acak, "ACAK" }, { self.reset, "RESET" } }) do
		local r, text = item[1], item[2]
		local x, y = box(r, WHITE, 4, inside(mx, my, r) and 2 or 0)
		love.graphics.setColor(INK)
		love.graphics.printf(text, x, y + 13, r.w, "center")
	end
	local st = self.start
	local blink = (self.sel == 5) and (math.floor(self.t * 3) % 2 == 0)
	local x, y = box(st, blink and YELLOW or RED, 5, inside(mx, my, st) and 2 or 0)
	love.graphics.setFont(UI.mid)
	love.graphics.setColor(blink and INK or WHITE)
	love.graphics.printf("MULAI! >", x, y + 17, st.w, "center")

	-- Bagian pilihan
	love.graphics.setFont(UI.small)
	for i, name in ipairs(SECTION_NAME) do
		love.graphics.setColor(self.sel == i and RED or INK)
		love.graphics.print((self.sel == i and "> " or "") .. name, LEFT, SECTION_Y[i])
	end
	drawChips(self.charChips, "char", s.char, mx, my)
	drawSwatches(self.bodySwatches, s.body, mx, my)
	drawSwatches(self.wingSwatches, s.wing, mx, my)
	drawChips(self.accChips, "acc", s.acc, mx, my)

	-- Petunjuk
	love.graphics.setFont(UI.small)
	love.graphics.setColor(MUTED)
	love.graphics.printf("KLIK: pilih/beli   R: acak   B: beli", 0, 492, 400, "center")
	love.graphics.printf("PANAH: pilih   ENTER/ESC: main", 0, 508, 400, "center")

	love.graphics.setColor(1, 1, 1)
end
