RegisterNetEvent('acode_budowanie:useFundament', function()
    if building then return end
    building = true

    local model = Config.FundamentModel
    RequestModel(model)
    while not HasModelLoaded(model) do Wait(0) end
    print('✅ Event działa, model załadowany:', model)

    previewEntity = CreateObject(model, 0.0, 0.0, 0.0, false, false, false)
    if not DoesEntityExist(previewEntity) then
        print("^1❌ Nie udało się stworzyć obiektu preview!^0")
        building = false
        return
    end

    local minDim, maxDim = GetModelDimensions(model)
    local modelHeight = maxDim.z - minDim.z
    local modelSize = maxDim - minDim
    local gridSize = math.max(modelSize.x, modelSize.y)

    print(string.format("📏 Wymiary modelu: X=%.2f Y=%.2f Z=%.2f (Grid=%.2f)", modelSize.x, modelSize.y, modelSize.z, gridSize))

    SetupPreview(previewEntity)

    CreateThread(function()
        while building do
            Wait(0)

            local ped = PlayerPedId()
            local pedCoords = GetEntityCoords(ped)
            local forward = GetEntityForwardVector(ped)
            local coords = pedCoords + (forward * 1.5)

            local success, groundZ = GetGroundZFor_3dCoord(coords.x, coords.y, coords.z + 5.0, false)
            if not success then groundZ = pedCoords.z - 1.0 end
            coords = vector3(coords.x, coords.y, groundZ + (modelHeight / 2.0))

            if IsControlPressed(0, 44) then currentHeading -= 1.0
            elseif IsControlPressed(0, 38) then currentHeading += 1.0 end

            local snappedCoords, snappedHeading, snappedZ = TrySnapToExisting(coords, gridSize)
            if snappedCoords then
                coords = vector3(snappedCoords.x, snappedCoords.y, snappedZ or snappedCoords.z)
                if snappedHeading then currentHeading = snappedHeading end
            end

            SetEntityCoords(previewEntity, coords.x, coords.y, coords.z, false, false, false, false)
            SetEntityHeading(previewEntity, currentHeading)

            local waterTest = IsNearWater(coords)
            local inZone = IsInRestrictedZone(coords)
            canPlace = not (waterTest or inZone)

            for _, f in pairs(PlacedFundaments) do
                local dist = #(coords - f.coords)
                if dist < (gridSize * 0.6) then canPlace = false break end
            end

            DrawPreviewMarker(coords, canPlace)

            if IsControlJustPressed(0, 191) then
                if canPlace then
                    PlaceFundament(coords, currentHeading)
                else
                    print("❌ Nie możesz tu postawić (woda lub strefa)")
                end
            end

            if IsControlJustPressed(0, 194) then
                DeleteObject(previewEntity)
                previewEntity = nil
                building = false
                print("❌ Budowanie anulowane")
            end
        end
    end)
end)

function PlaceFundament(coords, heading)
    PlayBuildAnim()

    if lib.progressCircle({
        duration = 3000,
        position = 'bottom',
        label = 'Budowanie fundamentu...',
        icon = 'hammer',
        disable = { move = true, car = true, combat = true },
    }) then
        StopBuildAnim()

        local model = Config.FundamentModel
        RequestModel(model)
        while not HasModelLoaded(model) do Wait(10) end

        local obj = CreateObject(model, coords.x, coords.y, coords.z, true, true, false)
        if not DoesEntityExist(obj) then
            lib.notify({ type = 'error', title = 'Nie udało się utworzyć obiektu' })
            return
        end

        SetEntityHeading(obj, heading)
        PlaceObjectOnGroundProperly(obj)
        FreezeEntityPosition(obj, true)
        SetEntityAsMissionEntity(obj, true, true)
        SetEntityDynamic(obj, false)

        local netId = NetworkGetNetworkIdFromEntity(obj)
        SetNetworkIdExistsOnAllMachines(netId, true)

        exports.ox_target:addLocalEntity(obj, {
            {
                icon = 'fa-solid fa-hammer-crash',
                label = 'Rozbierz fundament',
                distance = 2.0,
                onSelect = function()
                    TriggerEvent('build:client:removeObject', netId, 'wood_foundament')
                end
            }
        })

        lib.notify({ title = '✅ Fundament postawiony!', type = 'success' })
    else
        StopBuildAnim()
        lib.notify({ title = 'Budowanie anulowane.', type = 'error' })
    end
end