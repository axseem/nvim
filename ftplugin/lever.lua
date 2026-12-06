-- Lever (.lvr) filetype settings: tabs (visual width 4) + live `lever check` + `lever fmt`
vim.bo.commentstring = "// %s"
vim.bo.expandtab = false
vim.bo.tabstop = 4
vim.bo.shiftwidth = 4
vim.bo.softtabstop = 0

local ns = vim.api.nvim_create_namespace("lever-check")

local function find_lever_bin()
	if vim.fn.executable("lever") == 1 then
		return "lever"
	end
	local local_bin = vim.fn.expand("~/me/project/lever/lang/compiler/_build/default/src/main.exe")
	if vim.fn.executable(local_bin) == 1 then
		return local_bin
	end
	return nil
end

local function parse_lever_diags(output, buf_path)
	local diags = {}
	local real_buf = vim.uv.fs_realpath(buf_path) or buf_path
	local lines = vim.split(output, "\n", { plain = true })
	local i = 1
	while i <= #lines do
		local line = lines[i]
		-- Format: [RULE] path:line:col: message
		local rule, file, lnum, col, msg = line:match("^%[([^%]]+)%]%s+(.-):(%d+):(%d+):%s*(.+)$")
		if rule then
			local real_file = vim.uv.fs_realpath(file) or file
			if real_file == real_buf or file == buf_path then
				local full_msg = "[" .. rule .. "] " .. msg
				if i + 1 <= #lines then
					local fix = lines[i + 1]:match("^%s+fix:%s*(.+)$")
					if fix then
						full_msg = full_msg .. "\nfix: " .. fix
						i = i + 1
					end
				end
				table.insert(diags, {
					lnum = math.max(0, tonumber(lnum) - 1),
					col = math.max(0, tonumber(col) - 1),
					severity = vim.diagnostic.severity.ERROR,
					source = "lever",
					message = full_msg,
				})
			end
		end
		i = i + 1
	end
	return diags
end

local function run_lever_check(bufnr)
	if not vim.api.nvim_buf_is_valid(bufnr) then
		return
	end
	local bin = find_lever_bin()
	if not bin then
		return
	end
	local path = vim.api.nvim_buf_get_name(bufnr)
	if path == "" or vim.fn.filereadable(path) ~= 1 then
		return
	end
	vim.system({ bin, "check", path }, { text = true }, function(res)
		local out = (res.stdout or "") .. "\n" .. (res.stderr or "")
		local diags = (res.code == 0) and {} or parse_lever_diags(out, path)
		vim.schedule(function()
			if vim.api.nvim_buf_is_valid(bufnr) then
				vim.diagnostic.set(ns, bufnr, diags, {})
			end
		end)
	end)
end

local function format_lever_buf(bufnr)
	local bin = find_lever_bin()
	if not bin then
		return
	end
	local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
	local input = table.concat(lines, "\n") .. "\n"
	local res = vim.system({ bin, "fmt", "--stdin" }, { text = true, stdin = input }):wait()
	if res.code == 0 and res.stdout and res.stdout ~= "" and res.stdout ~= input then
		local view = vim.fn.winsaveview()
		local out_lines = vim.split(res.stdout:gsub("\n$", ""), "\n", { plain = true })
		vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, out_lines)
		vim.fn.winrestview(view)
	end
end

local grp = vim.api.nvim_create_augroup("lever-buf-" .. vim.api.nvim_get_current_buf(), { clear = true })
vim.api.nvim_create_autocmd("BufWritePre", {
	group = grp,
	buffer = 0,
	callback = function(ev)
		format_lever_buf(ev.buf)
	end,
})
vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost" }, {
	group = grp,
	buffer = 0,
	callback = function(ev)
		run_lever_check(ev.buf)
	end,
})
run_lever_check(vim.api.nvim_get_current_buf())
