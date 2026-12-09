// ==========================================
// DICIONÁRIO DE PALAVRAS DA CÂMARA
// ==========================================
// O Google ML Kit devolve os nomes dos objetos em
// INGLÊS (por exemplo "Chair"). Este ficheiro "traduz"
// esses nomes para português e guarda a separação
// silábica e um emoji para cada palavra.
//
// Só aparecem na app os objetos que estão nesta lista.
// Assim garantimos que a criança só vê palavras
// simples e adequadas à idade.
//
// Para acrescentar uma palavra nova, basta copiar uma
// linha e mudar os valores. O nome em inglês tem de ser
// exatamente igual ao da lista oficial do ML Kit:
// https://developers.google.com/ml-kit/vision/image-labeling/label-map

class Palavra {
  /// A palavra em português, em maiúsculas (ex.: CADEIRA).
  final String nome;

  /// As sílabas, por ordem (ex.: ['CA', 'DEI', 'RA']).
  final List<String> silabas;

  /// Um emoji para a criança associar à palavra.
  final String emoji;

  const Palavra(this.nome, this.silabas, this.emoji);
}

/// Chave = nome em inglês devolvido pelo ML Kit.
/// Valor = a palavra em português.
const Map<String, Palavra> dicionarioPalavras = {
  // Casa e objetos do dia a dia
  'Chair': Palavra('CADEIRA', ['CA', 'DEI', 'RA'], '🪑'),
  'Couch': Palavra('SOFÁ', ['SO', 'FÁ'], '🛋️'),
  'Loveseat': Palavra('SOFÁ', ['SO', 'FÁ'], '🛋️'),
  'Cushion': Palavra('ALMOFADA', ['AL', 'MO', 'FA', 'DA'], '🛏️'),
  'Pillow': Palavra('ALMOFADA', ['AL', 'MO', 'FA', 'DA'], '🛏️'),
  'Curtain': Palavra('CORTINA', ['COR', 'TI', 'NA'], '🪟'),
  'Clock': Palavra('RELÓGIO', ['RE', 'LÓ', 'GIO'], '⏰'),
  'Computer': Palavra('COMPUTADOR', ['COM', 'PU', 'TA', 'DOR'], '💻'),
  'Television': Palavra('TELEVISÃO', ['TE', 'LE', 'VI', 'SÃO'], '📺'),
  'Mobile phone': Palavra('TELEMÓVEL', ['TE', 'LE', 'MÓ', 'VEL'], '📱'),
  'Cup': Palavra('CHÁVENA', ['CHÁ', 'VE', 'NA'], '☕'),
  'Cutlery': Palavra('TALHERES', ['TA', 'LHE', 'RES'], '🍴'),
  'Tableware': Palavra('LOIÇA', ['LOI', 'ÇA'], '🍽️'),
  'Drawer': Palavra('GAVETA', ['GA', 'VE', 'TA'], '🗄️'),
  'Shelf': Palavra('PRATELEIRA', ['PRA', 'TE', 'LEI', 'RA'], '📚'),
  'Flowerpot': Palavra('VASO', ['VA', 'SO'], '🪴'),
  'Paper': Palavra('PAPEL', ['PA', 'PEL'], '📄'),
  'Newspaper': Palavra('JORNAL', ['JOR', 'NAL'], '📰'),
  'Umbrella': Palavra('GUARDA-CHUVA', ['GUAR', 'DA', 'CHU', 'VA'], '☂️'),
  'Glasses': Palavra('ÓCULOS', ['Ó', 'CU', 'LOS'], '👓'),
  'Sunglasses': Palavra('ÓCULOS', ['Ó', 'CU', 'LOS'], '🕶️'),
  'Money': Palavra('DINHEIRO', ['DI', 'NHEI', 'RO'], '💶'),
  'Piano': Palavra('PIANO', ['PI', 'A', 'NO'], '🎹'),
  'Balloon': Palavra('BALÃO', ['BA', 'LÃO'], '🎈'),
  'Wall': Palavra('PAREDE', ['PA', 'RE', 'DE'], '🧱'),

  // Brinquedos
  'Toy': Palavra('BRINQUEDO', ['BRIN', 'QUE', 'DO'], '🧸'),
  'Stuffed toy': Palavra('PELUCHE', ['PE', 'LU', 'CHE'], '🧸'),
  'Plush': Palavra('PELUCHE', ['PE', 'LU', 'CHE'], '🧸'),
  'Lego': Palavra('LEGO', ['LE', 'GO'], '🧱'),
  'Swing': Palavra('BALOIÇO', ['BA', 'LOI', 'ÇO'], '🛝'),

  // Roupa e acessórios
  'Shoe': Palavra('SAPATO', ['SA', 'PA', 'TO'], '👞'),
  'Sneakers': Palavra('TÉNIS', ['TÉ', 'NIS'], '👟'),
  'Dress': Palavra('VESTIDO', ['VES', 'TI', 'DO'], '👗'),
  'Jacket': Palavra('CASACO', ['CA', 'SA', 'CO'], '🧥'),
  'Jeans': Palavra('CALÇAS', ['CAL', 'ÇAS'], '👖'),
  'Hat': Palavra('CHAPÉU', ['CHA', 'PÉU'], '👒'),
  'Cap': Palavra('BONÉ', ['BO', 'NÉ'], '🧢'),
  'Scarf': Palavra('CACHECOL', ['CA', 'CHE', 'COL'], '🧣'),
  'Tie': Palavra('GRAVATA', ['GRA', 'VA', 'TA'], '👔'),
  'Helmet': Palavra('CAPACETE', ['CA', 'PA', 'CE', 'TE'], '⛑️'),
  'Necklace': Palavra('COLAR', ['CO', 'LAR'], '📿'),
  'Bracelet': Palavra('PULSEIRA', ['PUL', 'SEI', 'RA'], '📿'),
  'Ring': Palavra('ANEL', ['A', 'NEL'], '💍'),
  'Bag': Palavra('MALA', ['MA', 'LA'], '👜'),
  'Handbag': Palavra('MALA', ['MA', 'LA'], '👜'),

  // Comida
  'Food': Palavra('COMIDA', ['CO', 'MI', 'DA'], '🍽️'),
  'Fruit': Palavra('FRUTA', ['FRU', 'TA'], '🍎'),
  'Vegetable': Palavra('LEGUME', ['LE', 'GU', 'ME'], '🥕'),
  'Bread': Palavra('PÃO', ['PÃO'], '🍞'),
  'Cake': Palavra('BOLO', ['BO', 'LO'], '🎂'),
  'Cookie': Palavra('BOLACHA', ['BO', 'LA', 'CHA'], '🍪'),
  'Pizza': Palavra('PIZA', ['PI', 'ZA'], '🍕'),
  'Juice': Palavra('SUMO', ['SU', 'MO'], '🧃'),
  'Coffee': Palavra('CAFÉ', ['CA', 'FÉ'], '☕'),

  // Animais
  'Dog': Palavra('CÃO', ['CÃO'], '🐶'),
  'Cat': Palavra('GATO', ['GA', 'TO'], '🐱'),
  'Bird': Palavra('PÁSSARO', ['PÁS', 'SA', 'RO'], '🐦'),
  'Horse': Palavra('CAVALO', ['CA', 'VA', 'LO'], '🐴'),
  'Bear': Palavra('URSO', ['UR', 'SO'], '🐻'),
  'Duck': Palavra('PATO', ['PA', 'TO'], '🦆'),
  'Cattle': Palavra('VACA', ['VA', 'CA'], '🐄'),
  'Penguin': Palavra('PINGUIM', ['PIN', 'GUIM'], '🐧'),
  'Turtle': Palavra('TARTARUGA', ['TAR', 'TA', 'RU', 'GA'], '🐢'),
  'Crocodile': Palavra('CROCODILO', ['CRO', 'CO', 'DI', 'LO'], '🐊'),
  'Butterfly': Palavra('BORBOLETA', ['BOR', 'BO', 'LE', 'TA'], '🦋'),
  'Insect': Palavra('INSETO', ['IN', 'SE', 'TO'], '🐞'),
  'Seal': Palavra('FOCA', ['FO', 'CA'], '🦭'),
  'Dinosaur': Palavra('DINOSSAURO', ['DI', 'NOS', 'SAU', 'RO'], '🦕'),
  'Shell': Palavra('CONCHA', ['CON', 'CHA'], '🐚'),

  // Natureza
  'Flower': Palavra('FLOR', ['FLOR'], '🌸'),
  'Petal': Palavra('PÉTALA', ['PÉ', 'TA', 'LA'], '🌸'),
  'Plant': Palavra('PLANTA', ['PLAN', 'TA'], '🌿'),
  'Garden': Palavra('JARDIM', ['JAR', 'DIM'], '🌷'),
  'Forest': Palavra('FLORESTA', ['FLO', 'RES', 'TA'], '🌳'),
  'Rock': Palavra('PEDRA', ['PE', 'DRA'], '🪨'),
  'Sand': Palavra('AREIA', ['A', 'REI', 'A'], '🏖️'),
  'Beach': Palavra('PRAIA', ['PRAI', 'A'], '🏖️'),
  'Mountain': Palavra('MONTANHA', ['MON', 'TA', 'NHA'], '⛰️'),
  'Lake': Palavra('LAGO', ['LA', 'GO'], '🏞️'),
  'Rainbow': Palavra('ARCO-ÍRIS', ['AR', 'CO', 'Í', 'RIS'], '🌈'),
  'Moon': Palavra('LUA', ['LU', 'A'], '🌙'),
  'Star': Palavra('ESTRELA', ['ES', 'TRE', 'LA'], '⭐'),
  'Sky': Palavra('CÉU', ['CÉU'], '☁️'),
  'Fire': Palavra('FOGO', ['FO', 'GO'], '🔥'),
  'Ice': Palavra('GELO', ['GE', 'LO'], '🧊'),

  // Transportes
  'Car': Palavra('CARRO', ['CAR', 'RO'], '🚗'),
  'Bus': Palavra('AUTOCARRO', ['AU', 'TO', 'CAR', 'RO'], '🚌'),
  'Bicycle': Palavra('BICICLETA', ['BI', 'CI', 'CLE', 'TA'], '🚲'),
  'Motorcycle': Palavra('MOTA', ['MO', 'TA'], '🏍️'),
  'Train': Palavra('COMBOIO', ['COM', 'BOI', 'O'], '🚂'),
  'Airplane': Palavra('AVIÃO', ['A', 'VI', 'ÃO'], '✈️'),
  'Aircraft': Palavra('AVIÃO', ['A', 'VI', 'ÃO'], '✈️'),
  'Airliner': Palavra('AVIÃO', ['A', 'VI', 'ÃO'], '✈️'),
  'Helicopter': Palavra('HELICÓPTERO', ['HE', 'LI', 'CÓP', 'TE', 'RO'], '🚁'),
  'Boat': Palavra('BARCO', ['BAR', 'CO'], '⛵'),
  'Tractor': Palavra('TRATOR', ['TRA', 'TOR'], '🚜'),
  'Rocket': Palavra('FOGUETÃO', ['FO', 'GUE', 'TÃO'], '🚀'),
  'Wheel': Palavra('RODA', ['RO', 'DA'], '🛞'),

  // Corpo e pessoas
  'Hand': Palavra('MÃO', ['MÃO'], '✋'),
  'Foot': Palavra('PÉ', ['PÉ'], '🦶'),
  'Ear': Palavra('ORELHA', ['O', 'RE', 'LHA'], '👂'),
  'Mouth': Palavra('BOCA', ['BO', 'CA'], '👄'),
  'Hair': Palavra('CABELO', ['CA', 'BE', 'LO'], '💇'),
  'Smile': Palavra('SORRISO', ['SOR', 'RI', 'SO'], '😊'),
  'Baby': Palavra('BEBÉ', ['BE', 'BÉ'], '👶'),

  // Lugares e outros
  'Castle': Palavra('CASTELO', ['CAS', 'TE', 'LO'], '🏰'),
  'Bridge': Palavra('PONTE', ['PON', 'TE'], '🌉'),
  'Lighthouse': Palavra('FAROL', ['FA', 'ROL'], '🗼'),
  'Pool': Palavra('PISCINA', ['PIS', 'CI', 'NA'], '🏊'),
  'Kitchen': Palavra('COZINHA', ['CO', 'ZI', 'NHA'], '🍳'),
  'Bedroom': Palavra('QUARTO', ['QUAR', 'TO'], '🛏️'),
  'Flag': Palavra('BANDEIRA', ['BAN', 'DEI', 'RA'], '🚩'),
  'Heart': Palavra('CORAÇÃO', ['CO', 'RA', 'ÇÃO'], '❤️'),
  'Bench': Palavra('BANCO', ['BAN', 'CO'], '🪑'),
  'Stairs': Palavra('ESCADAS', ['ES', 'CA', 'DAS'], '🪜'),
  'Soccer': Palavra('FUTEBOL', ['FU', 'TE', 'BOL'], '⚽'),
};
