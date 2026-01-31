building = false
previewEntity = nil
canPlace = false
currentHeading = 0.0
PlacedFundaments = {}

AddEventHandler('onResourceStop', function(resource)
    if resource == GetCurrentResourceName() then
        if previewEntity and DoesEntityExist(previewEntity) then
            DeleteObject(previewEntity)
        end
        building = false
        print("🧹 Cleaned up preview entity on stop.")
    end
end)