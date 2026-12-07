-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- Delete and paste
vim.keymap.set("x", "p", [["_dP]])

-- Word shifting (Alt+Left/Right)
-- Ghostty (and most macOS terminals) send Alt-Left/Alt-Right as literal
-- `ESC b` / `ESC f` rather than a true CSI arrow-key sequence, so map
-- <M-b>/<M-f> directly instead of <M-Left>/<M-Right> (which never arrive).
vim.keymap.set({ "n", "v" }, "<M-b>", "b", { desc = "Word back" })
vim.keymap.set({ "n", "v" }, "<M-f>", "w", { desc = "Word forward" })
vim.keymap.set("i", "<M-b>", "<C-o>b", { desc = "Word back" })
vim.keymap.set("i", "<M-f>", "<C-o>w", { desc = "Word forward" })

-- Scroll a fixed 10 lines with <C-d>/<C-u>.
-- Note: we deliberately don't rely on `vim.opt.scroll`, because 'scroll'
-- is a window-local option that Neovim silently recalculates to half the
-- window height whenever a window is created/resized
vim.keymap.set({ "n", "v" }, "<C-d>", "10<C-d>", { desc = "Scroll down 10 lines" })
vim.keymap.set({ "n", "v" }, "<C-u>", "10<C-u>", { desc = "Scroll up 10 lines" })

-- Window resizing
vim.keymap.set("n", "<A-k>", "<cmd>resize +5<cr>", { desc = "Increase Window Height" })
vim.keymap.set("n", "<A-j>", "<cmd>resize -5<cr>", { desc = "Decrease Window Height" })
vim.keymap.set("n", "<A-h>", "<cmd>vertical resize -5<cr>", { desc = "Decrease Window Width" })
vim.keymap.set("n", "<A-l>", "<cmd>vertical resize +5<cr>", { desc = "Increase Window Width" })
vim.keymap.set("n", "<A-K>", "<cmd>resize +30<cr>", { desc = "Increase Window Height" })
vim.keymap.set("n", "<A-J>", "<cmd>resize -30<cr>", { desc = "Decrease Window Height" })
vim.keymap.set("n", "<A-H>", "<cmd>vertical resize -30<cr>", { desc = "Decrease Window Width" })
vim.keymap.set("n", "<A-L>", "<cmd>vertical resize +30<cr>", { desc = "Increase Window Width" })
--
-- Allow block moving up and down in visual mode
vim.keymap.set("v", "J", ":m '>+1<CR>gv=gv")
vim.keymap.set("v", "K", ":m '<-2<CR>gv=gv")

-- Give me the hash symbol
vim.keymap.set("i", "<M-3>", "#", { noremap = true, silent = true })
vim.keymap.set("n", "<M-3>", "#", { noremap = true, silent = true })
vim.keymap.set("c", "<M-3>", "#", { noremap = true, silent = true })

-- Copy filename (relative to .git root, fallback to cwd-relative)
vim.keymap.set("n", "<leader>fz", function()
  local full_path = vim.fn.expand("%:p")
  local git_root =
    vim.fn.systemlist("git -C " .. vim.fn.shellescape(vim.fn.expand("%:p:h")) .. " rev-parse --show-toplevel")[1]
  local filename
  if git_root and git_root ~= "" and vim.fn.isdirectory(git_root) == 1 then
    filename = full_path:sub(#git_root + 2)
  else
    filename = vim.fn.expand("%:.")
  end
  vim.fn.setreg("+", filename)
  print("Copied filename: " .. filename)
end, { desc = "Copy relative filename" })

vim.keymap.set("n", "<leader>fZ", function()
  local filename = vim.fn.expand("%:p")
  vim.fn.setreg("+", filename)
  print("Copied filename: " .. filename)
end, { desc = "Copy full filename" })

-- Provide keymap to close all buffers including current one
vim.keymap.set("n", "<leader>ba", ":%bd<CR>", { desc = "Delete all buffers" })

-- Insert current time (HH:MM:SS)
vim.keymap.set({ "n", "v" }, "xvn", function()
  local time = os.date("%H:%M:%S")
  local mode = vim.fn.mode()
  if mode == "v" or mode == "V" or mode == "\22" then
    vim.cmd("normal! c")
    vim.api.nvim_put({ time }, "c", false, true)
  else
    vim.api.nvim_put({ time }, "c", true, true)
  end
end, { desc = "Insert current time (HH:MM:SS)" })

-- Open daily file (YYYY/MM/YY-MM-YYYY.md)
vim.keymap.set("n", "<leader>xfdn", function()
  local date = os.date("*t")
  local year = string.format("%04d", date.year)
  local month = string.format("%02d", date.month)
  local day = string.format("%02d", date.day)

  -- Format: YYYY/MM/YY-MM-YYYY.md
  local daily_file = string.format("diary/%s/%s/%s-%s-%s.md", year, month, day, month, year)

  -- Check if file exists
  local file = io.open(daily_file, "r")
  if file then
    file:close()
    vim.cmd("edit " .. daily_file)
  else
    print("Daily file does not exist: " .. daily_file)
    print("Looking for generate-eod.sh script in the repo...")
    local script_path = vim.fn.system("fd --type f 'generate-eod.sh' --max-results 1"):gsub("%s+$", "")
    if script_path ~= "" then
      print("Found generate-eod.sh script: " .. script_path)
      -- Call the script to generate the daily file.
      vim.fn.system(script_path)
      vim.cmd("edit " .. daily_file)
    else
      print("No generate-eod.sh script found in the repo.")
    end
  end
end, { desc = "Open daily note" })

-- Calculate hours worked from time_started/time_ended in the diary frontmatter.
-- Subtracts the `lunch:` value (e.g. 30m or 1h; blank = none), rounds down
-- to the nearest half hour and writes the result to hours_worked.
vim.keymap.set("n", "<leader>xfdh", function()
  local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)

  local function parse(key)
    for _, line in ipairs(lines) do
      local y, mo, d, h, mi, s = line:match("^" .. key .. ":%s*(%d+)-(%d+)-(%d+)T(%d+):(%d+):(%d+)")
      if y then
        return os.time({ year = y, month = mo, day = d, hour = h, min = mi, sec = s })
      end
    end
  end

  local started, ended = parse("time_started"), parse("time_ended")
  if not started or not ended then
    vim.notify("time_started / time_ended not found in frontmatter", vim.log.levels.ERROR)
    return
  end

  local hours_idx
  local lunch_hours = 0
  for i, line in ipairs(lines) do
    if line:match("^hours_worked:") then
      hours_idx = i
    end
    local n, unit = line:match("^lunch:%s*(%d+%.?%d*)([hm])")
    if n then
      lunch_hours = tonumber(n) / (unit == "m" and 60 or 1)
    end
  end
  if not hours_idx then
    vim.notify("hours_worked: line not found in frontmatter", vim.log.levels.ERROR)
    return
  end

  local hours = math.max(0, math.floor(((ended - started) / 3600 - lunch_hours) * 2) / 2)

  vim.api.nvim_buf_set_lines(0, hours_idx - 1, hours_idx, false, { string.format("hours_worked: %g", hours) })
  vim.notify("hours_worked: " .. string.format("%g", hours))
end, { desc = "Calculate hours worked" })

-- Show changed files on branch vs origin
vim.keymap.set("n", "<leader>gE", function()
  Snacks.picker.pick({
    finder = function(opts, ctx)
      local cwd = ctx:git_root()
      ctx.picker:set_cwd(cwd)
      return require("snacks.picker.source.proc").proc(
        ctx:opts({
          cmd = "git",
          args = { "diff", "--name-only", "origin/HEAD" },
          cwd = cwd,
          transform = function(item)
            if item.text == "" then
              return false
            end
            item.file = item.text
            item.cwd = cwd
          end,
        }),
        ctx
      )
    end,
    format = "file",
    preview = "file",
  })
end, { desc = "Git Diff branch files" })
