-- Siang & malam. Malam di skor 15-29, siang lagi 30-44, dan seterusnya.

Sky = { night = 0, t = 0, stars = {} }

local MOON = {
	{ 3, 0, 4, 1, "fff3c4" }, { 1, 1, 8, 2, "fff3c4" }, { 0, 3, 10, 4, "fff3c4" },
	{ 1, 7, 8, 2, "fff3c4" }, { 3, 9, 4, 1, "fff3c4" },
	{ 2, 3, 2, 2, "e6d59a" }, { 6, 6, 2, 1, "e6d59a" }, { 5, 2, 1, 1, "e6d59a" },
}
for _, r in ipairs(MOON) do
	local h = r[5]
	r[5] = { tonumber(h:sub(1, 2), 16) / 255, tonumber(h:sub(3, 4), 16) / 255, tonumber(h:sub(5, 6), 16) / 255 }
end

function Sky.load()
	for i = 1, 45 do
		Sky.stars[i] = {
			x = love.math.random(0, 99) * 4, y = love.math.random(0, 85) * 4,
			size = (love.math.random() < 0.25) and 4 or 2,
			phase = love.math.random() * 6,
		}
	end
end


function Sky.isNightScore(s)
	return math.floor(s / 15) % 2 == 1
end


function Sky.isNight()
	return Sky.night > 0.5
end


function Sky.update(dt, s)
	Sky.t = Sky.t + dt
	local target = Sky.isNightScore(s) and 1 or 0
	if Sky.night < target then
		Sky.night = math.min(target, Sky.night + dt * 0.6)
	elseif Sky.night > target then
		Sky.night = math.max(target, Sky.night - dt * 0.6)
	end
end


function Sky.reset()
	Sky.night = 0
end


-- Digambar setelah latar & tanah, sebelum pipa & karakter
function Sky.draw()
	local n = Sky.night
	if n <= 0 then return end

	love.graphics.setColor(0.05, 0.07, 0.22, 0.62 * n)
	love.graphics.rectangle("fill", -20, -20, 440, 640)

	for _, st in ipairs(Sky.stars) do
		local tw = 0.5 + 0.5 * math.sin(Sky.t * 2 + st.phase)
		love.graphics.setColor(1, 1, 1, n * (0.35 + 0.65 * tw))
		love.graphics.rectangle("fill", st.x, st.y, st.size, st.size)
	end

	-- bulan
	for _, r in ipairs(MOON) do
		local c = r[5]
		love.graphics.setColor(c[1], c[2], c[3], n)
		love.graphics.rectangle("fill", 300 + r[1] * 5, 60 + r[2] * 5, r[3] * 5, r[4] * 5)
	end
	love.graphics.setColor(1, 1, 1)
end


-- Warna tulisan: biru tua saat siang, putih saat malam
function Sky.textColor()
	local a, b, n = UI.INK, UI.WHITE, Sky.night
	return { a[1] + (b[1] - a[1]) * n, a[2] + (b[2] - a[2]) * n, a[3] + (b[3] - a[3]) * n }
end
