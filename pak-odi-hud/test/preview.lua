local function preview(name, info, elapsed, format)
    local f = load_feature()
    local engine = f.engine()
    engine.getRenderInterface = function()
        return { getScreenResolution = function() return 1920, 1080 end }
    end
    f.event("hudInit", {}, engine, { matchType = { name = format or "ONE DAY INTERNATIONAL" } })
    for _ = 1, 15 do f.update(0.016, {}, engine) end
    f.event("hudRender", { viewModel = { isEnabled = true } })
    if name == "ball" then f.setMatch { freeHit = true } end
    f.moment(name, info or {})
    f.wait(elapsed or 0.5)
    return f
end
scene("four", function() return preview("boundary", { runs = 4 }) end)
scene("six", function() return preview("boundary", { runs = 6 }) end)
scene("wicket", function() return preview("wicket") end)
scene("no ball", function() return preview("noBall") end)
scene("wide", function() return preview("wide") end)
scene("opening curtain", function() return preview("boundary", { runs = 4 }, 0.12) end)
scene("T20 six", function() return preview("boundary", { runs = 6 }, nil, "T20") end)
scene("Test wicket", function() return preview("wicket", {}, nil, "TEST") end)
scene("T20 free-hit reminder", function() return preview("ball", {}, nil, "T20") end)
