-- Full-page shader presentation inside the existing Obsidian tab.
return function(c)
    local make=c.Make local dead=false
    local page=c.Page
    for _,side in ipairs(page.Sides) do side.Visible=false end
    local root=make("Frame",{Name="PV_ShaderPage",Size=UDim2.fromScale(1,1),BackgroundColor3=Color3.new(0,0,0),BorderSizePixel=0,ZIndex=2},page.Container)
    make("TextLabel",{Name="CatalogTitle",Text="Shader catalog",Position=UDim2.fromOffset(18,5),Size=UDim2.new(1,-36,0,24),
        BackgroundTransparency=1,TextColor3=Color3.new(1,1,1),Font=Enum.Font.Gotham,TextSize=18,TextXAlignment=Enum.TextXAlignment.Left},root)
    local priorityLabel=make("TextLabel",{Name="SkyPriorityLabel",Text=c.Translate("Shader sky priority"),Position=UDim2.fromOffset(18,30),Size=UDim2.new(1,-36,0,17),
        BackgroundTransparency=1,TextColor3=Color3.new(1,1,1),Font=Enum.Font.Gotham,TextSize=12,TextXAlignment=Enum.TextXAlignment.Left},root)
    local modes={"Custom sky first","Shader sky first"}
    local buttons,api={},nil
    for i,mode in ipairs(modes) do
        local button=make("TextButton",{Name="SkyPriority"..i,Text=c.Translate(mode),Position=UDim2.new((i-1)*.5, i==1 and 18 or 2,0,48),
            Size=UDim2.new(.5,-20,0,27),BorderSizePixel=0,Font=Enum.Font.Gotham,TextSize=12,TextWrapped=true,TextColor3=Color3.new(1,1,1)},root)
        make("UICorner",{CornerRadius=UDim.new(0,5)},button)
        buttons[i]=button
        c.Connect(button.Activated,function() if not dead then c.SetSkyMode(mode) api:Refresh() end end)
    end
    make("Frame",{Position=UDim2.fromOffset(12,84),Size=UDim2.new(1,-32,0,1),BorderSizePixel=0,BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=.85},root)
    local sidebar=make("Frame",{Name="Sidebar",Position=UDim2.fromOffset(12,96),Size=UDim2.new(0,112,1,-108),
        BackgroundTransparency=1,BorderSizePixel=0},root)
    local content=make("Frame",{Name="CatalogContent",Position=UDim2.fromOffset(136,96),Size=UDim2.new(1,-148,1,-108),BackgroundTransparency=1},root)
    api={Host=content,Sidebar=sidebar}
    function api:Refresh()
        if dead then return end
        priorityLabel.Text=c.Translate("Shader sky priority")
        for i,mode in ipairs(modes) do
            local selected=c.GetSkyMode()==mode
            buttons[i].Text=c.Translate(mode)
            buttons[i].BackgroundColor3=selected and Color3.fromRGB(76,76,76) or Color3.fromRGB(32,32,32)
        end
    end
    api:Refresh()
    function api:IsOpen() return not dead and c.MenuOpen() and c.IsPageActive() end
    function api:Destroy() dead=true end
    return api
end
