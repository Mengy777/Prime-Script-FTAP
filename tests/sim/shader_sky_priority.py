from support import Disk, session

disk=Disk()
lua, *_ = session(disk)
lua.execute(r"""
local L=TEST_SERVICES.Lighting
local function sky()
 local found,count=nil,0
 for _,o in ipairs(L:GetChildren()) do
  if o:IsA('Sky') then found=o count=count+1 end
 end
 assert(count==1,'expected exactly one active Sky, got '..count)
 return found
end
local function custom()
 TEST_OPTIONS.collectionSky:SetValue('Crimson')
 TEST_ACTIONS['Apply selected skybox']()
end
local function customVisible()
 assert(sky().Name=='PrimeVisualsSky' and sky().SkyboxBk:find('401664839',1,true))
end
local function shaderVisible()
 assert(sky().Name=='PV_PresetSky' and sky().SkyboxUp=='rbxassetid://323493360')
end
TEST_OPTIONS.visualPreset:SetValue('Tokyowami')
TEST_OPTIONS.visualPresetEnabled:SetValue(true)
shaderVisible()
custom()
customVisible()
assert(TEST_OPTIONS.visualPresetEnabled.Value,'custom sky disabled the shader')
TEST_OPTIONS.shaderSkyMode:SetValue('Shader sky first')
shaderVisible()
assert(TEST_OPTIONS.visualPresetEnabled.Value)
TEST_OPTIONS.visualPreset:SetValue('Silent Target / Arctic')
customVisible()
TEST_OPTIONS.visualPreset:SetValue('Tokyowami')
shaderVisible()
TEST_OPTIONS.shaderSkyMode:SetValue('Custom sky first')
customVisible()
TEST_OPTIONS.visualPresetEnabled:SetValue(false)
customVisible()
TEST_OPTIONS.visualPresetEnabled:SetValue(true)
customVisible()
TEST_ACTIONS['Reset sky']()
shaderVisible()
assert(TEST_OPTIONS.visualPresetEnabled.Value,'sky reset disabled the shader')
TEST_OPTIONS.visualPresetEnabled:SetValue(false)
assert(not L:FindFirstChild('PV_PresetSky'))
custom()
TEST_OPTIONS.visualPresetEnabled:SetValue(true)
TEST_OPTIONS.shaderSkyMode:SetValue('Shader sky first')
shaderVisible()
TEST_DRAIN()
print('PASS shader/custom sky priority, switching, reset and restoration')
""")
restored, *_=session(disk)
restored.execute(r"""
assert(TEST_OPTIONS.shaderSkyMode.Value=='Shader sky first')
assert(TEST_OPTIONS.visualPresetEnabled.Value)
assert(TEST_SERVICES.Lighting:FindFirstChild('PV_PresetSky'))
TEST_OPTIONS.shaderSkyMode:SetValue('Custom sky first')
assert(TEST_SERVICES.Lighting:FindFirstChild('PrimeVisualsSky').SkyboxBk:find('401664839',1,true))
print('PASS saved priority and custom sky survive reload')
""")
