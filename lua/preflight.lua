local M = {}

local notified = {}

local function executable(command)
	return vim.fn.executable(command) == 1
end

function M.notify_once(key, message, level)
	if notified[key] then
		return
	end
	notified[key] = true
	vim.schedule(function()
		vim.notify(message, level or vim.log.levels.WARN, { title = "dotfiles preflight" })
	end)
end

function M.treesitter_ready()
	local missing = {}
	if not executable("tree-sitter") then
		table.insert(missing, "tree-sitter-cli >= 0.26.1")
	end
	if not (executable("cc") or executable("gcc") or executable("clang")) then
		table.insert(missing, "a C compiler (cc/gcc/clang)")
	end
	if not executable("curl") then
		table.insert(missing, "curl")
	end
	if not executable("tar") then
		table.insert(missing, "tar")
	end

	if #missing > 0 then
		M.notify_once(
			"treesitter-tools",
			"Treesitter parser installation skipped. Missing: "
				.. table.concat(missing, ", ")
				.. ". Run ~/dotfile/install_dependencies_ubuntu.sh, then :TSUpdate.",
			vim.log.levels.ERROR
		)
		return false
	end
	return true
end

function M.filter_lsp_servers(servers)
	local result = {}
	local skipped = {}
	local runtime_for_server = {
		gopls = "go",
		zuban = "python3",
	}

	for _, server in ipairs(servers) do
		local runtime = runtime_for_server[server]
		if server == "clangd" and vim.uv.os_uname().sysname == "Darwin" and executable("/usr/bin/clangd") then
			-- macOS 已有 Command Line Tools 的 clangd，无需重复下载整套 LLVM 包。
		elseif runtime and not executable(runtime) then
			table.insert(skipped, server .. " (needs " .. runtime .. ")")
		else
			table.insert(result, server)
		end
	end

	if #skipped > 0 then
		M.notify_once(
			"lsp-runtimes",
			"Mason skipped: " .. table.concat(skipped, ", ") .. ". Run ~/dotfile/install_dependencies_ubuntu.sh.",
			vim.log.levels.WARN
		)
	end
	return result
end

return M
