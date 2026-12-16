---Read the current Typst line through its existing syntax tree.
local M = {}

local range_body = require("config.snippets.shared.math_edits").range_body

---@class SnipTypstOperand: SnipMathOperand
---@field delimiters? string Body of a recognized outer delimiter pair.

local operands = {
  math_letter = true,
  math_identifier = true,
  math_number = true,
  math_field_access = true,
  math_attachment = true,
  math_delimited = true,
  math_call = true,
  math_application = true,
  string = true,
}

local function end_column(node)
  local _, col = node:end_()
  return col
end

local function node_source(source, node, stop)
  local _, col = node:start()
  return source:sub(col + 1, math.min(end_column(node), stop))
end

---A complete pair can change shape; text outside it remains part of the operand.
local function delimiters(source, node)
  if node:type() == "math_call" then
    local name = node:field("function")[1]
    if not name or node_source(source, name, #source) ~= "lr" then
      return nil
    end
    local args = node:field("arguments")[1]
    local sequence = args and args:named_child(0)
    local pair = sequence and sequence:named_child(0)
    if not pair or pair:type() ~= "math_delimited" then
      return nil
    end
    local _, start = args:start()
    local _, first = pair:start()
    if first ~= start + 1 or end_column(pair) ~= end_column(args) - 1 then
      return nil
    end
    node = pair
  end
  if node:type() ~= "math_delimited" then
    return nil
  end
  local open, close = node:field("open")[1], node:field("close")[1]
  if open and close and not close:missing() then
    local _, last = close:start()
    return source:sub(end_column(open) + 1, last)
  end
end

---Read a cursor prefix or LuaSnip's independent preview source.
---Runtime matching reuses the buffer parser; previews parse an isolated math line.
---The tree owns tokens, comments, strings and grouping.
---@param source string
---@param stop? integer Zero-based byte column after the operand.
---@return SnipTypstOperand?
function M.read(source, stop)
  stop = stop or #source
  if stop == 0 then
    return nil
  end
  local row = vim.api.nvim_win_get_cursor(0)[1] - 1
  local tree
  if vim.api.nvim_get_current_line():sub(1, #source) == source then
    tree = vim.treesitter.get_parser(0, "typst"):parse(false)[1]
  else
    source, stop, row = "$ " .. source, stop + 2, 0
    tree = vim.treesitter.get_string_parser(source .. " $", "typst", { injections = { typst = "" } }):parse(false)[1]
  end
  local node = tree:root():descendant_for_range(row, stop - 1, row, stop)
  while node and not operands[node:type()] do
    node = node:parent()
  end
  if not node then
    return nil
  end
  local parent = node:parent()
  while parent and operands[parent:type()] and not parent:has_error() do
    local er, ec = parent:end_()
    if er ~= row or ec > #source then
      break
    end
    node, parent = parent, parent:parent()
  end
  local sr, first, er = node:range()
  if sr ~= row or er ~= row or node:has_error() then
    return nil
  end

  local base = node:field("base")[1] or node
  local base_end = math.min(end_column(base), stop)
  local fields = {}
  for name, marker in pairs({ subscript = "_", superscript = "^" }) do
    local value = node:field(name)[1]
    if value then
      local _, col = value:start()
      if col < stop then
        fields[#fields + 1] = { node = value, col = col, marker = marker }
      end
    end
  end
  table.sort(fields, function(a, b)
    return a.col < b.col
  end)
  local scripts, previous = {}, base_end
  for _, field in ipairs(fields) do
    local last = math.min(end_column(field.node), stop)
    scripts[#scripts + 1] = {
      marker = field.marker,
      source = source:sub(previous + 1, last),
      content = range_body(node_source(source, field.node, stop)),
    }
    previous = last
  end
  return {
    source = source:sub(first + 1, stop),
    base = source:sub(first + 1, base_end),
    scripts = scripts,
    delimiters = delimiters(source, base),
  }
end

return M
