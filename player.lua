Player = {}

local FRAMES = { "mid", "up", "mid", "down" } -- urutan kepakan sayap

function Player:load()
	woosh_sfx = love.audio.newSource("assets/woosh.wav", "static")
	self.anim = 0
	self.velocity = 0
	self:applySkin()
	self:reset()
end


-- Buat ulang gambar karakter dari pilihan di Skin.current
function Player:applySkin()
	self.skin = Skin.build(Skin.current)
end


-- Kemampuan karakter yang sedang dipakai (lihat characters.lua)
function Player:ability()
	return Characters[Skin.current.char].ability
end


function Player:update(dt)
	self:move(dt)
end


-- Animasi sayap (jalan terus, lebih cepat saat naik)
function Player:animate(dt)
	local speed = (self.velocity < 0) and 16 or 9
	self.anim = self.anim + dt * speed
end


function Player:frame()
	return self.skin.frames[FRAMES[math.floor(self.anim) % #FRAMES + 1]]
end


function Player:center()
	local S = Skin.SCALE
	return self.x + self.skin.w * S / 2, self.y + self.skin.h * S / 2
end


function Player:jump()
	self.velocity = self:ability().jump
	love.audio.stop(woosh_sfx)
	love.audio.play(woosh_sfx)

	-- kepulan kecil di belakang
	local cx, cy = self:center()
	FX.burst(cx - 16, cy + 8, 4, { { 1, 1, 1 } }, 1.6, 5, 0.35, 0)
end


-- Kecepatan dalam "pixel per frame 60fps"; dikali k supaya sama di semua monitor
function Player:move(dt)
	local ab = self:ability()
	local k = dt * 60
	self.velocity = math.min(self.velocity + ab.gravity * k, ab.maxFall)
	self.y = self.y + self.velocity * k
end


-- Jatuh berputar setelah kalah. Mengembalikan true kalau sudah sampai tanah.
function Player:fall(dt)
	local k = dt * 60
	self.velocity = math.min(self.velocity + 0.5 * k, 12)
	self.y = self.y + self.velocity * k
	self.spin = (self.spin or 0) + dt * 9
	local floor = 536 - self.skin.h * Skin.SCALE
	if self.y >= floor then
		self.y = floor
		return true
	end
	return false
end


-- Kotak tabrakan di layar: x, y, lebar, tinggi
function Player:hitbox()
	local h = self.skin.hit
	local k = self:ability().shrink
	return self.x + h.x + k, self.y + h.y + k, h.w - 2 * k, h.h - 2 * k
end


-- Gambar karakter dengan titik tengah badan di (cx, cy)
function Player:drawAt(cx, cy, scale, angle)
	local sk = self.skin
	love.graphics.draw(self:frame(), cx, cy, angle or 0, scale, scale, sk.w / 2, Skin.PAD + sk.h / 2)
end


function Player:draw()
	local S = Skin.SCALE
	local cx, cy = self:center()

	-- berkedip saat kebal (setelah perisai pecah)
	if Power.invuln > 0 and math.floor(Power.invuln * 12) % 2 == 0 then return end

	local angle = self.spin or math.max(-0.35, math.min(0.5, self.velocity * 0.05))
	love.graphics.setColor(1, 1, 1)
	self:drawAt(cx, cy, S, angle)

	-- gelembung perisai
	if Power.active.shield then
		local r = math.max(self.skin.w, self.skin.h) * S / 2 + 8
		local pulse = math.sin(love.timer.getTime() * 6) * 2
		love.graphics.setLineWidth(4)
		love.graphics.setColor(0.290, 0.659, 1, 0.8)
		love.graphics.circle("line", cx, cy, r + pulse, 14)
		love.graphics.setColor(1, 1, 1, 0.8)
		love.graphics.rectangle("fill", cx - r * 0.55, cy - r * 0.7, 6, 6)
		love.graphics.setColor(1, 1, 1)
	end
end


function Player:reset()
	self.x = 200 - self.skin.w * Skin.SCALE / 2
	self.y = 300
	self.velocity = 0
	self.spin = nil
end
