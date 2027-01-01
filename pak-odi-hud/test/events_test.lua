local function ready(options,kind,width,height)
    local f=load_feature(options) local engine=f.engine()
    engine.getRenderInterface=function()return{getScreenResolution=function()return width or 1920,height or 1080 end}end
    f.event("hudInit",{},engine,{matchType={name=kind or "ONE DAY INTERNATIONAL"}})
    for _=1,15 do f.update(0.016,{},engine) end
    f.event("hudRender",{viewModel={isEnabled=true}})
    return f,engine
end
test("scoring curtains render actual cropped images independently of XAML props",function()
    local f=ready()
    f.moment("boundary",{runs=6})
    f.wait(0.12)
    local opening=f.draw(0)
    expect_eq(#opening.images,2)
    expect_eq(#opening.boxes,1)
    expect_near(opening.boxes[1].x,506,0.01)
    expect_near(opening.boxes[1].w,714,0.01)
    expect_near(opening.images[1].w,178.5,1)
    f.wait(0.25)
    local full=f.draw(0)
    expect_eq(#full.images,2)
    expect_eq(#full.boxes,0)
    expect_near(full.images[1].w+full.images[2].w,714,0.01)
    f.event("hudHide") expect_eq(#f.draw(0).images,0)
    expect_eq(f.errors(),0)
end)
local function state(f)
    local vm=f.viewModel("NVMEmoteHints")
    f.event("hudPosition",{hintsViewModel=vm}) return vm
end
local function show(f,name,info)
    f.moment(name,info or {}) f.wait(0.35) return state(f)
end
local function ball(f, innings, overs, balls, runs, target, maxOvers)
    f.setMatch { innings=innings, overs=overs, balls=balls, runs=runs, ballsPerOver=6,
        target=target, maxOvers=maxOvers }
    f.moment("ball", {})
end

test("a single run rate appears mid-over and cannot cycle while waiting to bowl", function()
    local f = ready(nil,"T20")
    ball(f,1,1,0,14)
    expect_eq(state(f).EcMatchNotice,"")
    ball(f,1,1,2,18)
    expect_eq(state(f).EcMatchNotice,"RUN RATE  13.50")
    f.wait(3.6)
    expect_eq(state(f).EcMatchNotice,"")
    for _=1,30 do
        ball(f,1,1,2,18)
        f.event("hudHide")
        f.event("hudRender",{viewModel={isEnabled=true}})
        expect_eq(state(f).EcMatchNotice,"")
    end
    expect_eq(f.errors(),0)
end)

test("different notices have separate slots and unavailable data stays blank",function()
    local f, engine = ready()
    local pitch = {groundInfo={pitchType="Standard",pitchHardness="Medium"}}
    local climate = {getComponent=function(_,name)
        if name=="weather" then return {humidity=73} end
    end}
    ball(f,1,0,2,1)
    f.update(.016, {}, engine, nil, pitch)
    expect_eq(state(f).EcMatchNotice,"PITCH  STANDARD / MEDIUM")
    ball(f,1,2,2,21)
    f.update(.016, {}, engine)
    expect_eq(state(f).EcMatchNotice,"")
    ball(f,1,3,2,24)
    f.update(.016, {}, engine, nil, climate)
    expect_eq(state(f).EcMatchNotice,"TODAY  73% HUMIDITY")
    ball(f,2,4,2,52,121,20)
    expect_eq(state(f).EcMatchNotice,"REQUIRED RUN RATE  4.40")
    f.moment("innings",{})
    expect_eq(state(f).EcMatchNotice,"")
end)

test("review counts take over once and give the panel back",function()
    local f, engine = ready()
    local sides = {battingSide=1,fieldingSide=2}
    local innings = {getUnsuccessfulChallenges=function(_,side) return side-1 end}
    local scores = {getInnings=function(_,index) expect_eq(index,1) return innings end}
    local data = {getComponent=function(_,name)
        if name=="matchInProgressData" then return sides end
        if name=="matchOutData" then return scores end
    end}
    local sim = {
        getMatchType=function()return {decisionReviewsPerInnings=2}end,
        getMatchProgressionEntity=function()return {currentInningsIndex=1}end
    }
    ball(f,1,2,2,24)
    f.update(.016,{},engine,nil,data,nil,sim)
    local vm=state(f)
    expect_eq(vm.EcMatchNotice,"REVIEWS REMAINING")
    expect_eq(vm.EcBattingReviews,2)
    expect_eq(vm.EcBowlingReviews,1)
    expect_eq(vm.EcReviewNotice,true)
    f.wait(3.6)
    ball(f,1,2,2,24)
    f.update(.016,{},engine,nil,data,nil,sim)
    vm=state(f)
    expect_eq(vm.EcMatchNotice,"")
    expect_eq(vm.EcReviewNotice,false)

    f.moment("innings",{})
    sides.battingSide, sides.fieldingSide = 2, 1
    ball(f,2,2,2,28)
    f.update(.016,{},engine,nil,data,nil,sim)
    vm=state(f)
    expect_eq(vm.EcReviewNotice,true)
    expect_eq(vm.EcBattingReviews,1)
    expect_eq(vm.EcBowlingReviews,2)
end)

test("72 over transitions across ODI, T20 and Test keep idle and replay frames quiet",function()
    for _,format in ipairs{"ONE DAY INTERNATIONAL","T20","TEST"} do
        local f,engine=ready(nil,format,1440,900)
        local live={viewModel={isEnabled=true}}
        for over=1,24 do
            ball(f,1,over,0,over*6)
            expect_eq(state(f).EcMatchNotice,"")
            ball(f,1,over,2,over*6+2)
            f.update(.016,live,engine)
            if over%4==1 then
                expect_eq(state(f).EcMatchNotice,"RUN RATE  6.00")
            else
                expect_eq(state(f).EcMatchNotice,"")
            end
            f.wait(3.5)
            f.event("hudHide")
            f.event("hudRender",live)
            ball(f,1,over,2,over*6+2)
            expect_eq(state(f).EcMatchNotice,"")
        end
        expect_eq(f.pictures().alive,12)
        expect_eq(f.errors(),0)
    end
end)
test("curtains open and close with HD event halves",function()
    local f=ready() f.moment("boundary",{runs=4})
    expect_eq(state(f).EcBannerWidth,0)
    f.wait(0.12) expect_near(state(f).EcBannerWidth,357,1)
    f.wait(0.3) expect_near(state(f).EcBannerWidth,714,0.01)
    f.wait(2.3) expect(state(f).EcBannerWidth<714)
    f.wait(1) expect_eq(state(f).EcBannerWidth,0)
    expect_eq(f.pictures().alive,12) expect_eq(f.errors(),0)
end)
test("all scoring events render their selected HD artwork",function()
    for _,v in ipairs{{"boundary",{runs=4},"four"},{"boundary",{six=true},"six"},{"wicket",{},"wicket"},{"noBall",{},"noBall"},{"wide",{},"wide"}} do
        local f=ready() local vm=show(f,v[1],v[2])
        expect_eq(vm.EcBannerKind,v[3]) expect_eq(vm.EcBannerWidth,714)
        expect(vm.EcEventActive) expect_eq(f.errors(),0)
        local frame = f.draw(0)
        expect_eq(#frame.images,2)
        expect_near(frame.images[1].x,506,0.01)
        expect_near(frame.images[1].w + frame.images[2].w,714,0.01)
        expect_near(frame.images[1].h,90,0.01)
    end
end)
test("16 by 10 placement and live vertical offsets match the native HUD",function()
    local f=ready(nil,nil,1440,900)
    show(f,"wicket")
    local y=f.draw(0).images[1].y
    expect_near(y,1050,0.01)
    f.menu{verticalOffset=100}
    expect_near(f.draw(0).images[1].y,y-100,0.01)
    f.menu{verticalOffset=-50}
    expect_near(f.draw(0).images[1].y,y+50,0.01)
end)
test("score-only mode hides the curtain and full HUD restores it",function()
    local f,engine=ready({game={setting_data={ValueListMainHUDSettings={{value=10},{value=20},{value=30}}}}})
    show(f,"wicket") expect_eq(#f.draw(0).images,2)
    f.update(0.01,{isCollapsed=20},engine)
    expect_eq(#f.draw(0).images,0)
    f.update(0.01,{isCollapsed=10},engine)
    expect_eq(#f.draw(0).images,2)
    expect_eq(f.errors(),0)
end)
test("event assets are genuinely higher resolution and released on reset",function()
    local f=ready()
    show(f,"wicket")
    local frame=f.draw(0)
    expect_eq(frame.images[1].picture.width,448)
    expect_eq(frame.images[1].picture.height,96)
    expect_eq(frame.images[2].picture.width,448)
    expect(frame.images[1].picture~=frame.images[2].picture)
    expect_eq(f.pictures().alive,12)
    f.reset()
    expect_eq(f.pictures().alive,0)
    expect_eq(#f.draw(0).images,0)
    expect_eq(f.errors(),0)
end)
test("wickets take priority and the next ball clears the curtain",function()
    local f=ready() show(f,"wicket") f.moment("noBall",{})
    expect_eq(state(f).EcBannerKind,"wicket")
    f.moment("ball",{}) expect_eq(state(f).EcBannerWidth,0)
end)
test("free-hit notice expires before the delivery result",function()
    local f=ready() f.setMatch{freeHit=true}
    expect_eq(show(f,"ball").EcBannerKind,"freeHit")
    local frame = f.draw(0)
    expect_eq(#frame.images,2)
    expect_near(frame.images[1].y,930,0.01)
    expect_near(frame.images[1].h,90,0.01)
    expect_near(frame.images[1].w + frame.images[2].w,714,0.01)
    f.wait(25) expect_eq(state(f).EcBannerWidth,0)
    f.moment("boundary",{runs=6}) expect_eq(state(f).EcBannerKind,"")
    f.moment("ballDead",{}) f.wait(0.4)
    expect_eq(state(f).EcBannerKind,"six")
    f.moment("innings",{}) expect_eq(state(f).EcBannerWidth,0)
end)
test("free hit clears at ball dead when there is no boundary",function()
    local f=ready() f.setMatch{freeHit=true} show(f,"ball")
    f.moment("ballDead",{}) expect_eq(state(f).EcBannerWidth,0)
end)
test("a free-hit reminder cannot restart after the HUD was hidden", function()
    local f = ready()
    f.setMatch { freeHit = true }
    expect_eq(show(f, "ball").EcBannerKind, "freeHit")
    f.event("hudHide")
    f.wait(2)
    f.event("hudRender", { viewModel = { isEnabled = true } })
    expect_eq(#f.draw(0).images, 0)
    expect_eq(state(f).EcBannerKind, "")
end)
test("hidden native HUD pauses event lifetime until it returns",function()
    local f=ready() f.event("hudHide") f.moment("wicket",{}) f.wait(5)
    expect_eq(state(f).EcBannerWidth,0)
    f.event("hudRender",{viewModel={isEnabled=true}}) f.wait(0.35)
    expect_eq(state(f).EcBannerWidth,714)
    f.event("hudRender",{viewModel={isEnabled=false}})
    expect_eq(state(f).EcBannerWidth,0)
end)
test("other formats and online sessions leave the native HUD alone",function()
    local f=ready(nil,"THE HUNDRED") expect_eq(show(f,"wicket").EcBannerWidth,0)
    f=ready() f.match{offline=false} f.moment("wicket",{}) f.wait(0.4)
    expect_eq(state(f).EcBannerWidth,0) expect_eq(f.pictures().alive,0)
end)

test("T20 and Test share the native strip geometry and event renderer", function()
    for _, kind in ipairs { "T20", "TEST", "FIRST CLASS" } do
        local f = ready(nil, kind)
        f.menu { verticalOffset = 50 }
        expect_eq(show(f, "boundary", { runs = 6 }).EcBannerKind, "six")
        expect_near(f.draw(0).images[1].y, 880, 0.01)
        expect_eq(state(f).EcHudOffset, -50)
        f.moment("innings", {})
        expect_eq(#f.draw(0).images, 0)
        expect_eq(show(f, "wicket").EcBannerKind, "wicket")
        expect_eq(f.errors(), 0)
    end
end)

test("an early zero-over snapshot does not block a native Test or custom T20", function()
    for _, format in ipairs { "Test", "T20" } do
        local f = load_feature()
        local engine = f.engine()
        f.setMatch { maxOvers = 0 }
        f.event("hudRender", { viewModel = { isEnabled = false } })
        local hud = { viewModel = { hudType = format, isEnabled = true },
            model = { matchInData = { matchType = { name = "CUSTOM MATCH" } } } }
        for _ = 1, 15 do f.update(0.016, hud, engine) end
        expect_eq(show(f, "wide").EcBannerKind, "wide")
        expect_eq(#f.draw(0).images, 2)
        expect_eq(f.errors(), 0)
    end
end)
test("developer reload resolves ODI from ongoing match data without init",function()
    local f=load_feature() f.setMatch{maxOvers=50}
    f.event("hudRender",{viewModel={isEnabled=true}})
    expect_eq(show(f,"boundary",{runs=4}).EcBannerKind,"four")
    f.reset()
    local hud={model={matchInData={matchType={name="One Day International"}}},viewModel={isEnabled=true}}
    f.update(0.01,hud,f.engine()) f.event("hudRender",hud)
    expect_eq(show(f,"wicket").EcBannerKind,"wicket") expect_eq(f.errors(),0)
end)
test("position setting and replacement view models retain the full supported range",function()
    local f=ready()
    for _,v in ipairs{-50,0,100,120} do
        f.menu{verticalOffset=v} expect_eq(state(f).EcHudOffset,-v)
    end
    local vm = f.viewModel("NVMEmoteHints")
    local hud = { hintsViewModel = vm }
    f.event("hudPosition",hud)
    expect_eq(vm.EcHudOffset,-120)
    f.event("hudHide")
    f.event("hudPosition",hud)
    expect_eq(vm.EcHudOffset,0)
    expect_eq(f.errors(),0)
end)
test("bowling toggle uses actual native values and leaves batting and pause alone",function()
    local f,engine=ready({game={setting_data={ValueListMainHUDSettings={{value=10},{value=20},{value=30}}}}})
    local settings={mainHUD=10}
    local party={party={getPrimaryPartyMember=function()return{settings=settings}end}}
    local match={pauseInfo={getPaused=function()return false end}}
    local hud={model={primaryPlayerIsBatter=false,tacticsMenuOpened=false}}
    for _,v in ipairs{20,30,10}do
        f.press("h") f.release("h") f.update(0.01,hud,engine,party,match)
        expect_eq(settings.mainHUD,v)
    end
    hud.model.primaryPlayerIsBatter=true
    f.press("h") f.release("h") f.update(0.01,hud,engine,party,match)
    expect_eq(settings.mainHUD,10)
    hud.model.primaryPlayerIsBatter=false match.pauseInfo.getPaused=function()return true end
    f.press("h") f.release("h") f.update(0.01,hud,engine,party,match)
    expect_eq(settings.mainHUD,10) expect_eq(f.errors(),0)
    match.pauseInfo.getPaused=function()return false end
    f.press("dpad-down") f.release("dpad-down") f.update(0.01,hud,engine,party,match)
    expect_eq(settings.mainHUD,20)
    f.match{offline=false}
    f.update(0.01,hud,engine,party,match)
    expect_eq(settings.mainHUD,10)
end)

test("missing bowling settings tolerate repeated shortcut presses", function()
    local f, engine = ready()
    engine = engine or f.engine()
    local settings={mainHUD=10}
    local party={party={getPrimaryPartyMember=function() return {settings=settings} end}}
    local match={pauseInfo={getPaused=function() return false end}}
    local hud={isCollapsed=10,model={primaryPlayerIsBatter=false,tacticsMenuOpened=false}}
    for _=1,30 do
        f.press("h"); f.release("h"); f.update(.016,hud,engine,party,match)
    end
    expect_eq(f.errors(),0)
    expect_eq(settings.mainHUD,10)
end)
