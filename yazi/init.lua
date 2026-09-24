require("recycle-bin"):setup()

require("yatline"):setup({
	section_separator = { open = "\xee\x82\xb6", close = "\xee\x82\xb4" },
	part_separator = { open = "\xee\x82\xb7", close = "\xee\x82\xb5" },
	inverse_separator = { open = "\xee\x83\x96", close = "\xee\x83\x97" },
	display_header_line = false,
	component_positions = { "tab", "status" },
	show_background = true,
	style_a = {
		fg = "#14171d",
		bg_mode = { normal = "#e6c384", select = "#938aa9", un_set = "#7fb4ca" },
	},
	style_b = { bg = "#22262d", fg = "#c5c9c7" },
	style_c = { bg = "#14171d", fg = "#c8c093" },
	status_line = {
		left = {
			section_a = { { type = "string", name = "tab_mode" } },
			section_b = { { type = "string", name = "hovered_size" } },
			section_c = {
				{ type = "string", name = "hovered_path" },
				{ type = "coloreds", name = "count" },
			},
		},
		right = {
			section_a = { { type = "string", name = "disk_free" } },
			section_b = { { type = "string", name = "cursor_percentage" } },
			section_c = {
				{ type = "string", name = "hovered_file_extension", params = { true } },
				{ type = "coloreds", name = "permissions" },
			},
		},
	},
})

local _disk = { val = "", t = 0 }
function Yatline.string.get:disk_free()
	local now = os.time()
	if now - _disk.t > 5 then
		local h = io.popen("df -h . 2>/dev/null | awk 'NR==2{print $4}'")
		if h then
			_disk.val = h:read("*a"):gsub("%s+", "") .. " free"
			h:close()
		end
		_disk.t = now
	end
	return _disk.val
end
