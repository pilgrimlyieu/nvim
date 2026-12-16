---Adapt language math readers and edit captures to LuaSnip postfix matching.
local M = {}

local edits = require("config.snippets.shared.math_edits")

local range_body = edits.range_body

---The language owns recognition; an operation only produces its node captures.
---Failed reads consume nothing. Successful edits consume exactly operand.source.
---The reader owns source lookup; pass the line and operand end without copying it.
---@generic Operand: SnipMathOperand
---@param syntax {read: fun(source: string, stop?: integer): Operand?}
---@param captures fun(operand: Operand): string[]
---@return SnipTriggerEngine
function M.engine(syntax, captures)
  return function(trigger)
    return function(line)
      if line:sub(-#trigger) ~= trigger then
        return nil
      end
      local stop = #line - #trigger
      local operand = syntax.read(line, stop)
      if operand then
        return operand.source .. trigger, captures(operand)
      end
    end
  end
end

---Capture the complete operand, consuming one enclosing range-parenthesis pair.
---@param syntax {read: fun(source: string, stop?: integer): SnipMathOperand?}
---@return SnipTriggerEngine
function M.whole(syntax)
  return M.engine(syntax, function(operand)
    return { range_body(operand.source) }
  end)
end

return M
