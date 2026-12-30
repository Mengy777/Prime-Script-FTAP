-- Passive local camera for the player's existing FTAP BombMissile toys.
return function(c)
 local v,W,me=c.Controls,c.Workspace,c.Players.LocalPlayer
 local dead=false
 local target,part,radius
 local elapsed=.5
 local camera,saved
 local status,lastStatus
 local scopes={}
 local serials=setmetatable({},{__mode="k"})
 local serial=0
 local function label(text)
  local translated=c.Translate(text)
  if status and lastStatus~=translated then status:SetText(translated)lastStatus=translated end
 end
 local function release()
  if camera and saved then
   pcall(function()
    camera.CameraType=saved.kind
    camera.CFrame=saved.cf camera.Focus=saved.focus
    local h=me.Character and me.Character:FindFirstChildOfClass("Humanoid")
    if saved.subject and saved.subject.Parent then camera.CameraSubject=saved.subject
    elseif h then camera.CameraSubject=h end
   end)
  end
  camera=nil saved=nil
 end
 local function stop()
  release()target=nil part=nil radius=nil elapsed=.5
 end
 local function ownFolders()
  local folders={}
  local normal=W:FindFirstChild(me.Name.."SpawnedInToys")
  if normal then folders[#folders+1]=normal end
  local items=W:FindFirstChild("PlotItems")
  local plots=W:FindFirstChild("Plots")
  if items and plots then
   for _,plot in ipairs(plots:GetChildren())do
    local sign=plot:FindFirstChild("PlotSign")
    local owners=sign and sign:FindFirstChild("ThisPlotsOwners")
    if owners then for _,owner in ipairs(owners:GetChildren())do
     if owner.Value==me.Name then
      local folder=items:FindFirstChild(plot.Name)
      if folder then folders[#folders+1]=folder end
      break
     end
    end end
   end
  end
  return folders
 end
 local function findRocket()
  local found,root,newest=nil,nil,-1
  local currentScopes={}
  for _,folder in ipairs(ownFolders())do
   currentScopes[folder]=true
   if not scopes[folder]then
    local function remember(toy)
     if toy.Name=="BombMissile" and not serials[toy]then serial=serial+1 serials[toy]=serial end
    end
    scopes[folder]=folder.ChildAdded:Connect(remember)
    for _,toy in ipairs(folder:GetChildren())do remember(toy)end
   end
   for _,toy in ipairs(folder:GetChildren())do
    if toy.Name=="BombMissile" then
     if not serials[toy]then serial=serial+1 serials[toy]=serial end
     local candidate=toy:IsA("BasePart") and toy
      or (toy:IsA("Model") and (toy.PrimaryPart or toy:FindFirstChildWhichIsA("BasePart",true)))
     if candidate and (serials[toy] or -1)>newest then
      found,root,newest=toy,candidate,serials[toy]
     end
    end
   end
  end
  for folder,connection in pairs(scopes)do
   if not currentScopes[folder]then connection:Disconnect()scopes[folder]=nil end
  end
  -- Once the newest spawn disappears, wait for a new spawn instead of an older rocket.
  if newest~=serial then found=nil root=nil end
  if found~=target then release()end
  target,part=found,root
  if found then
   radius=math.clamp(root.Size.Magnitude/2,.5,30)
   if found:IsA("Model")then
    local ok,_,size=pcall(found.GetBoundingBox,found)
    if ok then radius=math.clamp(size.Magnitude/2,.5,30)end
   end
  end
 end
 local function update(dt)
  if dead or not v.rocketFollowEnabled then return end
  -- An explicitly selected camera mode takes over immediately.
  if v.freeCameraEnabled or v.spectateEnabled or v.camThird or v.minecraftEnabled then
   c.Setters.rocketFollowEnabled(false,true)return
  end
  elapsed=elapsed+dt
  if target and (not target:IsDescendantOf(W) or not part or not part:IsDescendantOf(W))then
   release()target=nil part=nil radius=nil elapsed=0
  end
  if elapsed>=.5 then elapsed=0 findRocket()end
  if not target then label("Waiting for your rocket")return end
  local current=W.CurrentCamera
  if camera~=current then release()end
  if not current then return end
  if not saved then
   camera=current
   saved={kind=camera.CameraType,subject=camera.CameraSubject,cf=camera.CFrame,focus=camera.Focus}
  end
  local velocity=part.AssemblyLinearVelocity
  local forward=velocity.Magnitude>2 and velocity.Unit or part.CFrame.LookVector
  local up=math.abs(forward.Y)>.98 and Vector3.new(1,0,0) or Vector3.yAxis
  local position=part.Position
  local view,focus
  if v.rocketCameraView=="First person" then
   local eye=position+forward*(radius+.5)
   focus=eye+forward*20 view=CFrame.lookAt(eye,focus,up)
  else
   local distance=math.max(v.rocketCameraDistance or 12,radius+3)
   focus=position+forward*2
   view=CFrame.lookAt(position-forward*distance+up*3,focus,up)
  end
  camera.CameraType=Enum.CameraType.Scriptable
  camera.CFrame=view camera.Focus=CFrame.new(focus)
  label("Following your rocket")
 end
 local group=c.Group("Favorites","Rocket camera",2)
 c.Toggle(group,"rocketFollowEnabled","Follow rocket",false,function(on)
  stop()
  if on then
   for _,key in ipairs({"freeCameraEnabled","spectateEnabled","camThird","minecraftEnabled"})do
    if v[key] and c.Setters[key]then c.Setters[key](false,true)end
   end
  end
  label(on and "Waiting for your rocket" or "Rocket camera disabled")
 end)
 local panel=c.Panel("rocketFollowEnabled")
 c.Choice(panel,"rocketCameraView","Camera view",{"Third person","First person"},"Third person",function()end)
 c.Slider(panel,"rocketCameraDistance","Follow distance",3,40,12,1,function()end)
 status=group:AddLabel(c.Translate("Rocket camera disabled"))
 findRocket()target=nil part=nil radius=nil
 local foldersChanged=W.ChildAdded:Connect(function(child)
  if child.Name==me.Name.."SpawnedInToys" or child.Name=="PlotItems" or child.Name=="Plots"then
   -- Discover own folders even while disabled, so subsequent spawns keep their order.
   findRocket()
   if not v.rocketFollowEnabled then target=nil part=nil radius=nil end
  end
 end)
 local death=me.CharacterRemoving:Connect(function()
  if v.rocketFollowEnabled then c.Setters.rocketFollowEnabled(false,true)else stop()end
 end)
 return {Update=function(_,dt)update(dt)end,Destroy=function()
  if dead then return end dead=true death:Disconnect()foldersChanged:Disconnect()stop()
  for _,connection in pairs(scopes)do connection:Disconnect()end scopes={}
 end}
end
