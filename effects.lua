-- Efek: partikel (bulu, kilauan, kepulan), tulisan melayang, layar bergetar, kilatan.

FX = { parts = {}, texts = {}, shake = 0, flash = 0 }

function FX.reset()
	FX.parts, FX.texts, FX.shake, FX.flash = {}, {}, 0, 0
end


-- Semburan partikel dari (x, y)
function FX.burst(x, y, n, colors, speed, size, life, gravity)
	for _ = 1, n do
		local a = love.math.random() * math.pi * 2
		local sp = speed * (0.4 + love.math.random() * 0.8)
		local l = life * (0.6 + love.math.random() * 0.6)
		table.insert(FX.parts, {
			x = x, y = y,
			vx = math.cos(a) * sp, vy = math.sin(a) * sp - speed * 0.3,
			life = l, max = l,
			color = colors[love.math.random(#colors)],
			size = size, g = gravity or 0.15,
			rot = love.math.random() * 6, spin = (love.math.random() - 0.5) * 0.3,
		})
	end
end


-- Tulisan kecil yang melayang naik, misalnya "+1"
function FX.text(str, x, y, color)
	table.insert(FX.texts, { s = str, x = x, y = y, life = 0.9, color = color or UI.YELLOW })
end


function FX.addShake(amount)
	FX.shake = math.max(FX.shake, amount)
end


function FX.update(dt)
	local k = dt * 60
	for i = #FX.parts, 1, -1 do
		local p = FX.parts[i]
		p.x, p.y = p.x + p.vx * k, p.y + p.vy * k
		p.vy = p.vy + p.g * k
		p.vx = p.vx * 0.97 ^ k
		p.rot = p.rot + p.spin * k
		p.life = p.life - dt
		if p.life <= 0 then table.remove(FX.parts, i) end
	end
	for i = #FX.texts, 1, -1 do
		local t = FX.texts[i]
		t.y = t.y - 40 * dt
		t.life = t.life - dt
		if t.life <= 0 then table.remove(FX.texts, i) end
	end
	FX.shake = math.max(0, FX.shake - dt * 30)
	FX.flash = math.max(0, FX.flash - dt)
end


-- Dipanggil di awal love.draw (sebelum menggambar dunia game)
function FX.applyShake()
	if FX.shake > 0 then
		love.graphics.translate(math.floor(love.math.random(-1, 1) * FX.shake), math.floor(love.math.random(-1, 1) * FX.shake))
	end
end


function FX.draw()
	for _, p in ipairs(FX.parts) do
		local c = p.color
		love.graphics.setColor(c[1], c[2], c[3], math.min(1, p.life / p.max * 2))
		love.graphics.push()
		love.graphics.translate(math.floor(p.x), math.floor(p.y))
		love.graphics.rotate(p.rot)
		love.graphics.rectangle("fill", -p.size / 2, -p.size / 4, p.size, p.size / 2)
		love.graphics.pop()
	end
	for _, t in ipairs(FX.texts) do
		UI.shadowText(t.s, UI.mid, t.x - 150, math.floor(t.y), 300, t.color)
	end
	if FX.flash > 0 then
		love.graphics.setColor(1, 1, 1, FX.flash * 3)
		love.graphics.rectangle("fill", -20, -20, 440, 640)
	end
	love.graphics.setColor(1, 1, 1)
end
