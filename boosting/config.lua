-- Car Boosting Config

BoostingConfig = {}

BoostingConfig.Cars = {
    { model = 'sultan', label = 'Sultan', minLevel = 1, reward = 5000, rep = 10, crypto = 2 },
    { model = 'elegy', label = 'Elegy', minLevel = 2, reward = 7000, rep = 15, crypto = 3 },
    { model = 'jester', label = 'Jester', minLevel = 3, reward = 9000, rep = 20, crypto = 4 },
    -- Add more cars as needed
}

BoostingConfig.DeliveryPoints = {
    vector3(1200.0, -3000.0, 5.0),
    vector3(-500.0, -2200.0, 6.0),
    vector3(800.0, -1000.0, 26.0),
    -- Add more delivery points as needed
}

BoostingConfig.Classes = {
    [1] = { exp = 0,   name = 'D class' },
    [2] = { exp = 100, name = 'C class' },
    [3] = { exp = 300, name = 'B class' },
    [4] = { exp = 700, name = 'A class' },
    [5] = { exp = 1500, name = 'S class' },
}
