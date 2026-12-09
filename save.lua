-- Data yang disimpan: skor tertinggi, jumlah koin, dan barang yang sudah dibeli.

Save = { best = 0, coins = 0, owned = {}, mute = false }

-- Harga aksesoris (urutan sama dengan Accessories di skin.lua)
AccessoryPrice = { 0, 60, 35, 25, 15 }

local FILE = "save.txt"

function Save.load()
	if not love.filesystem.getInfo(FILE) then return end
	local text = love.filesystem.read(FILE) or ""
	Save.best = tonumber(text:match("best=(%d+)")) or 0
	Save.coins = tonumber(text:match("coins=(%d+)")) or 0
	Save.mute = text:match("mute=1") ~= nil
	local owned = text:match("owned=([%w,]*)") or ""
	for key in owned:gmatch("[^,]+") do Save.owned[key] = true end
end


function Save.write()
	local keys = {}
	for k in pairs(Save.owned) do keys[#keys + 1] = k end
	table.sort(keys)
	love.filesystem.write(FILE, string.format("best=%d\ncoins=%d\nowned=%s\nmute=%d\n",
		Save.best, Save.coins, table.concat(keys, ","), Save.mute and 1 or 0))
end


-- kind: "char", "color", atau "acc"
function Save.price(kind, i)
	if kind == "char" then return Characters[i].price
	elseif kind == "acc" then return AccessoryPrice[i]
	else return Colors[i].price end
end


function Save.isOwned(kind, i)
	if Save.price(kind, i) == 0 or Save.owned[kind .. i] then return true end
	-- warna bawaan karakter yang sudah dimiliki otomatis terbuka
	if kind == "color" then
		for c = 1, #Characters do
			if (Characters[c].defaultBody == i or Characters[c].defaultWing == i) and Save.isOwned("char", c) then
				return true
			end
		end
	end
	return false
end


-- Beli barang. Mengembalikan true kalau berhasil (atau sudah punya).
function Save.buy(kind, i)
	if Save.isOwned(kind, i) then return true end
	local price = Save.price(kind, i)
	if Save.coins < price then return false end
	Save.coins = Save.coins - price
	Save.owned[kind .. i] = true
	Save.write()
	return true
end
