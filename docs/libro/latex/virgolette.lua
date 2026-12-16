-- Nel testo (non nel codice) le virgolette diritte " diventano “ e ”:
-- LaTeX le stamperebbe tutte come chiuse (”Buco nero”).
function Str(s)
  if not s.text:find('"', 1, true) then return nil end
  local t = s.text:gsub('^"', '“'):gsub('"$', '”'):gsub('"', '”')
  return pandoc.Str(t)
end
