---Typst-native feature definitions.
local M = {}

local aliases = require("config.snippets.shared.rules.aliases")
local conditions = require("config.snippets.core.conditions")
local constructors = require("config.snippets.core.constructors")
local symbols = require("config.snippets.shared.rules.greek")
local symbol_snippets = require("config.snippets.shared.symbols")

local literal_autosnippet = constructors.literal_autosnippet
local symbol_autosnippets = symbol_snippets.symbol_autosnippets

function M.autosnippets()
  local condition = conditions.math
  local autos = symbol_autosnippets(aliases, "typst", condition)

  for _, greek in ipairs(symbols.typst_short_greek) do
    autos[#autos + 1] = literal_autosnippet(
      ";" .. greek.trigger,
      greek.output,
      "short greek " .. greek.trigger,
      condition,
      { wordTrig = false }
    )
  end
  return autos
end

return M
