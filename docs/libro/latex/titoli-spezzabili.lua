-- Nei titoli una parola come «SUID/SGID/sticky» non può andare a capo e sborda:
-- dopo ogni / permetto l'a capo (\slash).
function Header(h)
  h.content = h.content:walk{
    Str = function(s)
      if not s.text:find('/', 1, true) then return nil end
      local out = {}
      for parte, barra in s.text:gmatch('([^/]*)(/?)') do
        if parte ~= '' then table.insert(out, pandoc.Str(parte)) end
        if barra ~= '' then table.insert(out, pandoc.RawInline('latex', '\\slash{}')) end
      end
      return out
    end
  }
  return h
end
