-- Event artwork and curtain transitions. Native XAML owns all score digits.
local M = {}
local ctx
local supportedFormat
local formatConfirmed = false
local visible = false
local fullHud = true
local viewportHeight = 1080
local resolutionAt = -1
local eventPictures = {}
local nextEventAsset = 1
local eventNames = { "four", "six", "wicket", "noBall", "wide", "freeHit" }
local stripX, stripWidth, stripHeight = 506, 714, 90
local notice, pendingNotice
local noticeInnings, noticeOver
local noticeDuration = 3.5
local shown
local freeHitBall = false
local pendingResult
local pendingToggle = false
local priority = { four = 2, six = 2, wicket = 3, noBall = 1, wide = 1, freeHit = 0 }
local nativeFormats = { ODI = true, T20 = true, TEST = true, HUNDRED = false, BIG9S = false, TRAINING = false }
local matchNames = {
    ["ONE DAY"] = true, ["40 OVER"] = true, ["CLUB 50 OVER"] = true,
    ["ONE DAY INTERNATIONAL"] = true, ["WOMEN'S ODI"] = true, ["WOMEN'S ONE DAY"] = true,
    T20 = true, FIVE5 = true, TEN10 = true, ["WOMEN'S T20"] = true,
    ["CLUB T20"] = true, ["BIG BASH T20"] = true, ["WBBL T20"] = true,
    TEST = true, ["FIRST CLASS"] = true, ["THREE DAY"] = true, ["TWO DAY"] = true,
    SUPER1S = true, ["HISTORICAL TEST"] = true, ["WOMEN'S TEST"] = true,
    ["CLUB 3 DAY"] = true, ["TEST (4 DAY)"] = true, BIG40 = true,
    ["THE HUNDRED"] = false, ["BIG 9S"] = false, ["BIG 6S"] = false,
    ["BIG 3S"] = false, FAST4 = false, CENTURION = false
}

local function object(value)
    local kind = rawtype(value)
    return kind == "table" or kind == "userdata"
end

local function gameFormat(hud, match)
    if object(hud) then
        local vm = hud.viewModel
        if object(vm) and (object(hud.model) or vm.isEnabled == true) then
            local value = vm.hudType
            if type(value) == "EHUDType" or type(value) == "string" then
                local name = string.upper(tostring(value)):match("[%w_]+$")
                local format = nativeFormats[name]
                if format ~= nil then return format end
            end
        end
        if object(hud.model) and object(hud.model.matchInData) then
            match = hud.model.matchInData
        end
    end
    local kind = object(match) and match.matchType
    local name = object(kind) and kind.name
    if type(name) == "string" then return matchNames[string.upper(name)] end
end

-- The native HUD type matches the XAML template. A temporary innings limit is
-- only a fallback when the native view model is still being created.
local function resolveMode(hud, match)
    if formatConfirmed then return end
    local format = gameFormat(hud, match)
    if format ~= nil then
        supportedFormat, formatConfirmed = format, true
        ctx.log("Banner renderer: " .. (format and "supported format" or "native HUD only"))
    elseif supportedFormat == nil then
        local snapshot = ctx.match.get()
        if snapshot and type(snapshot.maxOvers) == "number" and snapshot.maxOvers > 20 and snapshot.maxOvers <= 50 then
            supportedFormat = true
        end
    end
end

function M.setup(c)
    ctx = c
    ctx.log("Pakistan Home HUD: ODI, T20 and Test")
end

local function verticalOffset()
    local value = tonumber(ctx.settings.verticalOffset) or 0
    return math.max(-50, math.min(120, value))
end

function M.reset()
    for _, pair in pairs(eventPictures) do
        for _, picture in pairs(pair) do if picture then ctx.pictures.release(picture) end end
    end
    eventPictures, nextEventAsset = {}, 1
    fullHud, viewportHeight, resolutionAt = true, 1080, -1
    supportedFormat, formatConfirmed = nil, false
    visible = false
    notice, pendingNotice, noticeInnings, noticeOver = nil, nil, nil, nil
    shown = nil
    freeHitBall = false
    pendingResult = nil
    pendingToggle = false
end

function M.onInputRelease(name)
    if name == "h" or name == "dpad-down" then pendingToggle = true end
end

local function bowlingHudModes()
    return setting_data and setting_data.ValueListMainHUDSettings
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
    local ok, values = pcall(bowlingHudModes)
    if not ok then return end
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
    if shown and shown.name ~= "freeHit" then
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
            local active = supportedFormat == true and visible and fullHud and shown ~= nil and ctx.now() < shown.untilTime
            local progress = 0
            if active then
                local now = ctx.now()
                progress = math.max(0, math.min((now - shown.at) / 0.24, (shown.untilTime - now) / 0.30, 1))
                progress = progress * progress * (3 - 2 * progress)
            end
            ctx.ui.set(hud.hintsViewModel, "EcEventActive", active)
            ctx.ui.set(hud.hintsViewModel, "EcBannerKind", active and shown.name or "")
            ctx.ui.set(hud.hintsViewModel, "EcBannerWidth", stripWidth * progress)
            local offset = supportedFormat == true and visible and -verticalOffset() or 0
            if hud.hintsViewModel.EcHudOffset ~= offset then
                ctx.ui.set(hud.hintsViewModel, "EcHudOffset", offset)
            end
            local current = supportedFormat == true and visible and fullHud
                and notice and ctx.now() < notice.untilTime and notice
            local text = current and current.text or ""
            local review = current and current.battingReviews ~= nil or false
            if review then
                if hud.hintsViewModel.EcBattingReviews ~= current.battingReviews then
                    ctx.ui.set(hud.hintsViewModel, "EcBattingReviews", current.battingReviews)
                end
                if hud.hintsViewModel.EcBowlingReviews ~= current.bowlingReviews then
                    ctx.ui.set(hud.hintsViewModel, "EcBowlingReviews", current.bowlingReviews)
                end
            end
            if hud.hintsViewModel.EcMatchNotice ~= text then
                ctx.ui.set(hud.hintsViewModel, "EcMatchNotice", text)
            end
            if hud.hintsViewModel.EcReviewNotice ~= review then
                ctx.ui.set(hud.hintsViewModel, "EcReviewNotice", review)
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
        setVisible(object(vm) and vm.isEnabled == true)
    end
end

local function numberIn(value, low, high)
    return type(value) == "number" and value >= low and value <= high
end

local function showNotice(text, battingReviews, bowlingReviews)
    if type(text) == "string" and text ~= "" then
        notice = {
            text = text,
            battingReviews = battingReviews,
            bowlingReviews = bowlingReviews,
            untilTime = ctx.now() + noticeDuration
        }
    end
end

local function scheduleNotice(match)
    if not supportedFormat or not match or match.completed then return end
    local innings, overs, balls = match.innings, match.overs, match.balls
    if not numberIn(innings, 1, 4) or not numberIn(overs, 0, 999) or balls ~= 2 then return end
    if innings < (noticeInnings or 0) or (innings == noticeInnings and overs <= noticeOver) then return end
    noticeInnings, noticeOver = innings, overs
    notice, pendingNotice = nil, nil

    if innings == 1 and overs == 0 then pendingNotice = { kind = "pitch" } return end
    if overs % 10 == 2 then pendingNotice = { kind = "review" } return end
    if overs % 8 == 3 then pendingNotice = { kind = "weather" } return end

    local runs, ballsPerOver = match.runs, match.ballsPerOver
    if not numberIn(runs, 0, 99999) or not numberIn(ballsPerOver, 3, 12) then return end
    local delivered = overs * ballsPerOver + balls
    if overs % 4 == 1 then
        showNotice(string.format("RUN RATE  %.2f", runs * ballsPerOver / delivered))
    elseif overs > 0 and overs % 4 == 0 then
        if numberIn(match.target, runs + 1, 99999) then
            local remaining = match.target - runs
            local ballsLeft = numberIn(match.maxOvers, 1, 999) and match.maxOvers * ballsPerOver - delivered
            if ballsLeft and ballsLeft > 0 then
                showNotice(string.format("REQUIRED RUN RATE  %.2f", remaining * ballsPerOver / ballsLeft))
            elseif match.maxOvers == nil then
                showNotice(string.format("TO WIN  %d RUNS", remaining))
            end
        elseif match.maxOvers == nil and innings > 1 then
            pendingNotice = { kind = "lead", innings = innings }
        end
    end
end

local function pitchLabel(value)
    if type(value) == "string" or rawtype(value) == "userdata" then
        local label = tostring(value):match("([%a]+)$")
        if label then return (label:gsub("(%l)(%u)", "%1 %2")):upper() end
    end
end

-- Use the same read-only match data and innings methods as the native HUD.
-- Read these only when a slot is due, and retain plain text only.
local function readGameNotice(request, match, matchSim)
    if not object(match) then return end
    if request.kind == "pitch" then
        local input = object(match.groundInfo) and match or match:getComponent("matchInData")
        local ground = object(input) and input.groundInfo
        if not object(ground) then return end
        local surface, hardness = pitchLabel(ground.pitchType), pitchLabel(ground.pitchHardness)
        if surface and hardness then return "PITCH  " .. surface .. " / " .. hardness end
        if surface or hardness then return "PITCH  " .. (surface or hardness) end
        return
    end
    if request.kind == "weather" then
        local weather = match:getComponent("weather")
        if object(weather) and numberIn(weather.humidity, 0, 100) then
            return string.format("TODAY  %.0f%% HUMIDITY", weather.humidity)
        end
        return
    end

    local sides = match:getComponent("matchInProgressData")
    local scores = match:getComponent("matchOutData")
    if not object(sides) or not object(scores) or sides.battingSide == nil or sides.fieldingSide == nil then return end
    if request.kind == "lead" then
        local batting = scores:getScoreToInnings(sides.battingSide, request.innings)
        local fielding = scores:getScoreToInnings(sides.fieldingSide, request.innings)
        if numberIn(batting, 0, 99999) and numberIn(fielding, 0, 99999) then
            if batting == fielding then return "SCORES LEVEL" end
            local label = batting > fielding and "LEAD BY" or "TRAIL BY"
            return string.format("%s  %d", label, math.abs(batting - fielding))
        end
        return
    end

    if not object(matchSim) then return end
    local matchType = matchSim:getMatchType()
    local limit = object(matchType) and matchType.decisionReviewsPerInnings
    local progression = matchSim:getMatchProgressionEntity()
    if not numberIn(limit, 1, 99) or not object(progression) then return end
    local innings = scores:getInnings(progression.currentInningsIndex)
    if not object(innings) then return end
    local battingLost = innings:getUnsuccessfulChallenges(sides.battingSide)
    local bowlingLost = innings:getUnsuccessfulChallenges(sides.fieldingSide)
    if numberIn(battingLost, 0, limit) and numberIn(bowlingLost, 0, limit) then
        return "REVIEWS REMAINING", limit - battingLost, limit - bowlingLost
    end
end

-- ScoreHud_State.update: self, engine, party, match, arg4, simulation, objects.
-- arg4 must be preserved: the player lookup is native argument 6, not 5.
function M.update(dt, hud, engine, party, match, arg4, matchSim, objects)
    resolveMode(hud, match)
    if not supportedFormat or not engine then return end
    local vm = object(hud) and hud.viewModel
    if object(vm) and type(vm.isEnabled) == "boolean" then setVisible(vm.isEnabled) end
    if pendingNotice then
        local request = pendingNotice
        pendingNotice = nil
        local ok, text, battingReviews, bowlingReviews = pcall(readGameNotice, request, match, matchSim)
        if ok then showNotice(text, battingReviews, bowlingReviews) end
    end
    toggleBowlingHud(hud, party, match)
    -- Native update assigns isCollapsed from this exact settings list.
    if object(hud) and type(hud.isCollapsed) == "number" then
        local ok, values = pcall(bowlingHudModes)
        if ok and object(values) and object(values[1]) then fullHud = hud.isCollapsed == values[1].value end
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
    if not supportedFormat then return end
    local now = ctx.now()
    if shown and (shown.pausedAt or now < shown.untilTime) and priority[name] < priority[shown.name] then return end
    if shown and name == shown.name and now - shown.at < 0.3 then return end
    local duration = name == "freeHit" and 1.5 or (name == "wicket" and 3.5 or 2.8)
    shown = { name = name, at = now, untilTime = now + duration }
    if not visible and name ~= "freeHit" then shown.pausedAt = now end
    ctx.log("Banner event: " .. name)
end

function M.onMoment(name, info)
    if name == "innings" or name == "matchEnd" then
        shown, pendingResult, freeHitBall = nil, nil, false
        notice, pendingNotice = nil, nil
        return
    end
    if name == "ball" then
        shown, pendingResult, freeHitBall = nil, nil, false
        local match = ctx.match.get()
        scheduleNotice(match)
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
    if not supportedFormat or not visible or not fullHud or not shown then return end
    local now = ctx.now()
    if now >= shown.untilTime then return end
    local progress = math.max(0, math.min((now - shown.at) / 0.24, (shown.untilTime - now) / 0.30, 1))
    progress = progress * progress * (3 - 2 * progress)
    if progress <= 0 then return end
    local width, height, x = stripWidth, stripHeight, stripX
    local y = viewportHeight - (60 + verticalOffset() + height)
    local elapsed = now - shown.at
    local flash = math.max(0, math.min(elapsed / 0.07, (0.19 - elapsed) / 0.12))
    if flash > 0 then
        canvas.box(x, y, width, height, { 0.94, 0.99, 0.97, 0.34 * flash })
    end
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
