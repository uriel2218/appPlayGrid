//
//  GameRepository.swift
//  PlayGrid
//

import Foundation

protocol GameRepository {
    func fetchGames(completion: @escaping ([Game]) -> Void)
}

/// Datos de ejemplo mientras no exista un endpoint de juegos.
/// Para usar datos reales, crea otra clase que implemente `GameRepository`
/// (por ejemplo con `APIClient`) y cámbiala en `AppDIContainer`.
final class MockGameRepository: GameRepository {
    func fetchGames(completion: @escaping ([Game]) -> Void) {
        completion(Self.games)
    }

    private static let games: [Game] = [
        Game(id: "neon-drift", title: "Neon Drift", platform: .playStation, genre: .racing,
             price: 1299, discountPercent: 30, rating: 4.7, symbolName: "car.side.fill", isFeatured: true,
             summary: "Carreras callejeras a toda velocidad en una ciudad iluminada por neones. Personaliza tu auto, compite en línea contra otros jugadores y domina más de 40 pistas nocturnas."),
        Game(id: "cronicas-eldra", title: "Crónicas de Eldra", platform: .pc, genre: .rpg,
             price: 1499, discountPercent: nil, rating: 4.9, symbolName: "wand.and.stars", isFeatured: true,
             summary: "Un mundo abierto de fantasía con más de 100 horas de historia. Forma tu grupo de héroes, aprende magia antigua y decide el destino de los cinco reinos."),
        Game(id: "goal-masters-26", title: "Goal Masters 26", platform: .xbox, genre: .sports,
             price: 1199, discountPercent: 20, rating: 4.3, symbolName: "soccerball", isFeatured: true,
             summary: "El fútbol más realista de la temporada. Arma tu club, juega torneos en línea y vive la emoción de cada partido con comentarios en español."),
        Game(id: "iron-squad", title: "Iron Squad", platform: .playStation, genre: .action,
             price: 999, discountPercent: nil, rating: 4.5, symbolName: "shield.lefthalf.filled", isFeatured: false,
             summary: "Acción táctica en equipo. Coordina a tu escuadrón, elige entre 12 especialistas y completa misiones cooperativas con hasta cuatro amigos."),
        Game(id: "isla-perdida", title: "Isla Perdida", platform: .nintendoSwitch, genre: .adventure,
             price: 899, discountPercent: 15, rating: 4.6, symbolName: "map.fill", isFeatured: false,
             summary: "Naufragaste en una isla llena de secretos. Explora cuevas, resuelve acertijos y construye tu refugio mientras descubres qué pasó con la tripulación."),
        Game(id: "imperio-cobalto", title: "Imperio Cobalto", platform: .pc, genre: .strategy,
             price: 749, discountPercent: nil, rating: 4.2, symbolName: "crown.fill", isFeatured: false,
             summary: "Estrategia por turnos en la que guías a una civilización desde su fundación. Comercia, negocia alianzas y expande tu imperio por tierra y mar."),
        Game(id: "hoop-street", title: "Hoop Street", platform: .xbox, genre: .sports,
             price: 699, discountPercent: 40, rating: 4.0, symbolName: "basketball.fill", isFeatured: false,
             summary: "Básquetbol callejero 3 contra 3 con jugadas espectaculares. Crea tu jugador, gana reputación en las canchas de la ciudad y desbloquea estilos únicos."),
        Game(id: "sombra-carmesi", title: "Sombra Carmesí", platform: .playStation, genre: .action,
             price: 1399, discountPercent: nil, rating: 4.8, symbolName: "bolt.fill", isFeatured: false,
             summary: "Combates rápidos y precisos en un mundo oscuro. Domina tres estilos de pelea, enfrenta jefes legendarios y descubre la verdad detrás de la sombra."),
        Game(id: "kart-galaxy", title: "Kart Galaxy", platform: .nintendoSwitch, genre: .racing,
             price: 1099, discountPercent: nil, rating: 4.4, symbolName: "flag.checkered", isFeatured: false,
             summary: "Carreras de karts por pistas espaciales con objetos locos. Ideal para jugar en familia, en pantalla dividida o en línea con hasta 12 jugadores."),
        Game(id: "ruinas-aztlan", title: "Ruinas de Aztlán", platform: .pc, genre: .adventure,
             price: 599, discountPercent: 25, rating: 4.1, symbolName: "mountain.2.fill", isFeatured: false,
             summary: "Una arqueóloga busca la ciudad perdida de Aztlán. Explora templos, descifra códices y escapa de trampas en esta aventura inspirada en Mesoamérica.")
    ]
}
