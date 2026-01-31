Config = {}

-- Model fundamentu
Config.FundamentModel = `wood_foundament` -- możesz zmienić na własny model

-- Spróbuj 0, 90, 180, 270 — zmieniaj do momentu, aż preview będzie poprawne.
Config.WallModelFacing = 90

-- Odległość budowania
Config.BuildDistance = 3.0

-- Zakazane strefy (np. redzone, safezone)
Config.Zones = {
    {name = "safezone", center = vector3(750.7854, 1283.0669, 360.1461), radius = 80.0}, -- Stacja Radiowa
    {name = "safezone", center = vector3(1853.6666, 3688.0222, 33.2777), radius = 40.0}, -- Sandy Shores
    {name = "redzone", center = vector3(3531.4475, 3723.7451, 36.4394), radius = 150.0}, -- Labolatorium Humane Labs
    {name = "redzone", center = vector3(2500.0, -400.0, 50.0), radius = 200.0}, -- Siedziba NOOSE
    {name = "redzone", center = vector3(1707.9729, 2581.9150, 59.8843), radius = 230.0}, -- Więzienie Bolingbroke
    {name = "redzone", center = vector3(-217.3990, 6333.6714, 32.8003), radius = 600.0}, -- Paleto Bay
    {name = "redzone", center = vector3(-2202.9246, 3112.4668, 32.8101), radius = 600.0}, -- Baza Wojskowa
}