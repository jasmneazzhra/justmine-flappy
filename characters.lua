-- Pixel art semua karakter.
-- Setiap huruf = 1 pixel (di layar digambar 4x lebih besar). Titik (.) = transparan.
--
-- Huruf dengan warna tetap:
--   K garis gelap   E putih mata   P pupil   O oranye (paruh/kaki)
--   R merah         C pipi pink    Y kuning  H putih (kepala elang)   F taring
-- Huruf yang warnanya bisa diganti pemain:
--   B badan   D badan gelap   L badan terang
--   W sayap   V sayap gelap
--
-- Sayap ditulis terpisah dalam 3 gerakan (up, mid, down) lalu ditimpa ke badan.
-- Angka di [ ] = nomor baris badan (mulai dari 0).
-- eyes = posisi mata {x, y, lebar} untuk kacamata. head = {x tengah, y atas} untuk topi.
-- defaultBody / defaultWing = nomor warna di daftar Colors (skin.lua).
-- price = harga dalam koin (0 = gratis).
-- ability = kemampuan khusus:
--   jump = kekuatan lompat, gravity = cepat jatuh, maxFall = batas kecepatan jatuh,
--   shrink = kotak tabrakan dikecilkan (pixel), night = koin 2x saat malam.

Characters = {
	{
		name = "Burung",
		price = 0,
		ability = { label = "SEIMBANG", jump = -7, gravity = 0.25, maxFall = 10, shrink = 0 },
		defaultBody = 1, defaultWing = 11,
		body = {
			".....KKKKKK......",
			"...KKLLBBBKKK....",
			"..KLLBBBBKEEEK...",
			".KBBBBBBBKEKEK...",
			"KBBBBBBBBKEKEK...",
			"KBBBBBBBBBKKKKKK.",
			"KBBBBBBBBCKOOOOOK",
			".KBBBBBBBBKRRRRK.",
			"..KKBBLLLLKKKKK..",
			"...KBLLLLLLBK....",
			"....KDDDDDDK.....",
			".....KKKKKK......",
		},
		wings = {
			up   = { [1] = ".KK", [2] = "KWWK", [3] = "KWWWKK", [4] = "KWWWWWK", [5] = ".KVVVVK", [6] = "..KKKK" },
			mid  = { [3] = ".KKKK", [4] = "KWWWWK", [5] = "KWWWWWK", [6] = "KWWWWWK", [7] = ".KVVVK", [8] = "..KKK" },
			down = { [4] = ".KKKKK", [5] = ".KWWWWK", [6] = ".KWWWWWK", [7] = "..KWWWWK", [8] = "...KVVK", [9] = "....KK" },
		},
		eyes = { {10, 2, 3} },
		head = {8, 0},
	},
	{
		name = "Elang",
		price = 30,
		ability = { label = "LOMPAT KUAT", jump = -8.2, gravity = 0.32, maxFall = 11, shrink = 0 },
		defaultBody = 8, defaultWing = 8,
		body = {
			"........KKKKKK.....",
			"......KKHHHHHHK....",
			".....KHHHHHKKKHK...",
			"....KHHHHHHEPHHKK..",
			"...KBHHHHHHHHHKYYK.",
			"..KBBBHHHHHHHKYYYYK",
			".KBBBBBBHHHHHKKKOK.",
			"KBBBBBBBBBBBBK..K..",
			"KDBBBBBBBBBBBK.....",
			".KDDBBBBBBBBK......",
			"..KKDDDDDDDK.......",
			"....KYK.KYK........",
		},
		wings = {
			up   = { [2] = ".K.K", [3] = "KWKWK", [4] = "KWWWK", [5] = "KWWWWK", [6] = ".KVVVK", [7] = "..KKK" },
			mid  = { [6] = ".KKKKKKK", [7] = "KWWWWWWWK", [8] = "KVWWWWWWK", [9] = ".KVVVVVK", [10] = "..KKKKK" },
			down = { [7] = ".KKKKKKK", [8] = "KWWWWWWK", [9] = "KWWWWWK", [10] = ".KVVVK", [11] = "..KKK" },
		},
		eyes = { {11, 3, 2} },
		head = {11, 0},
	},
	{
		name = "Kelelawar",
		price = 50,
		ability = { label = "BADAN MUNGIL", jump = -7, gravity = 0.25, maxFall = 10, shrink = 4, night = true },
		defaultBody = 5, defaultWing = 10,
		body = {
			".......K.....K.......",
			".......KK...KK.......",
			".......KBKKKBK.......",
			"......KBBBBBBBK......",
			"......KBEPBEPBK......",
			"......KBBBBBBBK......",
			"......KBBFBFBBK......",
			".......KLLLLLK.......",
			".......KDLLLDK.......",
			"........KDDDK........",
			".........KKK.........",
		},
		wings = {
			up = {
				[0] = "KK.................KK",
				[1] = "KWKK.............KKWK",
				[2] = ".KWWKK.........KKWWK.",
				[3] = ".KWVWWK.......KWWVWK.",
				[4] = "..KVWVK.......KVWVK..",
				[5] = "...K.K.........K.K...",
			},
			mid = {
				[3] = "KKKKKK.........KKKKKK",
				[4] = "KWWWWWK.......KWWWWWK",
				[5] = ".KWVWVK.......KVWVWK.",
				[6] = "..K.K.K.......K.K.K..",
			},
			down = {
				[5] = ".....KK.......KK.....",
				[6] = "...KKWWK.....KWWKK...",
				[7] = ".KKWWVWK.....KWVWWKK.",
				[8] = "KWWVWVK.......KVWVWWK",
				[9] = "K.K.K...........K.K.K",
			},
		},
		eyes = { {8, 4, 2}, {11, 4, 2} },
		head = {10, 1},
	},
	{
		name = "Burung Hantu",
		price = 80,
		ability = { label = "JATUH PELAN", jump = -6, gravity = 0.18, maxFall = 4.5, shrink = 0, night = true },
		defaultBody = 8, defaultWing = 8,
		body = {
			"...K.........K...",
			"...KBK.....KBK...",
			"...KBBKKKKKBBK...",
			"..KBBBBBBBBBBBK..",
			".KBLLLBBBBBLLLBK.",
			".KLYYYLBBBLYYYLK.",
			".KLYPYLBOBLYPYLK.",
			".KLYYYLBOBLYYYLK.",
			".KBLLLBBBBBLLLBK.",
			".KBBBLLLLLLLBBBK.",
			"..KBBLDLDLDLBBK..",
			"...KBBLLLLLBBK...",
			"....KKOKKKOKK....",
		},
		wings = {
			up   = { [4] = ".K.............K.", [5] = "KWK...........KWK", [6] = "KWK...........KWK", [7] = "KVK...........KVK", [8] = ".K.............K." },
			mid  = { [6] = ".K.............K.", [7] = "KWK...........KWK", [8] = "KWK...........KWK", [9] = "KVK...........KVK", [10] = ".K.............K." },
			down = { [8] = ".K.............K.", [9] = "KWK...........KWK", [10] = "KWK...........KWK", [11] = "KVK...........KVK", [12] = ".K.............K." },
		},
		eyes = { {3, 5, 3}, {11, 5, 3} },
		head = {8, 2},
	},
}
