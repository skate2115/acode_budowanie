function SetupPreview(entity)
    SetEntityAlpha(entity, 180, false)
    SetEntityInvincible(entity, true)
    SetEntityCollision(entity, false, false)
    FreezeEntityPosition(entity, true)
end

function DrawPreviewMarker(coords, state)
    DrawMarker(28, coords.x, coords.y, coords.z + 0.05, 0, 0, 0, 0, 0, 0,
        0.6, 0.6, 0.6,
        state and 0 or 255,
        state and 255 or 0,
        0, 120, false, false, 2, nil, nil, false)
end

function IsNearWater(coords)
    local startZ = coords.z + 2.0
    local endZ = coords.z - 5.0
    return TestProbeAgainstWater(coords.x, coords.y, startZ, coords.x, coords.y, endZ)
end

function IsInRestrictedZone(coords)
    for _, z in pairs(Config.Zones) do
        if #(coords - z.center) < z.radius then return true end
    end
    return false
end

-- 📦 FUNKCJE OGÓLNE -------------------------------------------------------

local hammerProp = nil
local function AttachHammer()
    local ped = PlayerPedId()
    local model = `prop_tool_hammer`
    RequestModel(model)
    while not HasModelLoaded(model) do Wait(10) end

    hammerProp = CreateObject(model, 0, 0, 0, true, true, false)
    AttachEntityToEntity(
        hammerProp,
        ped,
        GetPedBoneIndex(ped, 57005),
        0.13, 0.02, -0.02,
        250.0, 280.0, 20.0,
        true, true, false, true, 1, true
    )
end

local function DetachHammer()
    if hammerProp and DoesEntityExist(hammerProp) then
        DeleteEntity(hammerProp)
        hammerProp = nil
    end
end

function PlayBuildAnim()
    local ped = PlayerPedId()
    RequestAnimDict('amb@world_human_hammering@male@base')
    while not HasAnimDictLoaded('amb@world_human_hammering@male@base') do Wait(10) end
    AttachHammer()
    TaskPlayAnim(ped, 'amb@world_human_hammering@male@base', 'base', 8.0, -8.0, -1, 1, 0, false, false, false)
end

function PlayRemoveAnim()
    local ped = PlayerPedId()
    RequestAnimDict('amb@world_human_hammering@male@exit')
    while not HasAnimDictLoaded('amb@world_human_hammering@male@exit') do Wait(10) end
    AttachHammer()
    TaskPlayAnim(ped, 'amb@world_human_hammering@male@exit', 'exit', 8.0, -8.0, -1, 1, 0, false, false, false)
end

function StopBuildAnim()
    local ped = PlayerPedId()
    ClearPedTasks(ped)
    DetachHammer()
end

-- 📦 USUWANIE BUDOWLI -------------------------------------------------------

RegisterNetEvent('build:client:removeObject', function(netId, item)
    local obj = NetworkGetEntityFromNetworkId(netId)
    if not DoesEntityExist(obj) then return end

    PlayRemoveAnim()

    if lib.progressCircle({
        duration = 2500,
        label = 'Rozbieranie...',
        icon = 'hammer-crash',
        disable = { move = true, combat = true, car = true },
    }) then
        StopBuildAnim()
        DeleteEntity(obj)
        TriggerServerEvent('build:removeObject', netId, item)
        lib.notify({ title = 'Rozebrano konstrukcję', type = 'success' })
    else
        StopBuildAnim()
        lib.notify({ title = 'Anulowano rozbieranie', type = 'error' })
    end
end)