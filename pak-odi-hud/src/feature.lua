-- Event artwork and curtain transitions. Native XAML owns all score digits.
local M = {}
local ctx
local odi
local visible = false
local fullHud = true
local viewportHeight = 1080
local resolutionAt = -1
local eventPictures = {}
local nextEventAsset = 1
local eventNames = { "four", "six", "wicket", "noBall", "wide", "freeHit" }
local shown
local freeHitBall = false
local pendingResult
local pendingToggle = false
local priority = { four = 2, six = 2, wicket = 3, noBall = 1, wide = 1, freeHit = 0 }
local odiNames = { ["ONE DAY"] = true, ["40 OVER"] = true, ["CLUB 50 OVER"] = true, ["ONE DAY INTERNATIONAL"] = true, ["WOMEN'S ODI"] = true, ["WOMEN'S ONE DAY"] = true }
local otherNames = { T20 = true, TEST = true, ["FIRST CLASS"] = true, ["THREE DAY"] = true, ["TWO DAY"] = true, ["WOMEN'S T20"] = true, ["THE HUNDRED"] = true }

local function object(value)
    local kind = rawtype(value)
    return kind == "table" or kind == "userdata"
end

-- Offline feature callbacks can start after ScoreHud_State.init has finished.
-- Re-learn from live arguments after a reset or developer reload as well.
local function resolveMode(hud, match)
    if odi ~= nil then return end
    if not object(match) and object(hud) and object(hud.model) then
        match = hud.model.matchInData
    end
    local kind = object(match) and match.matchType
    local name = object(kind) and kind.name
    if type(name) == "string" then
        name = string.upper(name)
        if odiNames[name] then odi = true
        elseif otherNames[name] then odi = false end
    end
    if odi == nil then
        local snapshot = ctx.match.get()
        if snapshot and type(snapshot.maxOvers) == "number" then
            odi = snapshot.maxOvers > 20 and snapshot.maxOvers <= 50
        end
    end
    if odi ~= nil then ctx.log("Banner renderer: " .. (odi and "ODI ready" or "other match format")) end
end

function M.setup(c)
    ctx = c
    ctx.log("HUD 0.4.0: no player images, HD event curtains")
end

local function verticalOffset()
    local value = tonumber(ctx.settings.verticalOffset) or 0
    return math.max(-50, math.min(400, value))
end

function M.reset()
    for _, pair in pairs(eventPictures) do
        for _, picture in pairs(pair) do if picture then ctx.pictures.release(picture) end end
    end
    eventPictures, nextEventAsset = {}, 1
    fullHud, viewportHeight, resolutionAt = true, 1080, -1
    odi = nil
    visible = false
    shown = nil
    freeHitBall = false
    pendingResult = nil
    pendingToggle = false
end

function M.onInputRelease(name)
    if name == "h" or name == "dpad-down" then pendingToggle = true end
end

local function toggleBowlingHud(hud, party, match)
    if not pendingToggle then return end
    pendingToggle = false
    if not object(hud) or not object(hud.model) or hud.model.primaryPlayerIsBatter ~= false or hud.model.tacticsMenuOpened then return end
    if not object(match) or not object(match.pauseInfo) or match.pauseInfo:getPaused() ~= false then return end
    if not object(party) or not object(party.party) then return end
    local member = party.party:getPrimaryPartyMember()
    local settings = object(member) and member.settings
    if not object(settings) then return end
    local values = setting_data.ValueListMainHUDSettings
    if not object(values) then return end
    for index = 1, 3 do
        local entry = values[index]
        if object(entry) and entry.value == settings.mainHUD then
            local nextEntry = values[index % 3 + 1]
            if object(nextEntry) and type(nextEntry.value) == "number" then
                local ok, why = ctx.game.set(settings, "mainHUD", nextEntry.value)
                if not ok then ctx.log("HUD toggle unavailable: " .. tostring(why)) end
            end
            return
        end
    end
end

local function setVisible(on)
    if visible == on then return end
    local now = ctx.now()
    if shown then
        if on and shown.pausedAt then
            local hiddenFor = now - shown.pausedAt
            shown.at = shown.at + hiddenFor
            shown.untilTime = shown.untilTime + hiddenFor
            shown.pausedAt = nil
        elseif not on then
            shown.pausedAt = now
        end
    end
    visible = on
end

function M.onHook(name, hud, engine, match, a4, a5, a6, a7)
    if name == "hudPosition" then
        if object(hud) and object(hud.hintsViewModel) then
            local active = odi == true and visible and fullHud and shown ~= nil and ctx.now() < shown.untilTime
            local progress = 0
            if active then
                local now = ctx.now()
                progress = math.max(0, math.min((now - shown.at) / 0.24, (shown.untilTime - now) / 0.30, 1))
                progress = progress * progress * (3 - 2 * progress)
            end
            ctx.ui.set(hud.hintsViewModel, "EcEventActive", active)
            ctx.ui.set(hud.hintsViewModel, "EcBannerKind", active and shown.name or "")
            ctx.ui.set(hud.hintsViewModel, "EcBannerWidth", 714 * progress)
            ctx.ui.set(hud.hintsViewModel, "EcInfoMode", math.floor(ctx.now() / 6) % 2)
            local offset = odi == true and -verticalOffset() or 0
            if hud.hintsViewModel.EcHudOffset ~= offset then
                ctx.ui.set(hud.hintsViewModel, "EcHudOffset", offset)
            end
        end
        return
    end
    if name == "hudHide" then setVisible(false) return end
    if not object(hud) then return end
    resolveMode(hud, match)
    if name == "hudInit" then
        return
    end
    if name == "hudRender" then
        local vm = hud.viewModel
        setVisible(odi == true and vm ~= nil and vm.isEnabled == true)
    end
end

-- ScoreHud_State.update: self, engine, party, match, arg4, simulation, objects.
-- arg4 must be preserved: the player lookup is native argument 6, not 5.
function M.update(dt, hud, engine, party, match, arg4, matchSim, objects)
    resolveMode(hud, match)
    if not odi or not engine then return end
    toggleBowlingHud(hud, party, match)
    -- Native update assigns isCollapsed from this exact settings list.
    if object(hud) and type(hud.isCollapsed) == "number" then
        local values = setting_data and setting_data.ValueListMainHUDSettings
        if object(values) and object(values[1]) then fullHud = hud.isCollapsed == values[1].value end
    end
    if ctx.now() >= resolutionAt then
        -- Same read-only calls as native pip_hud.lua. Copy numbers only.
        local render = engine.getRenderInterface and engine:getRenderInterface()
        if render then
            local w, h = render:getScreenResolution()
            if type(w) == "number" and type(h) == "number" and w > 0 and h > 0 then viewportHeight = 1920 * h / w end
        end
        resolutionAt = ctx.now() + 1
    end
    if nextEventAsset <= 12 then
        local name = eventNames[math.floor((nextEventAsset - 1) / 2) + 1]
        local side = nextEventAsset % 2 == 1 and "left" or "right"
        local w, h, pixels = ctx.data.image(string.lower(name) .. "-" .. side .. ".png")
        eventPictures[name] = eventPictures[name] or {}
        if w then eventPictures[name][side] = ctx.pictures.fromPixels(engine, w, h, pixels) end
        if not eventPictures[name][side] then ctx.log("HD event artwork unavailable: " .. name .. " " .. side) end
        nextEventAsset = nextEventAsset + 1
    end

end

local function show(name)
    resolveMode(nil, nil)
    if not odi then return end
    local now = ctx.now()
    if shown and (shown.pausedAt or now < shown.untilTime) and priority[name] < priority[shown.name] then return end
    if shown and name == shown.name and now - shown.at < 0.3 then return end
    local duration = name == "freeHit" and math.huge or (name == "wicket" and 3.5 or 2.8)
    shown = { name = name, at = now, untilTime = now + duration }
    if not visible then shown.pausedAt = now end
    ctx.log("Banner event: " .. name)
end

function M.onMoment(name, info)
    if name == "innings" or name == "matchEnd" then
        shown, pendingResult, freeHitBall = nil, nil, false
        return
    end
    if name == "ball" then
        shown, pendingResult, freeHitBall = nil, nil, false
        local match = ctx.match.get()
        if match and match.freeHit == true then freeHitBall = true show("freeHit") end
        return
    end
    if name == "ballDead" then
        if freeHitBall then
            local result = pendingResult
            shown, pendingResult, freeHitBall = nil, nil, false
            if result then show(result) end
        end
        return
    end
    local result
    if name == "boundary" then
        if info.six == true or info.runs == 6 then result = "six"
        elseif info.runs == 4 or info.six == false then result = "four" end
    elseif name == "wicket" or name == "noBall" or name == "wide" then
        result = name
    end
    if result then
        if freeHitBall then
            if not pendingResult or priority[result] >= priority[pendingResult] then pendingResult = result end
        else
            show(result)
        end
    end
end

-- Working overlay curtain path: no dependency on native width/string bindings.
function M.draw(canvas, dt)
    if not odi or not visible or not fullHud or not shown then return end
    local now = ctx.now()
    if now >= shown.untilTime then return end
    local progress = math.max(0, math.min((now - shown.at) / 0.24, (shown.untilTime - now) / 0.30, 1))
    progress = progress * progress * (3 - 2 * progress)
    if progress <= 0 then return end
    local width, height, x = 714, 90, 506
    local y = viewportHeight - (60 + verticalOffset() + height)
    local half = progress * 0.5
    local pair = eventPictures[shown.name]
    if pair and pair.left and pair.right and pair.left.state == "ready" and pair.right.state == "ready" then
        local left = canvas.image(pair.left, x + width * (0.5 - half), y, width * half, height,
            { crop = { 1 - progress, 0, 1, 1 } })
        local right = canvas.image(pair.right, x + width * 0.5, y, width * half, height,
            { crop = { 0, 0, progress, 1 } })
        if left ~= false and right ~= false then return end
    end
    local labels = { four="FOUR", six="SIX", wicket="WICKET", noBall="NO BALL", wide="WIDE", freeHit="FREE HIT" }
    canvas.box(x + width * (0.5 - half), y, width * progress, height, {0.78,0.8,0.8,1})
    canvas.text(x, y + 23, labels[shown.name], {size="large",align="centre",width=width,colour={0.06,0.53,0.24,1}})
end

return M
