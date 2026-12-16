vim.api.nvim_create_user_command("SudoWrite", function()
  local file = vim.api.nvim_buf_get_name(0)
  if file == "" or vim.bo.buftype ~= "" then
    error("SudoWrite requires a named file buffer", 0)
  end
  local temporary, modified = vim.fn.tempname(), vim.bo.modified
  local ok, err = pcall(function()
    -- Ordinary file writing owns encoding, BOM and line endings.
    vim.cmd.write({
      args = { temporary },
      bang = true,
      mods = {
        silent = true,
        noautocmd = true,
        keepalt = true,
      },
    })
    -- Ex shell commands may autowrite a modified buffer. These bytes have
    -- already been serialized; keep this as the only write transaction.
    vim.bo.modified = false
    -- Use Ex's terminal for sudo authentication and pass already serialized bytes.
    vim.cmd(
      "silent !sudo tee -- "
        .. vim.fn.shellescape(file, true)
        .. " < "
        .. vim.fn.shellescape(temporary, true)
        .. " > /dev/null"
    )
    if vim.v.shell_error ~= 0 then
      error("SudoWrite failed (exit " .. vim.v.shell_error .. ")", 0)
    end
    vim.cmd("silent keepalt edit!")
  end)
  vim.fn.delete(temporary)
  if not ok then
    vim.bo.modified = modified
    error(err, 0)
  end
end, { desc = "Write current file with sudo" })
