-- Il codice in linea (`...`) in LaTeX non va mai a capo: un percorso lungo esce dal margine.
-- Permetto l'a capo solo dopo una / e solo se prima e dopo restano almeno 4 caratteri:
-- mai una riga che comincia o finisce con poche lettere (come «sh)» o «~/»).
local MIN = 4

function Code(el)
  local testo = el.text
  if utf8.len(testo) < 2 * MIN + 1 then return nil end
  local pezzi, inizio = {}, 1
  local pos = 1
  while true do
    local s = testo:find('/', pos, true)
    if not s then break end
    local prima = testo:sub(inizio, s)
    local dopo = testo:sub(s + 1)
    if utf8.len(testo:sub(1, s)) >= MIN and utf8.len(dopo) >= MIN and #prima > 0 then
      table.insert(pezzi, prima)
      inizio = s + 1
    end
    pos = s + 1
  end
  if #pezzi == 0 then return nil end
  table.insert(pezzi, testo:sub(inizio))
  local tex = {}
  for _, p in ipairs(pezzi) do
    local w = pandoc.write(pandoc.Pandoc{pandoc.Plain{pandoc.Code(p)}}, 'latex'):gsub('%s+$', '')
    table.insert(tex, w)
  end
  return pandoc.RawInline('latex', table.concat(tex, '\\allowbreak{}'))
end
