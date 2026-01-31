local placedObjects = {}

-- 📦 Fundament postawiony
RegisterNetEvent('build:placedFundament', function(coords, netId)
    local src = source
    local identifier = GetPlayerIdentifier(src)
    placedObjects[netId] = { owner = identifier, type = 'wood_foundament' }

    exports.ox_inventory:RemoveItem(src, 'wood_foundament', 1)
end)

-- 🧱 Ściana postawiona
RegisterNetEvent('build:placedWall', function(coords, netId)
    local src = source
    local identifier = GetPlayerIdentifier(src)
    placedObjects[netId] = { owner = identifier, type = 'wood_wall' }

    exports.ox_inventory:RemoveItem(src, 'wood_wall', 1)
end)

-- 🗑️ Usuwanie budowli i zwrot itemu
RegisterNetEvent('build:removeObject', function(netId)
    local src = source
    local identifier = GetPlayerIdentifier(src)
    local data = placedObjects[netId]
    if not data then return end

    -- tylko właściciel może usunąć
    if data.owner ~= identifier then
        TriggerClientEvent('ox_lib:notify', src, {
            type = 'error',
            title = 'Nie możesz tego usunąć!',
            description = 'To nie jest twoja budowla.'
        })
        return
    end

    local ent = NetworkGetEntityFromNetworkId(netId)
    if DoesEntityExist(ent) then
        DeleteEntity(ent)
    end

    placedObjects[netId] = nil

    -- zwróć item właścicielowi
    exports.ox_inventory:AddItem(src, data.type, 1)
    TriggerClientEvent('ox_lib:notify', src, {
        type = 'success',
        title = 'Usunięto budowlę',
        description = 'Przedmiot przywrócony do ekwipunku.'
    })
end)