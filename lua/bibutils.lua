-- Minimal BibTeX surgery for the Zotero citation flow.
--
-- telescope-zotero.nvim only ever *appends* to the .bib, and it skips the append
-- entirely when it thinks the citekey is already present. That means a re-cited
-- entry never picks up edits made in Zotero. `remove_entry` is called from the
-- plugin's `insert_key_formatter` hook (which runs before the .bib is touched),
-- turning the append into an upsert.

local M = {}

local function read(path)
  local f = io.open(path, "r")
  if not f then
    return nil
  end
  local content = f:read("*a")
  f:close()
  return content
end

local function write(path, content)
  local f = io.open(path, "w")
  if not f then
    return false
  end
  f:write(content)
  f:close()
  return true
end

-- Index of the delimiter closing the one at `open_pos`, honouring nesting and
-- backslash escapes. Brace counting rather than line regexes, so multi-line
-- entries and braces inside field values are handled.
local function find_close(s, open_pos)
  local open = s:sub(open_pos, open_pos)
  local close = (open == "(") and ")" or "}"
  local depth, i, n = 0, open_pos, #s
  while i <= n do
    local c = s:sub(i, i)
    if c == "\\" then
      i = i + 2
    else
      if c == open then
        depth = depth + 1
      elseif c == close then
        depth = depth - 1
        if depth == 0 then
          return i
        end
      end
      i = i + 1
    end
  end
end

--- Parse into ordered entries: { type, key, text, first, last }.
--- `first`/`last` are byte offsets into `content`, so callers can splice
--- without re-serialising (and thus without discarding comments).
---@param content string
---@return table[]
function M.parse(content)
  local items, i = {}, 1
  while true do
    local s = content:find("@", i, true)
    if not s then
      break
    end
    local etype, dpos = content:match("^@%s*(%a+)%s*()", s)
    local delim = etype and content:sub(dpos, dpos)
    if delim == "{" or delim == "(" then
      local e = find_close(content, dpos)
      if e then
        local key = content:sub(dpos + 1, e - 1):match("^%s*([^%s,]+)%s*,")
        items[#items + 1] = {
          type = etype:lower(),
          key = key,
          text = content:sub(s, e),
          first = s,
          last = e,
        }
        i = e + 1
      else
        i = s + 1
      end
    else
      i = s + 1
    end
  end
  return items
end

--- Delete every entry whose citekey matches (case-insensitively), splicing the
--- exact byte ranges out so surrounding comments and formatting survive.
---@param path string
---@param citekey string
---@return integer removed
function M.remove_entry(path, citekey)
  local content = read(path)
  if not content then
    return 0
  end

  local cuts = {}
  for _, it in ipairs(M.parse(content)) do
    if it.key and it.key:lower() == citekey:lower() then
      cuts[#cuts + 1] = it
    end
  end
  if #cuts == 0 then
    return 0
  end

  -- Splice back-to-front so earlier offsets stay valid.
  for i = #cuts, 1, -1 do
    local it = cuts[i]
    local stop = it.last
    -- Also swallow trailing blank space left behind by the removal.
    local _, ws_end = content:find("^[ \t\r\n]*", stop + 1)
    content = content:sub(1, it.first - 1) .. content:sub((ws_end or stop) + 1)
  end

  write(path, content)
  return #cuts
end

--- Collapse duplicate citekeys, keeping the LAST occurrence (the freshest,
--- since the plugin appends) but leaving it in the position of the first so the
--- file is not reordered.
---
--- Unlike `remove_entry`, this re-serialises the whole file: anything that is
--- not an `@type{...}` entry (free-standing comments, stray text) is dropped.
---@param path string
---@return integer duplicates_removed
function M.dedupe(path)
  local content = read(path)
  if not content then
    return 0
  end

  local order, bykey, dups = {}, {}, 0
  for _, it in ipairs(M.parse(content)) do
    local k = it.key and it.key:lower()
    if not k then
      order[#order + 1] = it -- @string / @comment / @preamble
    elseif bykey[k] then
      bykey[k].text = it.text -- newer copy wins
      dups = dups + 1
    else
      bykey[k] = { text = it.text }
      order[#order + 1] = bykey[k]
    end
  end

  local out = {}
  for _, it in ipairs(order) do
    out[#out + 1] = it.text
  end
  write(path, table.concat(out, "\n\n") .. "\n")
  return dups
end

return M
