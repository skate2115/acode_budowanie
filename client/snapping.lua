function TrySnapToExisting(coords, gridSize)
    local snapRange = gridSize * 1.3

    -- wymiary nowego modelu (nowy = ten którym robimy preview)
    local nMin, nMax = GetModelDimensions(Config.FundamentModel)
    local nLeft  = math.abs(nMin.x)
    local nRight = math.abs(nMax.x)
    local nBack  = math.abs(nMin.y)
    local nFront = math.abs(nMax.y)

    for _, f in pairs(PlacedFundaments) do
        local pos = f.coords
        local heading = f.heading or 0.0

        local diff = coords - pos
        local dist = #(diff)

        if dist < snapRange then
            -- lokalne osie sąsiada (right, forward) z jego heading
            local rad = math.rad(heading)
            local right = vector3(math.cos(rad), math.sin(rad), 0.0)
            local forward = vector3(-math.sin(rad), math.cos(rad), 0.0)

            -- projekcja różnicy na lokalne osie
            local localX = diff.x * right.x + diff.y * right.y  -- dot(diff, right)
            local localY = diff.x * forward.x + diff.y * forward.y -- dot(diff, forward)

            -- wymiary sąsiada (używamy modelu, ale możesz przechowywać własne)
            local pMin, pMax = f.minDim, f.maxDim
            if not pMin or not pMax then
                pMin, pMax = GetModelDimensions(Config.FundamentModel)
            end
            local pLeft  = math.abs(pMin.x)
            local pRight = math.abs(pMax.x)
            local pBack  = math.abs(pMin.y)
            local pFront = math.abs(pMax.y)
         	local snapCorrection = 0.08

            -- jeśli dominująca oś to X (prawo/lewo względem sąsiada)
            if math.abs(localX) > math.abs(localY) then
                if localX > 0 then
                    -- snap na prawo: przesunięcie = (pRight + nLeft) wzdłuż right
                    local shift = right * ((pRight + nLeft) - snapCorrection)
                    return vector3(pos.x + shift.x, pos.y + shift.y, pos.z + shift.z), heading, pos.z
                else
                    -- snap na lewo: przesunięcie = -(pLeft + nRight) wzdłuż right
                    local shift = right * -((pLeft + nRight) - snapCorrection)
                    return vector3(pos.x + shift.x, pos.y + shift.y, pos.z + shift.z), heading, pos.z
                end
            else
                -- dominująca oś Y (przód/tył względem sąsiada)
                if localY > 0 then
                    -- snap do przodu: (pFront + nBack) wzdłuż forward
                    local shift = forward * ((pFront + nBack) - snapCorrection)
                    return vector3(pos.x + shift.x, pos.y + shift.y, pos.z + shift.z), heading, pos.z
                else
                    -- snap do tyłu: -(pBack + nFront)
                    local shift = forward * -((pBack + nFront) - snapCorrection)
                    return vector3(pos.x + shift.x, pos.y + shift.y, pos.z + shift.z), heading, pos.z
                end
            end
        end
    end

    return nil, nil
end

function GetClosestFoundation(coords, radius)
    local closest, dist, heading
    for _, f in pairs(PlacedFundaments) do
        local d = #(coords - f.coords)
        if d < radius and (not dist or d < dist) then
            closest = f
            dist = d
            heading = f.heading
        end
    end
    if closest then
        return closest, closest.coords, heading
    end
    return nil, nil, nil
end

local function NormalizeHeading(h)
    h = h % 360
    if h < 0 then h = h + 360 end
    return h
end

function TrySnapWallToFoundation(foundation, isPreview)
    local fCoords = GetEntityCoords(foundation.obj) -- zawsze z obiektu!
    local fHeading = GetEntityHeading(foundation.obj)

    local modelFacingOffset = Config.WallModelFacing or 0
    local insetOffset = 0.11
    local wallBaseHeight = -0.05
    local wallPreviewOffset = 2.0

    -- ✅ pobierz faktyczny ground Z (nie z coords z tablicy)
    local success, groundZ = GetGroundZFor_3dCoord(fCoords.x, fCoords.y, fCoords.z + 2.0, false)
    local baseZ = success and groundZ or fCoords.z

    local newPos = vector3(fCoords.x, fCoords.y, baseZ)

    local minDim, maxDim = GetModelDimensions(Config.FundamentModel)
    local offsetY = math.abs(maxDim.y)
    local offsetX = math.abs(maxDim.x)

    local rad = math.rad(fHeading)
    local forward = vector3(-math.sin(rad), math.cos(rad), 0.0)
    local right = vector3(math.cos(rad), math.sin(rad), 0.0)

    -- wybierz bok na podstawie położenia gracza
    local ped = PlayerPedId()
    local pedCoords = GetEntityCoords(ped)
    local diff = pedCoords - fCoords
    local localX = diff.x * right.x + diff.y * right.y
    local localY = diff.x * forward.x + diff.y * forward.y

    local wallHeading = fHeading

    if math.abs(localX) > math.abs(localY) then
        if localX > 0 then
            newPos = newPos + right * (offsetX - insetOffset)
            wallHeading = fHeading + 90.0
        else
            newPos = newPos - right * (offsetX - insetOffset)
            wallHeading = fHeading - 90.0
        end
    else
        if localY > 0 then
            newPos = newPos + forward * (offsetY - insetOffset)
            wallHeading = fHeading
        else
            newPos = newPos - forward * (offsetY - insetOffset)
            wallHeading = fHeading + 180.0
        end
    end

    -- ✅ teraz preview i finalne mają osobne offsety
    local heightOffset = isPreview and wallPreviewOffset or wallBaseHeight
    newPos = vector3(newPos.x, newPos.y, baseZ + heightOffset)
    wallHeading = (wallHeading + modelFacingOffset) % 360

    if isPreview then
        DrawMarker(2, newPos.x, newPos.y, newPos.z, 0, 0, 0, 0, 0, 0,
            0.15, 0.15, 0.15, 0, 255, 255, 180, false, false, 2, false, nil, nil, false)
    end

    return newPos, wallHeading
end