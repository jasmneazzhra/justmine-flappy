-- Musik latar: memakai assets/backsound.ogg.
-- Kalau file itu tidak ada, dipakai musik chiptune cadangan yang dibuat dari kode
-- (melodi gelombang kotak + bass gelombang segitiga + ketukan noise).

Music = {}

local RATE = 22050
local BPM = 150

-- Nada (nomor MIDI), satu angka = 1/8 ketukan. 0 = diam.
local MELODY = {
	72, 76, 79, 76, 74, 72, 74, 76,   72, 76, 79, 84, 81, 79, 76, 74,
	72, 76, 79, 76, 74, 76, 72, 69,   67, 69, 72, 74, 76, 74, 72, 0,
	77, 81, 84, 81, 79, 77, 76, 74,   76, 79, 84, 79, 76, 74, 72, 74,
	77, 76, 74, 72, 74, 76, 79, 81,   79, 76, 74, 76, 72, 0, 72, 0,
}
-- Nada dasar bass untuk setiap bar (8 not per bar)
local BASS = { 48, 45, 41, 43, 41, 48, 38, 43 }

local function freq(m) return 440 * 2 ^ ((m - 69) / 12) end

local FILE = "assets/backsound.ogg"
local VOLUME = 0.5 -- ubah angka ini kalau musik terlalu keras/pelan (0 - 1)

local function generated()
	local step = math.floor(RATE * 60 / BPM / 2)
	local data = love.sound.newSoundData(#MELODY * step, RATE, 16, 1)

	for i = 0, #MELODY - 1 do
		local m = MELODY[i + 1]
		local root = BASS[math.floor(i / 8) + 1]
		local fm = (m > 0) and freq(m) or 0
		local fb = freq((i % 2 == 0) and root or root + 12)

		for j = 0, step - 1 do
			local t = (i * step + j) / RATE
			local pos = j / step
			local v = 0
			if fm > 0 then -- melodi
				local env = (1 - pos) ^ 1.2 * math.min(1, j / 80)
				v = v + (((t * fm) % 1 < 0.5) and 1 or -1) * 0.09 * env
			end
			local benv = (1 - pos) ^ 0.6 * math.min(1, j / 60) -- bass
			v = v + (4 * math.abs((t * fb) % 1 - 0.5) - 1) * 0.16 * benv
			if i % 2 == 1 then -- ketukan
				v = v + (love.math.random() * 2 - 1) * 0.035 * math.max(0, 1 - j / 600)
			end
			data:setSample(i * step + j, v)
		end
	end

	return love.audio.newSource(data)
end

function Music.load()
	if love.filesystem.getInfo(FILE) then
		Music.src = love.audio.newSource(FILE, "stream")
	else
		Music.src = generated()
	end
	Music.src:setLooping(true)
	Music.src:setVolume(VOLUME)
	Music.src:play()
end

function Music.pause() Music.src:pause() end
function Music.resume() Music.src:play() end
