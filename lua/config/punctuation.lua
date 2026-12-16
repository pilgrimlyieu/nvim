local M = {}

-- 前两个值是左、右定界符；
-- group：mini.ai 的文本对象分组（B：匹配括号；Q：匹配引号）；
-- id：mini.surround 的快捷标识；
-- ascii：对应的半角符号，供 Flash 等价搜索和 surround 查找使用。
M.pairs = {
  { "（", "）", group = "B", id = "p", ascii = "()" },
  { "【", "】", group = "B", id = "k", ascii = "[]" },
  { "《", "》", group = "B", id = "j", ascii = "<>" },
  { "〈", "〉", group = "B", ascii = "<>" },
  { "［", "］", group = "B", ascii = "[]" },
  { "｛", "｝", group = "B", ascii = "{}" },
  { "＜", "＞", group = "B", ascii = "<>" },
  { "＇", "＇", group = "Q", ascii = "''" },
  { "＂", "＂", group = "Q", ascii = '""' },
  { "‘", "’", group = "Q", ascii = "''" },
  { "“", "”", group = "Q", ascii = '""' },
  { "「", "」", group = "Q", id = "u", ascii = "''" },
  { "『", "』", group = "Q", id = "U", ascii = '""' },
}
local extra = { ["."] = { "。" } }
for _, pair in ipairs(M.pairs) do
  for index = 1, 2 do
    local ascii, char = pair.ascii:sub(index, index), pair[index]
    if char ~= vim.fn.nr2char(ascii:byte() + 0xFEE0) then
      extra[ascii] = extra[ascii] or {}
      extra[ascii][#extra[ascii] + 1] = char
    end
  end
end

-- Match complete UTF-8 edges; same-pair nesting is outside this config's scope.
local function pattern(pair, trim)
  local space = trim and "%s*" or ""
  return vim.pesc(pair[1]) .. space .. "().-()" .. space .. vim.pesc(pair[2])
end

function M.textobjects()
  local result, groups = {}, { B = {}, Q = {} }
  for _, pair in ipairs(M.pairs) do
    local spec = { pattern(pair) }
    result[pair[1]], result[pair[2]] = spec, spec
    groups[pair.group][#groups[pair.group] + 1] = spec[1]
  end
  result.B, result.Q = { groups.B }, { groups.Q }
  return result
end

function M.surroundings()
  local result, inputs = {}, {}
  for _, pair in ipairs(M.pairs) do
    local spec = { input = { pattern(pair) }, output = { left = pair[1], right = pair[2] } }
    result[pair[1]], result[pair[2]] = spec, spec
    if pair.id then
      result[pair.id] = spec
    end
    inputs[pair.ascii] = inputs[pair.ascii] or {}
    inputs[pair.ascii][#inputs[pair.ascii] + 1] = pair
  end
  for ascii, group in pairs(inputs) do
    for index = 1, 2 do
      local trim = index == 1 and ascii:sub(1, 1) ~= ascii:sub(2, 2)
      local spaces = trim and "%s*" or ""
      local alternatives = { { "%b" .. ascii, "^." .. spaces .. "().-()" .. spaces .. ".$" } }
      if ascii:sub(1, 1) == ascii:sub(2, 2) then
        alternatives = { ascii:sub(1, 1) .. "().-()" .. ascii:sub(2, 2) }
      end
      for _, pair in ipairs(group) do
        alternatives[#alternatives + 1] = pattern(pair, trim)
      end
      result[ascii:sub(index, index)] = { input = { alternatives } }
    end
  end
  return result
end

---Extend Flash's character motions through its public dynamic config callback.
---Flash builds a fresh `search.mode` per invocation, so no re-wrap guard is needed.
---@param opts Flash.State.Config
function M.flash_char(opts)
  local mode = opts.search.mode
  if type(mode) ~= "function" then
    return
  end

  local function punctuation_mode(input)
    -- Letters, digits, and explicitly typed Unicode still match literally.
    if #input ~= 1 or not input:match("%p") then
      return mode(input)
    end

    -- U+FF01..U+FF5E are the fullwidth counterparts of ASCII ! through ~.
    local patterns = { mode(input), mode(vim.fn.nr2char(input:byte() + 0xFEE0)) }
    for _, char in ipairs(extra[input] or {}) do
      patterns[#patterns + 1] = mode(char)
    end
    -- Combine complete patterns so Flash retains t/T offsets and line limits.
    return [[\m\%(]] .. table.concat(patterns, [[\m\|]]) .. [[\m\)]]
  end

  opts.search.mode = punctuation_mode
end

return M
