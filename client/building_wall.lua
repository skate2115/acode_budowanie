RegisterNetEvent('acode_budowanie:useWall', function()
    if building then return end
    building = true

    local model = `wood_wall`
    RequestModel(model)
    while not HasModelLoaded(model) do Wait(0) end

    previewEntity = CreateObject(model, 0, 0, 0, false, false, false)
    SetupPreview(previewEntity)

    CreateThread(function()
        while building do
            Wait(0)
            local ped = PlayerPedId()
            local pedCoords = GetEntityCoords(ped)
            local forward = GetEntityForwardVector(ped)
            local coords = pedCoords + (forward * 1.5)

            local foundation, fCoords, fHeading = GetClosestFoundation(coords, 2.5)
            local canSnap = false
            if foundation then
                coords, currentHeading = TrySnapWallToFoundation(foundation, true)
                canSnap = true
            end

            SetEntityCoords(previewEntity, coords.x, coords.y, coords.z, false, false, false, false)
            SetEntityHeading(previewEntity, currentHeading)

            DrawPreviewMarker(coords, canSnap)

            if IsControlJustPressed(0, 191) then
                if canSnap then
                    local coords, heading = TrySnapWallToFoundation(foundation, false)
                    PlaceWall(coords, currentHeading)
                else
                    lib.notify({ title = "Nie możesz postawić ściany!", type = "error" })
                end
            end

            if IsControlJustPressed(0, 194) then
                DeleteObject(previewEntity)
                building = false
                print("❌ Budowanie anulowane (ściana)")
            end
        end
    end)
end)

function PlaceWall(coords, heading)
    PlayBuildAnim()

    if lib.progressCircle({
        duration = 3000,
        position = 'bottom',
        label = 'Budowanie ściany...',
        icon = 'hammer',
        disable = { move = true, car = true, combat = true },
    }) then
        StopBuildAnim()

        local obj = CreateObject(`wood_wall`, coords.x, coords.y, coords.z, true, true, false)
        if not DoesEntityExist(obj) then
            lib.notify({ type = 'error', title = 'Nie udało się utworzyć ściany!' })
            return
        end

        SetEntityHeading(obj, heading)
        FreezeEntityPosition(obj, true)
        SetEntityDynamic(obj, false)

        local netId = NetworkGetNetworkIdFromEntity(obj)
        SetNetworkIdExistsOnAllMachines(netId, true)

        exports.ox_target:addLocalEntity(obj, {
            {
                icon = 'fa-solid fa-hammer-crash',
                label = 'Rozbierz ścianę',
                distance = 2.0,
                onSelect = function()
                    TriggerEvent('build:client:removeObject', netId, 'wood_wall')
                end
            }
        })

        lib.notify({ title = '✅ Ściana postawiona!', type = 'success' })
    else
        StopBuildAnim()
        lib.notify({ title = 'Budowanie anulowane.', type = 'error' })
    end
end