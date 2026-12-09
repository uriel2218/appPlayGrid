const SEED_GAMES = [
  {
    id: 'neon-drift',
    title: 'Neon Drift',
    platform: 'PS5',
    genre: 'Carreras',
    price: 1299,
    discount_percent: 30,
    rating: 4.7,
    symbol_name: 'car.side.fill',
    is_featured: true,
    summary:
      'Carreras callejeras a toda velocidad en una ciudad iluminada por neones. Personaliza tu auto, compite en línea contra otros jugadores y domina más de 40 pistas nocturnas.'
  },
  {
    id: 'cronicas-eldra',
    title: 'Crónicas de Eldra',
    platform: 'PC',
    genre: 'RPG',
    price: 1499,
    discount_percent: null,
    rating: 4.9,
    symbol_name: 'wand.and.stars',
    is_featured: true,
    summary:
      'Un mundo abierto de fantasía con más de 100 horas de historia. Forma tu grupo de héroes, aprende magia antigua y decide el destino de los cinco reinos.'
  },
  {
    id: 'goal-masters-26',
    title: 'Goal Masters 26',
    platform: 'Xbox',
    genre: 'Deportes',
    price: 1199,
    discount_percent: 20,
    rating: 4.3,
    symbol_name: 'soccerball',
    is_featured: true,
    summary:
      'El fútbol más realista de la temporada. Arma tu club, juega torneos en línea y vive la emoción de cada partido con comentarios en español.'
  },
  {
    id: 'iron-squad',
    title: 'Iron Squad',
    platform: 'PS5',
    genre: 'Acción',
    price: 999,
    discount_percent: null,
    rating: 4.5,
    symbol_name: 'shield.lefthalf.filled',
    is_featured: false,
    summary:
      'Acción táctica en equipo. Coordina a tu escuadrón, elige entre 12 especialistas y completa misiones cooperativas con hasta cuatro amigos.'
  },
  {
    id: 'isla-perdida',
    title: 'Isla Perdida',
    platform: 'Switch',
    genre: 'Aventura',
    price: 899,
    discount_percent: 15,
    rating: 4.6,
    symbol_name: 'map.fill',
    is_featured: false,
    summary:
      'Naufragaste en una isla llena de secretos. Explora cuevas, resuelve acertijos y construye tu refugio mientras descubres qué pasó con la tripulación.'
  },
  {
    id: 'imperio-cobalto',
    title: 'Imperio Cobalto',
    platform: 'PC',
    genre: 'Estrategia',
    price: 749,
    discount_percent: null,
    rating: 4.2,
    symbol_name: 'crown.fill',
    is_featured: false,
    summary:
      'Estrategia por turnos en la que guías a una civilización desde su fundación. Comercia, negocia alianzas y expande tu imperio por tierra y mar.'
  },
  {
    id: 'hoop-street',
    title: 'Hoop Street',
    platform: 'Xbox',
    genre: 'Deportes',
    price: 699,
    discount_percent: 40,
    rating: 4.0,
    symbol_name: 'basketball.fill',
    is_featured: false,
    summary:
      'Básquetbol callejero 3 contra 3 con jugadas espectaculares. Crea tu jugador, gana reputación en las canchas de la ciudad y desbloquea estilos únicos.'
  },
  {
    id: 'sombra-carmesi',
    title: 'Sombra Carmesí',
    platform: 'PS5',
    genre: 'Acción',
    price: 1399,
    discount_percent: null,
    rating: 4.8,
    symbol_name: 'bolt.fill',
    is_featured: false,
    summary:
      'Combates rápidos y precisos en un mundo oscuro. Domina tres estilos de pelea, enfrenta jefes legendarios y descubre la verdad detrás de la sombra.'
  },
  {
    id: 'kart-galaxy',
    title: 'Kart Galaxy',
    platform: 'Switch',
    genre: 'Carreras',
    price: 1099,
    discount_percent: null,
    rating: 4.4,
    symbol_name: 'flag.checkered',
    is_featured: false,
    summary:
      'Carreras de karts por pistas espaciales con objetos locos. Ideal para jugar en familia, en pantalla dividida o en línea con hasta 12 jugadores.'
  },
  {
    id: 'ruinas-aztlan',
    title: 'Ruinas de Aztlán',
    platform: 'PC',
    genre: 'Aventura',
    price: 599,
    discount_percent: 25,
    rating: 4.1,
    symbol_name: 'mountain.2.fill',
    is_featured: false,
    summary:
      'Una arqueóloga busca la ciudad perdida de Aztlán. Explora templos, descifra códices y escapa de trampas en esta aventura inspirada en Mesoamérica.'
  }
];

module.exports = { SEED_GAMES };
