// 🔹 Cargar historias primero
let histories = StadiumDataManager.shared.loadHistories()

// 🔹 Luego crear el arreglo usando histories
let stadiums: [Stadium] = [
    
    Stadium(
        id: 1,
        name: "Estadio Banorte (Azteca)",
        city: "Ciudad de México",
        description: "Anteriormente, estadio azteca",
        latitude: 19.302889,
        longitude: -99.150517,
        modelName: "Estadio",
        initialAngleX: 0.0,
        initialAngleY: 1.5,
        scale3D: 0.005,
        position3D: SIMD3(0, -1.3, -2.0),
        history: histories?.historiaAzteca
    ),
    
    Stadium(
        id: 3,
        name: "Estadio BBVA",
        city: "Monterrey",
        description: "Estadio moderno en Monterrey, inaugurado en 2015.",
        latitude: 25.66921455,
        longitude: -100.245235863835,
        modelName: "EstadioBBVA",
        initialAngleX: 2.0,
        initialAngleY: 3.0,
        scale3D: 0.007,
        position3D: SIMD3(0, -1.0, -2.0),
        history: histories?.historiaBBVA
    ),
    
    Stadium(
        id: 2,
        name: "Estadio Akron",
        city: "Zapopan, Guadalajara",
        description: "Inaugurado en 2010.",
        latitude: 20.682072,
        longitude: -103.462471391614,
        modelName: "EstadioAkron",
        initialAngleX: -0.8,
        initialAngleY: 0.0,
        scale3D: 0.0005, // 🔹 más pequeño
        position3D: SIMD3(4000, -10000, -100), // 🔹 más a la derecha y más abajo

        history: histories?.historiaAkron
    ),
    
]
