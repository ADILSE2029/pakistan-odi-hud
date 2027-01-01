local function preview(moment, info, elapsed, format)
    local f = load_feature()
    local hud = {viewModel = {isEnabled = true}}
    f.event("hudInit", hud, f.engine(), {matchType = {name = format}})
    f.event("hudRender", hud)
    if moment == "ball" then f.setMatch {freeHit = true} end
    f.moment(moment, info)
    f.wait(elapsed)
    local hints = f.viewModel("NVMEmoteHints")
    f.event("hudPosition", {hintsViewModel = hints})
    return {Tag = hints}
end

screen("ODI opening curtain", "views/hud/pascorehudcontrol.xaml", function()
    return preview("boundary", {runs = 4}, 0.12, "ONE DAY INTERNATIONAL")
end)
screen("T20 six", "views/hud/pascorehudcontrol.xaml", function()
    return preview("boundary", {runs = 6}, 0.5, "T20")
end)
screen("Test wicket", "views/hud/pascorehudcontrol.xaml", function()
    return preview("wicket", {}, 0.5, "TEST")
end)
screen("T20 free-hit reminder", "views/hud/pascorehudcontrol.xaml", function()
    return preview("ball", {}, 0.5, "T20")
end)
