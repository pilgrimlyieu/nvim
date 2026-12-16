-- One definition owns each Markdown reference's trigger, arguments and KaTeX macro.
local M = {}
M.rules = {
  {
    trigger = "ref",
    name = "reference",
    command = "ref",
    fields = { "id" },
    expansion = [[\href{##label-#1}{\text{#1}}]],
  },
  {
    trigger = "reff",
    name = "named reference",
    command = "@ref",
    fields = { "id", "label" },
    expansion = [[\href{##label-#1}{\text{#2}}]],
  },
  {
    trigger = "eqr",
    name = "equation reference",
    command = "eqref",
    fields = { "id" },
    expansion = [[\href{##label-#1}{(\text{#1})}]],
  },
  {
    trigger = "eqrr",
    name = "named equation reference",
    command = "@eqref",
    fields = { "id", "label" },
    expansion = [[\href{##label-#1}{(\text{#2})}]],
  },
  {
    trigger = "lab",
    name = "label",
    command = "label",
    fields = { "id" },
    expansion = [[\htmlId{label-#1}{}]],
    math = true,
  },
  {
    trigger = "labb",
    name = "named label",
    command = "@label",
    display = true,
    fields = { "id", "label" },
    expansion = [[\htmlId{label-#1}{\tag{#2}}]],
    math = true,
  },
  {
    trigger = "labbb",
    name = "named label without number",
    command = "@@label",
    display = true,
    fields = { "id", "label" },
    expansion = [[\htmlId{label-#1}{\tag*{#2}}]],
    math = true,
  },
}
M.macros = {}
for _, rule in ipairs(M.rules) do
  M.macros["\\" .. rule.command] = rule.expansion
end
return M
