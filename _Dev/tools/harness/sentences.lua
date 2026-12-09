-- The harness's sentences test: story-harness.lua runs it once it has
-- loaded the addon, with the harness's helpers (flush, fire, rec, trace,
-- SM...) as globals.
--
-- How text to speech splits every journal line in every client language
-- into sentences: counts, the oddest pieces (short, or starting with a
-- closing mark), and SAMPLE=n lines' splits per language.

local function out(s) io.stdout:write(s .. "\n") end
local samples = tonumber(os.getenv("SAMPLE") or "0")
for _, loc in ipairs({ "enUS", "deDE", "esES", "esMX", "frFR", "itIT", "koKR", "ptBR", "ruRU", "zhCN", "zhTW" }) do
    local lines, pieces, odd, shown = 0, 0, {}, 0
    for row in io.lines(root .. "/Locales/" .. loc .. ".lua") do
        local value = row:match('^L%[".-"%]%s*=%s*"(.*)"$')
        if value and value:find("\\n\\n", 1, true) then
            value = value:gsub('\\"', '"'):gsub("\\n", "\n")
            for line in value:gmatch("[^\n]+") do
                local parts = SM.SplitJournalSentences(line)
                lines, pieces = lines + 1, pieces + #parts
                for _, part in ipairs(parts) do
                    local opensWithCloser = false
                    for _, c in ipairs({ ")", "]", "\"", "'", "»", "」", "』", "）", "”", "’", "“" }) do
                        if part:sub(1, #c) == c then opensWithCloser = true end
                    end
                    if #part < 4 or opensWithCloser then odd[#odd + 1] = part end
                end
                if shown < samples and #parts > 2 then
                    shown = shown + 1
                    out(loc .. " | " .. table.concat(parts, " | "))
                end
            end
        end
    end
    out(("%s: %d lines, %d sentences, %d odd%s"):format(loc, lines, pieces, #odd,
        #odd > 0 and (": " .. table.concat(odd, " / ", 1, math.min(#odd, 8))) or ""))
end
os.exit(0)
