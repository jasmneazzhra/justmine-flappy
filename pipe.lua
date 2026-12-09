-- Pipa-pipa. Beberapa pipa berurutan dengan jarak tetap.
-- Semua gerakan dihitung per detik (k = dt * 60), jadi kecepatan sama di monitor 60Hz maupun 144Hz.

Pipes = { list = {}, t = 0 }

local SPACING = 220 -- jarak antar pipa (pixel)

function Pipes:load()
	pipe_down_img = love.graphics.newImage('assets/pipe_down.png')
	pipe_up_img = love.graphics.newImage('assets/pipe_up.png')
	self:reset()
end


-- Tingkat kesulitan: setiap 5 poin pipa makin cepat & celah makin sempit
function Pipes:difficulty(s)
	local level = math.floor(s / 5)
	local speed = math.min(1.2 + 0.15 * level, 2.4)
	local gap = math.max(220 - 10 * level, 160)
	return speed, gap
end


local function newPipe(x)
	local s = score or 0
	local _, gap = Pipes:difficulty(s)
	local p = { x = x, gap = gap, scored = false }

	-- Mulai skor 10, sebagian pipa bergerak naik-turun
	p.moving = s >= 10 and love.math.random() < 0.6
	if p.moving then
		p.baseY = love.math.random(70, 536 - gap - 76)
		p.amp = 40
	else
		p.baseY = love.math.random(30, 536 - gap - 36)
		p.amp = 0
	end
	p.phase = love.math.random() * math.pi * 2
	p.y = p.baseY

	-- Mulai skor 3, kadang ada power-up (menggantikan koin)
	if s >= 3 and love.math.random() < 0.2 then
		p.item = { kind = Power.TYPES[love.math.random(#Power.TYPES)], taken = false }
	end

	-- Koin di celah pipa (kadang agak ke atas/bawah); ox/oy = geseran karena magnet
	p.coin = { taken = p.item ~= nil, dy = love.math.random(-1, 1) * math.floor(gap / 5), ox = 0, oy = 0 }
	return p
end


-- Tambah pipa baru di kanan kalau sudah ada ruang
function Pipes:fill()
	local last = self.list[#self.list]
	while last.x + SPACING <= 410 do
		last = newPipe(last.x + SPACING)
		table.insert(self.list, last)
	end
end


function Pipes:reset()
	self.list = { newPipe(330) } -- pipa pertama langsung terlihat
	self:fill()
end


function Pipes:update(dt, speedMul)
	local speed = self:difficulty(score or 0)
	local move = speed * (speedMul or 1) * dt * 60
	for i = #self.list, 1, -1 do
		local p = self.list[i]
		p.x = p.x - move
		if p.moving then
			p.y = p.baseY + math.sin(self.t * 2 + p.phase) * p.amp
		end
		if p.x < -pipe_up_img:getWidth() and #self.list > 1 then
			table.remove(self.list, i)
		end
	end
	self:fill()
end


-- Waktu untuk animasi (koin berputar, pipa bergerak)
function Pipes:tick(dt)
	self.t = self.t + dt
end


function Pipes:coinPos(p)
	return p.x + pipe_up_img:getWidth() / 2 + p.coin.ox, p.y + p.gap / 2 + p.coin.dy + p.coin.oy
end


function Pipes:itemPos(p)
	return p.x + pipe_up_img:getWidth() / 2, p.y + p.gap / 2 + math.floor(math.sin(self.t * 4) * 2) * 2
end


function Pipes:draw()
	for _, p in ipairs(self.list) do
		love.graphics.draw(pipe_down_img, p.x, p.y - pipe_down_img:getHeight())
		love.graphics.draw(pipe_up_img, p.x, p.y + p.gap)

		if not p.coin.taken then
			local cx, cy = self:coinPos(p)
			UI.coin(cx, cy, 3, math.max(0.25, math.abs(math.cos(self.t * 4))))
		end

		if p.item and not p.item.taken then
			local ix, iy = self:itemPos(p)
			Power.drawIcon(p.item.kind, ix, iy, 3)
		end
	end
end
