-- Shows the command line (: / ? and input prompts) inside lualine.
-- Neovim sends us its contents instead of drawing it on its own row.
local M = {}

local levels = {} -- nested command lines, e.g. <C-r>= while typing a command
local last = nil

local function current()
	return levels[#levels]
end

-- Neovim only shows its completion popup for an external command line if a
-- window marks where that is. A one-cell float over the ":" does the job.
local anchor = { buf = nil, win = nil }

local function close_anchor()
	if anchor.win and vim.api.nvim_win_is_valid(anchor.win) then
		pcall(vim.api.nvim_win_close, anchor.win, true)
	end
	anchor.win = nil
end

local function update_anchor()
	local c = current()
	if not c or c.prefix ~= ":" or vim.fn.getcmdwintype() ~= "" then
		close_anchor()
		return
	end
	if anchor.win and vim.api.nvim_win_is_valid(anchor.win) then
		return
	end
	local bar = vim.api.nvim_eval_statusline(vim.o.statusline, { maxwidth = vim.o.columns }).str
	local at = bar:find(":" .. vim.fn.strtrans(c.text:sub(1, 1)), 1, true)
	if not at then
		return
	end
	if not (anchor.buf and vim.api.nvim_buf_is_valid(anchor.buf)) then
		anchor.buf = vim.api.nvim_create_buf(false, true)
		vim.api.nvim_buf_set_lines(anchor.buf, 0, -1, false, { ":" })
	end
	anchor.win = vim.api.nvim_open_win(anchor.buf, false, {
		relative = "editor",
		row = vim.o.lines - vim.o.cmdheight - 1,
		col = vim.fn.strdisplaywidth(bar:sub(1, at - 1)),
		width = 1,
		height = 1,
		style = "minimal",
		border = "none",
		focusable = false,
		noautocmd = true,
		zindex = 200, -- below the completion popup
		_cmdline_offset = 0,
	})
	vim.wo[anchor.win].winhighlight = "Normal:lualine_c_normal,NormalFloat:lualine_c_normal"
end

-- Dialogs such as "Save changes?" print the question over the bar, which would
-- hide the choices, so print those below the question too.
local function update_dialog()
	local c = current()
	if c and vim.api.nvim_get_mode().mode == "r?" and not vim.startswith(c.prefix, "replace with") then
		vim.api.nvim_echo({ { vim.trim(c.prefix .. c.text), "Question" } }, false, {})
	end
end

local function draw()
	local ok, lualine = pcall(require, "lualine")
	if ok then
		pcall(lualine.refresh, { place = { "statusline" }, force = true })
	end
	pcall(update_anchor)
	pcall(update_dialog)
	vim.api.nvim__redraw({ statusline = true, flush = true })
end

local function refresh(event)
	local c = current()
	local key = c and table.concat({ #levels, c.prefix, c.text, c.pos, c.special or "" }, "\0") or ""
	-- A dialog is reprinted after a wrong key, so its choices must be too
	local reprinted = c and event == "cmdline_show" and vim.api.nvim_get_mode().mode == "r?"
	if key == last and not reprinted then
		return
	end
	last = key
	-- Draw right away when allowed, so completion finds the anchor in time
	if vim.in_fast_event() then
		vim.schedule(draw)
	else
		draw()
	end
end

function M.active()
	return current() ~= nil
end

function M.inactive()
	return current() == nil
end

local function escape(s)
	return (vim.fn.strtrans(s):gsub("%%", "%%%%"))
end

-- lualine component
function M.component(self)
	local c = current()
	if not c then
		return ""
	end
	local before = c.text:sub(1, c.pos)
	local rest = c.text:sub(c.pos + 1)
	local under = vim.fn.strcharpart(rest, 0, 1)
	local after = rest:sub(#under + 1)
	if c.special then
		under, after = c.special, rest
	end

	-- Keep the cursor visible in long commands
	local room = math.max(20, vim.o.columns - 50)
	local len = vim.fn.strchars(before)
	if len > room then
		before = "…" .. vim.fn.strcharpart(before, len - room + 1)
		len = room
	end
	after = vim.fn.strcharpart(after, 0, math.max(0, room - len))

	local normal = self:get_default_hl()
	return table.concat({
		escape(c.prefix),
		escape(before),
		"%#CmdlineCursor#",
		under == "" and " " or escape(under),
		normal,
		escape(after),
	})
end

function M.setup()
	local function set_hl()
		vim.api.nvim_set_hl(0, "CmdlineCursor", { reverse = true })
	end
	set_hl()
	vim.api.nvim_create_autocmd("ColorScheme", { callback = set_hl })

	local ns = vim.api.nvim_create_namespace("kay_cmdline")
	vim.ui_attach(ns, { ext_cmdline = true }, function(event, ...)
		if event == "cmdline_show" then
			local content, pos, firstc, prompt, indent, level = ...
			local text = {}
			for _, chunk in ipairs(content) do
				text[#text + 1] = chunk[2]
			end
			for i = #levels, level + 1, -1 do
				levels[i] = nil
			end
			levels[math.min(level, #levels + 1)] = {
				prefix = (firstc or "") .. (prompt or ""):gsub("\n", " ") .. (" "):rep(indent or 0),
				text = table.concat(text),
				pos = pos,
			}
		elseif event == "cmdline_pos" then
			local pos = ...
			if current() then
				current().pos, current().special = pos, nil
			end
		elseif event == "cmdline_special_char" then
			local char = ...
			if current() then
				current().special = char
			end
		elseif event == "cmdline_hide" then
			local level = ...
			for i = #levels, level, -1 do
				levels[i] = nil
			end
		else
			return
		end
		refresh(event)
	end)
end

return M
