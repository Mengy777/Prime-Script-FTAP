from support import Disk,session

lua,_,_,_=session(Disk())
lua.execute(r'''
-- Deterministic camera transforms, not an engine rendering test.
CFrame.new=function(value) return {Position=type(value)=='table' and value or Vector3.zero,LookVector=Vector3.new(0,0,-1)} end
CFrame.lookAt=function(eye,focus,up) return {Position=eye,LookVector=(focus-eye).Unit,UpVector=up} end
local W=TEST_SERVICES.Workspace
local me=TEST_SERVICES.Players.LocalPlayer
local original=W.CurrentCamera
original.CameraType=Enum.CameraType.Custom
original.CFrame=CFrame.new(Vector3.new(3,4,5))original.Focus=CFrame.new(Vector3.new(3,4,-5))
local originalFrame,originalFocus=original.CFrame,original.Focus
local own=Instance.new('Folder')own.Name=me.Name..'SpawnedInToys'own.Parent=W
W.ChildAdded:Fire(own)
local foreign=Instance.new('Folder')foreign.Name='SomeoneElseSpawnedInToys'foreign.Parent=W
local function rocket(folder,x)
 local model=Instance.new('Model')model.Name='BombMissile'
 local part=Instance.new('Part')part.Name='Body'part.Size=Vector3.new(2,2,4)
 part.Position=Vector3.new(x,12,0)part.CFrame=CFrame.new(part.Position)
 part.AssemblyLinearVelocity=Vector3.new(0,0,-40)part.Parent=model
 model.PrimaryPart=part
 model.GetBoundingBox=function()return part.CFrame,part.Size end
 model.Parent=folder folder.ChildAdded:Fire(model)
 return model,part
end
local function tick()
 TEST_SERVICES.RunService._render.PrimeVisualsCinematicCamera(.6)
end
local first,firstPart=rocket(own,10)
local second,secondPart=rocket(own,20)
rocket(foreign,999)
TEST_OPTIONS.rocketFollowEnabled:SetValue(true)
tick()
assert(original.CameraType==Enum.CameraType.Scriptable)
assert(original.CFrame.Position.X==20,'did not choose latest own rocket')
assert(original.CFrame.Position.Z>secondPart.Position.Z,'third person should trail the rocket')
TEST_OPTIONS.rocketCameraView:SetValue('First person')tick()
assert(original.CFrame.Position.Z<secondPart.Position.Z,'first person should look forward from the nose')
local third,thirdPart=rocket(own,30)
tick()
assert(original.CFrame.Position.X==30,'new own spawn did not take over')
assert(thirdPart.Position.X==30 and thirdPart.AssemblyLinearVelocity.Z==-40,'camera changed rocket physics')
third:Destroy()tick()tick()
assert(original.CameraType==Enum.CameraType.Custom,'destruction selected an older rocket')
TEST_OPTIONS.rocketFollowEnabled:SetValue(false)
assert(original.CameraType==Enum.CameraType.Custom and original.CFrame==originalFrame and original.Focus==originalFocus)
-- Keep chronological spawn order across toggle cycles.
rocket(own,40)
TEST_OPTIONS.rocketFollowEnabled:SetValue(true)tick()
assert(original.CFrame.Position.X==40)
local replacement=Instance.new('Camera')replacement.CameraType=Enum.CameraType.Custom
replacement.CFrame=CFrame.new(Vector3.new(8,9,10))replacement.Focus=CFrame.new(Vector3.new(8,9,0))replacement.Parent=W
local replacementFrame=replacement.CFrame
W.CurrentCamera=replacement tick()
assert(original.CameraType==Enum.CameraType.Custom and original.CFrame==originalFrame)
assert(replacement.CameraType==Enum.CameraType.Scriptable)
-- Loss of the target and all alternatives restores the camera while waiting.
for _,toy in ipairs(own:GetChildren())do toy:Destroy()end
tick()
assert(replacement.CameraType==Enum.CameraType.Custom and replacement.CFrame==replacementFrame)
tick()
assert(replacement.CameraType==Enum.CameraType.Custom,'foreign rocket selected while waiting')
rocket(own,50)tick()
assert(replacement.CameraType==Enum.CameraType.Scriptable and replacement.CFrame.Position.X==50)
me.CharacterRemoving:Fire(me.Character)
assert(not TEST_OPTIONS.rocketFollowEnabled.Value and replacement.CameraType==Enum.CameraType.Custom)
TEST_OPTIONS.rocketFollowEnabled:SetValue(true)tick()
TEST_OPTIONS.spectateEnabled:SetValue(true)
assert(not TEST_OPTIONS.rocketFollowEnabled.Value,'camera modes did not exclude one another')
TEST_OPTIONS.rocketFollowEnabled:SetValue(true)tick()
assert(not TEST_OPTIONS.spectateEnabled.Value)
TEST_ACTIONS['Unload script']()
assert(replacement.CameraType==Enum.CameraType.Custom and replacement.CFrame==replacementFrame)
assert(not TEST_SERVICES.RunService._render.PrimeVisualsCinematicCamera)
for _,connection in ipairs(own.ChildAdded.handlers)do assert(not connection.active,'spawn listener leaked')end
''')
print('PASS rocket camera: newest own spawn, both views, physics unchanged, waiting, replacement, death, conflicts and unload')
