---Markdown snippet factories, grouped by writing task.
---Each factory owns its conditions and returns fresh nodes for the loader.
local M = {}

local ls = require("luasnip")
local fmta = require("luasnip.extras.fmt").fmta

local conditions = require("config.snippets.core.conditions")
local references = require("config.snippets.markdown.math_references")

local s = ls.snippet
local i = ls.insert_node

local with_condition = conditions.with_condition

function M.snippets()
  local snippets = {}
  for _, rule in ipairs(references.rules) do
    local nodes, template = {}, "\\" .. rule.command
    for index, field in ipairs(rule.fields) do
      nodes[index] = i(index, #rule.fields == 1 and "" or field)
      template = template .. "{<>}"
    end
    local math = rule.math
    snippets[#snippets + 1] = s(
      with_condition(
        { trig = rule.trigger, name = rule.name, priority = 1200 },
        rule.display and conditions.display_math or math and conditions.math or conditions.text
      ),
      fmta(math and template or "$" .. template .. "$", nodes)
    )
  end
  return snippets
end

return M
