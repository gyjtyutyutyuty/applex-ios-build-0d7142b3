import Foundation

/// Shipped content: store catalogue, tutorials, news and socials.
/// Kept in Swift so the app has no network dependency for the shell.
enum ContentData {
    static let storeProducts: [StoreProduct] = [
        StoreProduct(id: "pass-basic", name: "Pase Básico", subtitle: "Escuadrón · 1 temporada", price: 79, tag: nil, glyph: "ticket"),
        StoreProduct(id: "pass-elite", name: "Pase Élite", subtitle: "Escuadrón · tokens + misiones", price: 249, tag: "TOP", glyph: "star"),
        StoreProduct(id: "pass-elite-plus", name: "Pase Élite Plus", subtitle: "20 niveles + 400 tokens", price: 599, tag: nil, glyph: "bolt"),
        StoreProduct(id: "diamonds-100", name: "100 diamantes", subtitle: "Entrega inmediata", price: 35, tag: nil, glyph: "diamond"),
        StoreProduct(id: "diamonds-500", name: "500 diamantes", subtitle: "Bonus +25", price: 169, tag: nil, glyph: "diamond"),
        StoreProduct(id: "diamonds-1000", name: "1.000 diamantes", subtitle: "Bonus +80", price: 319, tag: "VALOR", glyph: "diamond"),
        StoreProduct(id: "weekly", name: "Membresía Semanal", subtitle: "140 diamantes + recompensas", price: 99, tag: nil, glyph: "calendar"),
        StoreProduct(id: "monthly", name: "Membresía Mensual", subtitle: "450 diamantes + recompensas", price: 259, tag: nil, glyph: "calendar"),
        StoreProduct(id: "level-up", name: "Subida de Nivel", subtitle: "Nivel 1 → 70", price: 449, tag: nil, glyph: "chart"),
        StoreProduct(id: "rank-boost", name: "Impulso de Rango", subtitle: "Heroico garantizado", price: 899, tag: "PRO", glyph: "shield"),
        StoreProduct(id: "renombre", name: "Cambio de Nombre", subtitle: "Incluye tarjeta de renombre", price: 129, tag: nil, glyph: "pencil"),
        StoreProduct(id: "sensi", name: "Pack Sensibilidad", subtitle: "Configuración pro importable", price: 49, tag: nil, glyph: "sliders"),
    ]


    static let aimPatches: [AimPatch] = [
        AimPatch(
            id: "head",
            name: "CABEZA",
            project: "CABEZA",
            subtitle: "Anclaje a cabeza",
            detail: "El asistente prioriza la cabeza. El paquete más directo del loadout.",
            group: "loadout",
            badge: "LOADOUT",
            file: "head.APPLEX",
            size: 48214,
            sha256: "7f4aa3df0bbdc9e51df5687a33c3e04b678636549e1ae3b94ee6f8cce9429add",
            packageID: "668D6990-D407-439F-8846-2AC6E03498BA",
            target: "Free Fire MAX",
            bundle: "com.dts.freefiremax",
            version: "2026-12-29T06:00:00.000Z",
            order: 1
        ),
        AimPatch(
            id: "neck",
            name: "CUELLO",
            project: "CUELLO",
            subtitle: "Anclaje al cuello",
            detail: "Corrige al cuello y sube solo en el remate. Transición más suave que HEAD.",
            group: "loadout",
            badge: "LOADOUT",
            file: "neck.APPLEX",
            size: 48214,
            sha256: "b57ada20d0dec183f82c0d11f7938d3eabf03c1c130e6c800ac5f6aca91e13a7",
            packageID: "74028F92-DE35-43F0-8E40-423D10EE3D42",
            target: "Free Fire MAX",
            bundle: "com.dts.freefiremax",
            version: "2026-12-29T06:00:00.000Z",
            order: 2
        ),
        AimPatch(
            id: "drag",
            name: "DRAG",
            project: "HS PESSCOSO",
            subtitle: "Arrastre de pecho",
            detail: "Seguimiento con arrastre sobre el pecho, pensado para ráfagas y recoil bajo.",
            group: "loadout",
            badge: "LOADOUT",
            file: "drag.APPLEX",
            size: 48221,
            sha256: "75e6bccc60f5b9ffd8ec3ef5f82305538ffc8bf70dd60128bddca3499474da3b",
            packageID: "6E3DE2CA-1F8D-435F-A366-7692994D0094",
            target: "Free Fire MAX",
            bundle: "com.dts.freefiremax",
            version: "2026-12-29T06:00:00.000Z",
            order: 3
        ),
        AimPatch(
            id: "pecho",
            name: "PECHO",
            project: "HS SLA PECHO",
            subtitle: "Anclaje al pecho",
            detail: "Anclaje estable al pecho. El paquete de media distancia del loadout.",
            group: "loadout",
            badge: "LOADOUT",
            file: "pecho.APPLEX",
            size: 48222,
            sha256: "3ae6c70acc032fa08976731bafab3ba4bfb2dc428fe21275cd0ab1084fc2bf6e",
            packageID: "6A510E8A-A467-48D3-B81D-7B6E482FEFCB",
            target: "Free Fire MAX",
            bundle: "com.dts.freefiremax",
            version: "2026-12-29T06:00:00.000Z",
            order: 4
        ),
        AimPatch(
            id: "antena-balas",
            name: "ANTENA BALAS",
            project: "ANTENA BALAS",
            subtitle: "Antena · balas",
            detail: "Variante ANTENA del paquete BALAS.",
            group: "loadout",
            badge: "ANTENA",
            file: "antena-balas.APPLEX",
            size: 48211,
            sha256: "6e9f3d0487c09546036ac129941c1e239bc66b3b74fbd34c987bf6d47599e901",
            packageID: "11170C8E-6649-4CD3-93A9-E79D9D138F37",
            target: "Free Fire MAX",
            bundle: "com.dts.freefiremax",
            version: "2026-12-29T06:00:00.000Z",
            order: 5
        ),
        AimPatch(
            id: "antena-cuello",
            name: "ANTENA CUELLO",
            project: "ANTENA CUELLO",
            subtitle: "Antena · cuello",
            detail: "Variante ANTENA del paquete CUELLO.",
            group: "loadout",
            badge: "ANTENA",
            file: "antena-cuello.APPLEX",
            size: 48212,
            sha256: "28f892758ef3f6d5464705b14f7f4b5ede908146fa214bfa712e7176a1f2432d",
            packageID: "BE45AA8B-FA37-4568-85C9-80271F12E81D",
            target: "Free Fire MAX",
            bundle: "com.dts.freefiremax",
            version: "2026-12-29T06:00:00.000Z",
            order: 6
        ),
        AimPatch(
            id: "antena-drag",
            name: "ANTENA DRAG",
            project: "ANTENA DRAG",
            subtitle: "Antena · arrastre",
            detail: "Variante ANTENA del paquete DRAG.",
            group: "loadout",
            badge: "ANTENA",
            file: "antena-drag.APPLEX",
            size: 48210,
            sha256: "29ab9ca86596de3597eda457712898e50b54feb6f2b18cf52af0a29619afaf8f",
            packageID: "314A816C-B25A-46DB-A41B-347CD9EF4DD2",
            target: "Free Fire MAX",
            bundle: "com.dts.freefiremax",
            version: "2026-12-29T06:00:00.000Z",
            order: 7
        ),
        AimPatch(
            id: "antena-pecho",
            name: "ANTENA PECHO",
            project: "ANTENA PECHO",
            subtitle: "Antena · pecho",
            detail: "Variante ANTENA del paquete PECHO.",
            group: "loadout",
            badge: "ANTENA",
            file: "antena-pecho.APPLEX",
            size: 48211,
            sha256: "bdce22a0b95cb699c2d7c057632b5267a787f32282c4875ab244aa4d335271fb",
            packageID: "BC416A65-9E4F-41E9-A8F4-50E31709FFE8",
            target: "Free Fire MAX",
            bundle: "com.dts.freefiremax",
            version: "2026-12-29T06:00:00.000Z",
            order: 8
        ),
        AimPatch(
            id: "pecho3105",
            name: "Pecho3105",
            project: "Aimbot Pecho",
            subtitle: "Variante 3105 · pecho",
            detail: "Versión 3105 del anclaje al pecho. Se conserva por compatibilidad.",
            group: "legacy",
            badge: "3105",
            file: "pecho3105.APPLEX",
            size: 47651,
            sha256: "33a41db1dfd1b025cbe22538280f00094dfc440f62d96ac1decd9b09875d3eb3",
            packageID: "68F2ACB2-2464-4CC3-ABFA-30D29077A81B",
            target: "Free Fire MAX",
            bundle: "com.dts.freefiremax",
            version: "2026-12-29T06:00:00.000Z",
            order: 9
        ),
        AimPatch(
            id: "cuello3105",
            name: "CUELLO3105",
            project: "Aimbot Pecho",
            subtitle: "Variante 3105 · cuello",
            detail: "Versión 3105 del anclaje al cuello. Se conserva por compatibilidad.",
            group: "legacy",
            badge: "3105",
            file: "cuello3105.APPLEX",
            size: 47651,
            sha256: "ae9904eefa47512bc6b5e231f7f2d11682bee566ff45556a72a66ab7886b4420",
            packageID: "0F13736C-D7A2-4E02-AC21-40DFC8463F89",
            target: "Free Fire MAX",
            bundle: "com.dts.freefiremax",
            version: "2026-12-29T06:00:00.000Z",
            order: 10
        ),
        AimPatch(
            id: "cuello-drag",
            name: "Cuello y Drag",
            project: "Drag con Cuello",
            subtitle: "Cuello + arrastre",
            detail: "Combina corrección al cuello con arrastre. El paquete mixto del catálogo.",
            group: "legacy",
            badge: "MIX",
            file: "cuello-drag.APPLEX",
            size: 48227,
            sha256: "40f52dbb277a5ce0ff1e872aef59012ab3c4ab207b54e5f2ab502da94e64b810",
            packageID: "730F4929-EAF2-47D8-8EC1-39210322E46F",
            target: "Free Fire MAX",
            bundle: "com.dts.freefiremax",
            version: "2026-12-29T06:00:00.000Z",
            order: 11
        ),
        AimPatch(
            id: "holo-blue",
            name: "HOLO BLUE",
            project: "Holo Blue MAX",
            subtitle: "Skin holográfica azul",
            detail: "Cristal azul sobre el arma con el núcleo magenta intacto. Shaders de Free Fire MAX.",
            group: "holo",
            badge: "HOLO",
            file: "holo-blue.APPLEX",
            size: 1638373,
            sha256: "12c965ce3a1cff4c306b006c29aabf513dbcac578089428638a0dd8b9ca3d249",
            packageID: "4D6E56CB-5D86-4783-879F-90EEA7B6C9A1",
            target: "Free Fire MAX",
            bundle: "com.dts.freefiremax",
            version: "2026-12-29T06:00:00.000Z",
            order: 12
        ),
    ]

    static let tutorials: [Tutorial] = [
        Tutorial(
            id: "sensibilidad",
            title: "Sensibilidad perfecta",
            subtitle: "Cabeza constante en cualquier rango",
            minutes: 6,
            level: "Esencial",
            points: [
                "General 92 · Punto rojo 96 · Mira 2x 88",
                "DPI bajo, giro con antebrazo, no con muñeca",
                "Prueba 10 minutos en Entrenamiento antes de ranked",
            ]
        ),
        Tutorial(
            id: "rush",
            title: "Rush táctico",
            subtitle: "Entrar primero y salir vivo",
            minutes: 8,
            level: "Intermedio",
            points: [
                "Entra por esquina, nunca por puerta directa",
                "Granada de humo tapando la línea del francotirador",
                "Salto + movimiento lateral mientras disparas",
            ]
        ),
        Tutorial(
            id: "personaje",
            title: "Habilidades de personaje",
            subtitle: "Combinación por rol",
            minutes: 5,
            level: "Intermedio",
            points: [
                "Soporte: curación pasiva y reducción de daño",
                "Atacante: velocidad de recarga al bajar enemigo",
                "No mezcles dos habilidades con el mismo enfriamiento",
            ]
        ),
        Tutorial(
            id: "gloo",
            title: "Muro de hielo",
            subtitle: "Cubrir, revivir, rotar",
            minutes: 4,
            level: "Avanzado",
            points: [
                "Coloca el muro en diagonal, nunca plano de frente",
                "Rompe un lado para crear una ventana de disparo",
                "Dos muros y rotas a la zona segura",
            ]
        ),
        Tutorial(
            id: "economia",
            title: "Economía de diamantes",
            subtitle: "Gastar sin arruinarte",
            minutes: 3,
            level: "Esencial",
            points: [
                "Guarda el pase hasta la semana 3 de temporada",
                "Nunca compres cajas sueltas, sí bundles de evento",
                "Recompensas diarias primero, luego ruleta",
            ]
        ),
        Tutorial(
            id: "audifonos",
            title: "Audio posicional",
            subtitle: "Escuchar antes de ver",
            minutes: 5,
            level: "Avanzado",
            points: [
                "Sube medios, baja graves, corta por debajo de 60 Hz",
                "Pisadas en madera suenan más agudas que en arena",
                "Desactiva música del juego en partida",
            ]
        ),
    ]

    static let news: [NewsItem] = [
        NewsItem(
            id: "drop-04",
            tag: "DROP 04",
            title: "APPLEX v2.0",
            body: "Nuevo motor de licencias firmado, verificación de integridad del binario y afinado de la cadencia de stats. El panel ahora responde en menos de un segundo.",
            date: "11 DIC 2026"
        ),
        NewsItem(
            id: "temporada",
            tag: "SERVICIO",
            title: "Rangos de temporada actualizados",
            body: "Emblemas de Bronce a Heroico renovados a 256 px con transparencia real. El cálculo de puntos ahora respeta el rango máximo de la temporada.",
            date: "07 DIC 2026"
        ),
        NewsItem(
            id: "seguridad",
            tag: "SEGURIDAD",
            title: "Firma Ed25519 en cada token",
            body: "Las licencias dejan de ser texto plano. Cada token va firmado y ligado al identificador de hardware del dispositivo.",
            date: "02 DIC 2026"
        ),
        NewsItem(
            id: "atajos",
            tag: "ATAJOS",
            title: "Instalación por Atajos",
            body: "Flujo oficial: descarga el perfil, acepta la instalación y abre APPLEX desde el icono. Sin perfiles de terceros.",
            date: "28 NOV 2026"
        ),
    ]

    /// Only the channel the owner actually runs. Everything else that used
    /// this name was made up.
    static let socials: [SocialLink] = [
        SocialLink(id: "discord", label: "Discord", handle: "discord.gg/mHpyqf2q", glyph: "bubble",
                   url: "https://discord.gg/mHpyqf2q"),
        SocialLink(id: "tiktok", label: "TikTok", handle: "@lfasst.xx", glyph: "music",
                   url: "https://www.tiktok.com/@lfasst.xx"),
    ]
}
