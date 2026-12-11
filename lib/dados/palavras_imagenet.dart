import 'palavras.dart';

// ==========================================
// DICIONÁRIO DO MODELO EFFICIENTNET (ImageNet)
// ==========================================
// O modelo EfficientNet-Lite4 foi treinado com a base
// de imagens "ImageNet" e conhece 1000 categorias, em
// inglês (ex.: "folding chair", "coffee mug", "banana").
//
// Muitas categorias são muito específicas (há 118 raças
// de cães!). Por isso juntamos várias categorias numa
// só palavra simples: "folding chair" e "rocking chair"
// passam ambas a ser CADEIRA.
//
// Só aparecem na app as categorias desta lista.
//
// COMO ESTÁ ORGANIZADO:
//   1. Primeiro há "atalhos" (const _cao, const _gato, ...) para
//      palavras que se repetem muitas vezes. Assim, se quiseres
//      mudar o emoji do CÃO, mudas só numa linha e muda para
//      todas as raças de cães.
//      (O "_" no início do nome quer dizer que o atalho só
//      é usado dentro deste ficheiro.)
//   2. Depois vem o dicionário "dicionarioImageNet":
//      'nome em inglês': palavra em português,
//
// PARA MUDAR UMA PALAVRA, AS SÍLABAS OU O EMOJI:
//   Palavra('CADEIRA', ['CA', 'DEI', 'RA'], '🪑')
//            ^nome      ^sílabas por ordem   ^emoji
//
// PARA ACRESCENTAR UMA CATEGORIA:
//   Copia uma linha do dicionário e muda o nome em inglês.
//   O nome tem de ser IGUAL ao do ficheiro de etiquetas do
//   modelo (assets/models/, ficheiro de "labels"), letra a letra.
//
// O tipo "Palavra" está definido em lib/dados/palavras.dart.

// ---- Palavras usadas várias vezes ----
const _cao = Palavra('CÃO', ['CÃO'], '🐶');
const _gato = Palavra('GATO', ['GA', 'TO'], '🐱');
const _passaro = Palavra('PÁSSARO', ['PÁS', 'SA', 'RO'], '🐦');
const _peixe = Palavra('PEIXE', ['PEI', 'XE'], '🐠');
const _tubarao = Palavra('TUBARÃO', ['TU', 'BA', 'RÃO'], '🦈');
const _sapo = Palavra('SAPO', ['SA', 'PO'], '🐸');
const _tartaruga = Palavra('TARTARUGA', ['TAR', 'TA', 'RU', 'GA'], '🐢');
const _lagarto = Palavra('LAGARTO', ['LA', 'GAR', 'TO'], '🦎');
const _crocodilo = Palavra('CROCODILO', ['CRO', 'CO', 'DI', 'LO'], '🐊');
const _cobra = Palavra('COBRA', ['CO', 'BRA'], '🐍');
const _aranha = Palavra('ARANHA', ['A', 'RA', 'NHA'], '🕷️');
const _papagaio = Palavra('PAPAGAIO', ['PA', 'PA', 'GAI', 'O'], '🦜');
const _pato = Palavra('PATO', ['PA', 'TO'], '🦆');
const _caranguejo = Palavra('CARANGUEJO', ['CA', 'RAN', 'GUE', 'JO'], '🦀');
const _lagosta = Palavra('LAGOSTA', ['LA', 'GOS', 'TA'], '🦞');
const _baleia = Palavra('BALEIA', ['BA', 'LEI', 'A'], '🐋');
const _lobo = Palavra('LOBO', ['LO', 'BO'], '🐺');
const _raposa = Palavra('RAPOSA', ['RA', 'PO', 'SA'], '🦊');
const _leopardo = Palavra('LEOPARDO', ['LE', 'O', 'PAR', 'DO'], '🐆');
const _urso = Palavra('URSO', ['UR', 'SO'], '🐻');
const _inseto = Palavra('INSETO', ['IN', 'SE', 'TO'], '🐞');
const _grilo = Palavra('GRILO', ['GRI', 'LO'], '🦗');
const _borboleta = Palavra('BORBOLETA', ['BOR', 'BO', 'LE', 'TA'], '🦋');
const _coelho = Palavra('COELHO', ['CO', 'E', 'LHO'], '🐰');
const _porco = Palavra('PORCO', ['POR', 'CO'], '🐷');
const _boi = Palavra('BOI', ['BOI'], '🐂');
const _cabra = Palavra('CABRA', ['CA', 'BRA'], '🐐');
const _macaco = Palavra('MACACO', ['MA', 'CA', 'CO'], '🐒');
const _elefante = Palavra('ELEFANTE', ['E', 'LE', 'FAN', 'TE'], '🐘');
const _cogumelo = Palavra('COGUMELO', ['CO', 'GU', 'ME', 'LO'], '🍄');

const _relogio = Palavra('RELÓGIO', ['RE', 'LÓ', 'GIO'], '⏰');
const _caneta = Palavra('CANETA', ['CA', 'NE', 'TA'], '🖊️');
const _bola = Palavra('BOLA', ['BO', 'LA'], '⚽');
const _berco = Palavra('BERÇO', ['BER', 'ÇO'], '👶');
const _banheira = Palavra('BANHEIRA', ['BA', 'NHEI', 'RA'], '🛁');
const _garrafa = Palavra('GARRAFA', ['GAR', 'RA', 'FA'], '🍾');
const _copo = Palavra('COPO', ['CO', 'PO'], '🥛');
const _comboio = Palavra('COMBOIO', ['COM', 'BOI', 'O'], '🚂');
const _camisola = Palavra('CAMISOLA', ['CA', 'MI', 'SO', 'LA'], '👕');
const _caneca = Palavra('CANECA', ['CA', 'NE', 'CA'], '☕');
const _bule = Palavra('BULE', ['BU', 'LE'], '🫖');
const _teclado = Palavra('TECLADO', ['TE', 'CLA', 'DO'], '⌨️');
const _carro = Palavra('CARRO', ['CAR', 'RO'], '🚗');
const _chapeu = Palavra('CHAPÉU', ['CHA', 'PÉU'], '👒');
const _capacete = Palavra('CAPACETE', ['CA', 'PA', 'CE', 'TE'], '⛑️');
const _computador = Palavra('COMPUTADOR', ['COM', 'PU', 'TA', 'DOR'], '💻');
const _ecra = Palavra('ECRÃ', ['E', 'CRÃ'], '🖥️');
const _cadeira = Palavra('CADEIRA', ['CA', 'DEI', 'RA'], '🪑');
const _frigideira = Palavra('FRIGIDEIRA', ['FRI', 'GI', 'DEI', 'RA'], '🍳');
const _casaco = Palavra('CASACO', ['CA', 'SA', 'CO'], '🧥');
const _camiao = Palavra('CAMIÃO', ['CA', 'MI', 'ÃO'], '🚚');
const _piano = Palavra('PIANO', ['PI', 'A', 'NO'], '🎹');
const _cesto = Palavra('CESTO', ['CES', 'TO'], '🧺');
const _comando = Palavra('COMANDO', ['CO', 'MAN', 'DO'], '🎮');
const _candeeiro = Palavra('CANDEEIRO', ['CAN', 'DE', 'EI', 'RO'], '💡');
const _tigela = Palavra('TIGELA', ['TI', 'GE', 'LA'], '🥣');
const _mota = Palavra('MOTA', ['MO', 'TA'], '🛵');
const _bicicleta = Palavra('BICICLETA', ['BI', 'CI', 'CLE', 'TA'], '🚲');
const _cadeado = Palavra('CADEADO', ['CA', 'DE', 'A', 'DO'], '🔒');
const _papel = Palavra('PAPEL', ['PA', 'PEL'], '🧻');
const _carteira = Palavra('CARTEIRA', ['CAR', 'TEI', 'RA'], '👛');
const _camara = Palavra('CÂMARA', ['CÂ', 'MA', 'RA'], '📷');
const _sapato = Palavra('SAPATO', ['SA', 'PA', 'TO'], '👞');
const _autocarro = Palavra('AUTOCARRO', ['AU', 'TO', 'CAR', 'RO'], '🚌');
const _oculos = Palavra('ÓCULOS', ['Ó', 'CU', 'LOS'], '🕶️');
const _livro = Palavra('LIVRO', ['LI', 'VRO'], '📖');
const _gelado = Palavra('GELADO', ['GE', 'LA', 'DO'], '🍦');
const _pao = Palavra('PÃO', ['PÃO'], '🍞');
const _praia = Palavra('PRAIA', ['PRAI', 'A'], '🏖️');
const _flor = Palavra('FLOR', ['FLOR'], '🌼');
const _caixa = Palavra('CAIXA', ['CAI', 'XA'], '📦');
const _violino = Palavra('VIOLINO', ['VI', 'O', 'LI', 'NO'], '🎻');
const _aviao = Palavra('AVIÃO', ['A', 'VI', 'ÃO'], '✈️');
const _guitarra = Palavra('GUITARRA', ['GUI', 'TAR', 'RA'], '🎸');
const _gravata = Palavra('GRAVATA', ['GRA', 'VA', 'TA'], '👔');

/// Traduz o resultado do modelo (índice + nome em inglês)
/// para uma palavra em português, ou null se não a usamos.
Palavra? palavraImageNet(int indice, String nome) {
  // As categorias 151 a 268 são todas raças de cães.
  if (indice >= 151 && indice <= 268) return _cao;
  // As categorias 281 a 285 são gatos domésticos.
  if (indice >= 281 && indice <= 285) return _gato;
  return dicionarioImageNet[nome];
}

// ---- O dicionário a sério ----
// Chave (à esquerda) = categoria em inglês que o modelo devolve.
// Valor (à direita)  = a palavra em português que a criança vê.
const Map<String, Palavra> dicionarioImageNet = {
  // ---------------- ANIMAIS ----------------
  'tench': _peixe,
  'goldfish': _peixe,
  'anemone fish': _peixe,
  'rock beauty': _peixe,
  'puffer': _peixe,
  'lionfish': _peixe,
  'great white shark': _tubarao,
  'tiger shark': _tubarao,
  'hammerhead': _tubarao,
  'cock': Palavra('GALO', ['GA', 'LO'], '🐓'),
  'hen': Palavra('GALINHA', ['GA', 'LI', 'NHA'], '🐔'),
  'ostrich': Palavra('AVESTRUZ', ['A', 'VES', 'TRUZ'], '🪶'),
  'brambling': _passaro,
  'goldfinch': _passaro,
  'house finch': _passaro,
  'junco': _passaro,
  'indigo bunting': _passaro,
  'robin': _passaro,
  'bulbul': _passaro,
  'jay': _passaro,
  'magpie': _passaro,
  'chickadee': _passaro,
  'bald eagle': Palavra('ÁGUIA', ['Á', 'GUI', 'A'], '🦅'),
  'great grey owl': Palavra('CORUJA', ['CO', 'RU', 'JA'], '🦉'),
  'bullfrog': _sapo,
  'tree frog': _sapo,
  'tailed frog': _sapo,
  'loggerhead': _tartaruga,
  'leatherback turtle': _tartaruga,
  'mud turtle': _tartaruga,
  'terrapin': _tartaruga,
  'box turtle': _tartaruga,
  'banded gecko': _lagarto,
  'common iguana': _lagarto,
  'American chameleon': _lagarto,
  'African chameleon': _lagarto,
  'green lizard': _lagarto,
  'agama': _lagarto,
  'African crocodile': _crocodilo,
  'American alligator': _crocodilo,
  'triceratops': Palavra('DINOSSAURO', ['DI', 'NOS', 'SAU', 'RO'], '🦕'),
  'thunder snake': _cobra,
  'ringneck snake': _cobra,
  'hognose snake': _cobra,
  'green snake': _cobra,
  'king snake': _cobra,
  'garter snake': _cobra,
  'water snake': _cobra,
  'vine snake': _cobra,
  'boa constrictor': _cobra,
  'rock python': _cobra,
  'Indian cobra': _cobra,
  'green mamba': _cobra,
  'black and gold garden spider': _aranha,
  'barn spider': _aranha,
  'garden spider': _aranha,
  'black widow': _aranha,
  'tarantula': _aranha,
  'wolf spider': _aranha,
  'peacock': Palavra('PAVÃO', ['PA', 'VÃO'], '🦚'),
  'African grey': _papagaio,
  'macaw': _papagaio,
  'sulphur-crested cockatoo': _papagaio,
  'lorikeet': _papagaio,
  'toucan': Palavra('TUCANO', ['TU', 'CA', 'NO'], '🐦'),
  'drake': _pato,
  'red-breasted merganser': _pato,
  'goose': Palavra('GANSO', ['GAN', 'SO'], '🪿'),
  'black swan': Palavra('CISNE', ['CIS', 'NE'], '🦢'),
  'koala': Palavra('COALA', ['CO', 'A', 'LA'], '🐨'),
  'jellyfish': Palavra('MEDUSA', ['ME', 'DU', 'SA'], '🪼'),
  'snail': Palavra('CARACOL', ['CA', 'RA', 'COL'], '🐌'),
  'Dungeness crab': _caranguejo,
  'rock crab': _caranguejo,
  'fiddler crab': _caranguejo,
  'king crab': _caranguejo,
  'hermit crab': _caranguejo,
  'American lobster': _lagosta,
  'spiny lobster': _lagosta,
  'flamingo': Palavra('FLAMINGO', ['FLA', 'MIN', 'GO'], '🦩'),
  'pelican': Palavra('PELICANO', ['PE', 'LI', 'CA', 'NO'], '🐦'),
  'king penguin': Palavra('PINGUIM', ['PIN', 'GUIM'], '🐧'),
  'grey whale': _baleia,
  'killer whale': _baleia,
  'sea lion': Palavra('FOCA', ['FO', 'CA'], '🦭'),
  'timber wolf': _lobo,
  'white wolf': _lobo,
  'red wolf': _lobo,
  'red fox': _raposa,
  'kit fox': _raposa,
  'Arctic fox': _raposa,
  'grey fox': _raposa,
  'lion': Palavra('LEÃO', ['LE', 'ÃO'], '🦁'),
  'tiger': Palavra('TIGRE', ['TI', 'GRE'], '🐯'),
  'leopard': _leopardo,
  'jaguar': _leopardo,
  'cheetah': Palavra('CHITA', ['CHI', 'TA'], '🐆'),
  'brown bear': _urso,
  'American black bear': _urso,
  'ice bear': _urso,
  'sloth bear': _urso,
  'ladybug': Palavra('JOANINHA', ['JO', 'A', 'NI', 'NHA'], '🐞'),
  'tiger beetle': _inseto,
  'ground beetle': _inseto,
  'leaf beetle': _inseto,
  'rhinoceros beetle': _inseto,
  'fly': Palavra('MOSCA', ['MOS', 'CA'], '🪰'),
  'bee': Palavra('ABELHA', ['A', 'BE', 'LHA'], '🐝'),
  'ant': Palavra('FORMIGA', ['FOR', 'MI', 'GA'], '🐜'),
  'grasshopper': _grilo,
  'cricket': _grilo,
  'dragonfly': Palavra('LIBÉLULA', ['LI', 'BÉ', 'LU', 'LA'], '🪽'),
  'admiral': _borboleta,
  'ringlet': _borboleta,
  'monarch': _borboleta,
  'cabbage butterfly': _borboleta,
  'sulphur butterfly': _borboleta,
  'lycaenid': _borboleta,
  'wood rabbit': _coelho,
  'hare': _coelho,
  'Angora': _coelho,
  'hamster': Palavra('HAMSTER', ['HAMS', 'TER'], '🐹'),
  'fox squirrel': Palavra('ESQUILO', ['ES', 'QUI', 'LO'], '🐿️'),
  'sorrel': Palavra('CAVALO', ['CA', 'VA', 'LO'], '🐴'),
  'zebra': Palavra('ZEBRA', ['ZE', 'BRA'], '🦓'),
  'hog': _porco,
  'wild boar': _porco,
  'hippopotamus': Palavra('HIPOPÓTAMO', ['HI', 'PO', 'PÓ', 'TA', 'MO'], '🦛'),
  'ox': _boi,
  'water buffalo': _boi,
  'bison': _boi,
  'ram': Palavra('CARNEIRO', ['CAR', 'NEI', 'RO'], '🐏'),
  'bighorn': _cabra,
  'ibex': _cabra,
  'Arabian camel': Palavra('CAMELO', ['CA', 'ME', 'LO'], '🐪'),
  'llama': Palavra('LAMA', ['LA', 'MA'], '🦙'),
  'otter': Palavra('LONTRA', ['LON', 'TRA'], '🦦'),
  'gorilla': Palavra('GORILA', ['GO', 'RI', 'LA'], '🦍'),
  'orangutan': _macaco,
  'chimpanzee': _macaco,
  'gibbon': _macaco,
  'baboon': _macaco,
  'macaque': _macaco,
  'capuchin': _macaco,
  'spider monkey': _macaco,
  'squirrel monkey': _macaco,
  'Indian elephant': _elefante,
  'African elephant': _elefante,
  'giant panda': Palavra('PANDA', ['PAN', 'DA'], '🐼'),

  // ---------------- OBJETOS ----------------
  'abacus': Palavra('ÁBACO', ['Á', 'BA', 'CO'], '🧮'),
  'accordion': Palavra('ACORDEÃO', ['A', 'COR', 'DE', 'ÃO'], '🪗'),
  'acoustic guitar': _guitarra,
  'electric guitar': _guitarra,
  'airliner': _aviao,
  'warplane': _aviao,
  'ambulance': Palavra('AMBULÂNCIA', ['AM', 'BU', 'LÂN', 'CIA'], '🚑'),
  'analog clock': _relogio,
  'wall clock': _relogio,
  'digital clock': _relogio,
  'digital watch': Palavra('RELÓGIO', ['RE', 'LÓ', 'GIO'], '⌚'),
  'apron': Palavra('AVENTAL', ['A', 'VEN', 'TAL'], '🧑‍🍳'),
  'backpack': Palavra('MOCHILA', ['MO', 'CHI', 'LA'], '🎒'),
  'balloon': Palavra('BALÃO', ['BA', 'LÃO'], '🎈'),
  'ballpoint': _caneta,
  'fountain pen': _caneta,
  'Band Aid': Palavra('PENSO', ['PEN', 'SO'], '🩹'),
  'baseball': _bola,
  'basketball': Palavra('BOLA', ['BO', 'LA'], '🏀'),
  'soccer ball': _bola,
  'tennis ball': Palavra('BOLA', ['BO', 'LA'], '🎾'),
  'volleyball': Palavra('BOLA', ['BO', 'LA'], '🏐'),
  'rugby ball': Palavra('BOLA', ['BO', 'LA'], '🏉'),
  'golf ball': _bola,
  'ping-pong ball': _bola,
  'bassinet': _berco,
  'cradle': _berco,
  'crib': _berco,
  'bath towel': Palavra('TOALHA', ['TO', 'A', 'LHA'], '🧺'),
  'bathtub': _banheira,
  'tub': _banheira,
  'beer bottle': _garrafa,
  'wine bottle': _garrafa,
  'pop bottle': _garrafa,
  'water bottle': _garrafa,
  'beer glass': _copo,
  'goblet': _copo,
  'bib': Palavra('BABETE', ['BA', 'BE', 'TE'], '👶'),
  'binoculars': Palavra('BINÓCULOS', ['BI', 'NÓ', 'CU', 'LOS'], '🔭'),
  'bookcase': Palavra('ESTANTE', ['ES', 'TAN', 'TE'], '📚'),
  'bow tie': Palavra('LAÇO', ['LA', 'ÇO'], '🎀'),
  'Windsor tie': _gravata,
  'broom': Palavra('VASSOURA', ['VAS', 'SOU', 'RA'], '🧹'),
  'bucket': Palavra('BALDE', ['BAL', 'DE'], '🪣'),
  'bullet train': _comboio,
  'electric locomotive': _comboio,
  'steam locomotive': _comboio,
  'passenger car': _comboio,
  'freight car': _comboio,
  'streetcar': Palavra('ELÉTRICO', ['E', 'LÉ', 'TRI', 'CO'], '🚋'),
  'cab': Palavra('TÁXI', ['TÁ', 'XI'], '🚕'),
  'candle': Palavra('VELA', ['VE', 'LA'], '🕯️'),
  'canoe': Palavra('CANOA', ['CA', 'NO', 'A'], '🛶'),
  'cardigan': _camisola,
  'sweatshirt': _camisola,
  'jersey': _camisola,
  'carousel': Palavra('CARROSSEL', ['CAR', 'ROS', 'SEL'], '🎠'),
  'car wheel': Palavra('RODA', ['RO', 'DA'], '🛞'),
  'castle': Palavra('CASTELO', ['CAS', 'TE', 'LO'], '🏰'),
  'cellular telephone': Palavra('TELEMÓVEL', ['TE', 'LE', 'MÓ', 'VEL'], '📱'),
  'chest': Palavra('BAÚ', ['BA', 'Ú'], '🧰'),
  'church': Palavra('IGREJA', ['I', 'GRE', 'JA'], '⛪'),
  'coffee mug': _caneca,
  'cup': Palavra('CHÁVENA', ['CHÁ', 'VE', 'NA'], '☕'),
  'coffeepot': _bule,
  'teapot': _bule,
  'computer keyboard': _teclado,
  'typewriter keyboard': _teclado,
  'space bar': _teclado,
  'convertible': _carro,
  'sports car': _carro,
  'beach wagon': _carro,
  'racer': _carro,
  'limousine': _carro,
  'Model T': _carro,
  'jeep': _carro,
  'minivan': _carro,
  'pickup': _carro,
  'cowboy hat': _chapeu,
  'sombrero': _chapeu,
  'cowboy boot': Palavra('BOTA', ['BO', 'TA'], '👢'),
  'crash helmet': _capacete,
  'football helmet': _capacete,
  'desk': Palavra('SECRETÁRIA', ['SE', 'CRE', 'TÁ', 'RIA'], '🗄️'),
  'desktop computer': _computador,
  'laptop': _computador,
  'notebook': _computador,
  'hand-held computer': _computador,
  'monitor': _ecra,
  'screen': _ecra,
  'dining table': Palavra('MESA', ['ME', 'SA'], '🍽️'),
  'drum': Palavra('TAMBOR', ['TAM', 'BOR'], '🥁'),
  'electric fan': Palavra('VENTOINHA', ['VEN', 'TO', 'I', 'NHA'], '🌀'),
  'envelope': Palavra('ENVELOPE', ['EN', 'VE', 'LO', 'PE'], '✉️'),
  'flute': Palavra('FLAUTA', ['FLAU', 'TA'], '🪈'),
  'folding chair': _cadeira,
  'rocking chair': _cadeira,
  'barber chair': _cadeira,
  'throne': _cadeira,
  'fountain': Palavra('FONTE', ['FON', 'TE'], '⛲'),
  'frying pan': _frigideira,
  'wok': _frigideira,
  'fur coat': _casaco,
  'trench coat': _casaco,
  'garbage truck': _camiao,
  'trailer truck': _camiao,
  'tow truck': _camiao,
  'moving van': _camiao,
  'gown': Palavra('VESTIDO', ['VES', 'TI', 'DO'], '👗'),
  'grand piano': _piano,
  'upright': _piano,
  'hammer': Palavra('MARTELO', ['MAR', 'TE', 'LO'], '🔨'),
  'hamper': _cesto,
  'shopping basket': _cesto,
  'harp': Palavra('HARPA', ['HAR', 'PA'], '🎶'),
  'hourglass': Palavra('AMPULHETA', ['AM', 'PU', 'LHE', 'TA'], '⏳'),
  'iron': Palavra('FERRO', ['FER', 'RO'], '👕'),
  "jack-o'-lantern": Palavra('ABÓBORA', ['A', 'BÓ', 'BO', 'RA'], '🎃'),
  'jean': Palavra('CALÇAS', ['CAL', 'ÇAS'], '👖'),
  'joystick': _comando,
  'remote control': _comando,
  'lampshade': _candeeiro,
  'table lamp': _candeeiro,
  'lipstick': Palavra('BATOM', ['BA', 'TOM'], '💄'),
  'loudspeaker': Palavra('COLUNA', ['CO', 'LU', 'NA'], '🔊'),
  'mask': Palavra('MÁSCARA', ['MÁS', 'CA', 'RA'], '🎭'),
  'microphone': Palavra('MICROFONE', ['MI', 'CRO', 'FO', 'NE'], '🎤'),
  'mitten': Palavra('LUVA', ['LU', 'VA'], '🧤'),
  'mixing bowl': _tigela,
  'soup bowl': _tigela,
  'moped': _mota,
  'motor scooter': _mota,
  'mountain bike': _bicicleta,
  'bicycle-built-for-two': _bicicleta,
  'mountain tent': Palavra('TENDA', ['TEN', 'DA'], '⛺'),
  'mouse': Palavra('RATO', ['RA', 'TO'], '🖱️'),
  'necklace': Palavra('COLAR', ['CO', 'LAR'], '📿'),
  'nipple': Palavra('BIBERÃO', ['BI', 'BE', 'RÃO'], '🍼'),
  'padlock': _cadeado,
  'combination lock': _cadeado,
  'paintbrush': Palavra('PINCEL', ['PIN', 'CEL'], '🖌️'),
  'pajama': Palavra('PIJAMA', ['PI', 'JA', 'MA'], '🛌'),
  'paper towel': _papel,
  'toilet tissue': _papel,
  'park bench': Palavra('BANCO', ['BAN', 'CO'], '🪑'),
  'pencil box': Palavra('ESTOJO', ['ES', 'TO', 'JO'], '✏️'),
  'perfume': Palavra('PERFUME', ['PER', 'FU', 'ME'], '🌸'),
  'piggy bank': Palavra('MEALHEIRO', ['ME', 'A', 'LHEI', 'RO'], '🐷'),
  'pillow': Palavra('ALMOFADA', ['AL', 'MO', 'FA', 'DA'], '🛏️'),
  'pitcher': Palavra('JARRO', ['JAR', 'RO'], '🫗'),
  'water jug': Palavra('JARRO', ['JAR', 'RO'], '🫗'),
  'plate': Palavra('PRATO', ['PRA', 'TO'], '🍽️'),
  'plastic bag': Palavra('SACO', ['SA', 'CO'], '🛍️'),
  'pot': Palavra('VASO', ['VA', 'SO'], '🪴'),
  'vase': Palavra('JARRA', ['JAR', 'RA'], '🏺'),
  'printer': Palavra('IMPRESSORA', ['IM', 'PRES', 'SO', 'RA'], '🖨️'),
  'purse': _carteira,
  'wallet': _carteira,
  'quilt': Palavra('EDREDÃO', ['E', 'DRE', 'DÃO'], '🛏️'),
  'racket': Palavra('RAQUETE', ['RA', 'QUE', 'TE'], '🎾'),
  'radio': Palavra('RÁDIO', ['RÁ', 'DIO'], '📻'),
  'refrigerator': Palavra('FRIGORÍFICO', ['FRI', 'GO', 'RÍ', 'FI', 'CO'], '🧊'),
  'reflex camera': _camara,
  'Polaroid camera': _camara,
  'rubber eraser': Palavra('BORRACHA', ['BOR', 'RA', 'CHA'], '✏️'),
  'rule': Palavra('RÉGUA', ['RÉ', 'GUA'], '📏'),
  'running shoe': Palavra('TÉNIS', ['TÉ', 'NIS'], '👟'),
  'Loafer': _sapato,
  'clog': _sapato,
  'sandal': Palavra('SANDÁLIA', ['SAN', 'DÁ', 'LIA'], '🩴'),
  'saltshaker': Palavra('SALEIRO', ['SA', 'LEI', 'RO'], '🧂'),
  'school bus': _autocarro,
  'minibus': _autocarro,
  'trolleybus': _autocarro,
  'shovel': Palavra('PÁ', ['PÁ'], '🪏'),
  'ski': Palavra('ESQUI', ['ES', 'QUI'], '🎿'),
  'sock': Palavra('MEIA', ['MEI', 'A'], '🧦'),
  'space shuttle': Palavra('FOGUETÃO', ['FO', 'GUE', 'TÃO'], '🚀'),
  'wooden spoon': Palavra('COLHER', ['CO', 'LHER'], '🥄'),
  'stove': Palavra('FOGÃO', ['FO', 'GÃO'], '🍳'),
  'studio couch': Palavra('SOFÁ', ['SO', 'FÁ'], '🛋️'),
  'submarine': Palavra('SUBMARINO', ['SUB', 'MA', 'RI', 'NO'], '🚢'),
  'suit': Palavra('FATO', ['FA', 'TO'], '🤵'),
  'sunglass': _oculos,
  'sunglasses': _oculos,
  'swing': Palavra('BALOIÇO', ['BA', 'LOI', 'ÇO'], '🛝'),
  'teddy': Palavra('URSINHO', ['UR', 'SI', 'NHO'], '🧸'),
  'television': Palavra('TELEVISÃO', ['TE', 'LE', 'VI', 'SÃO'], '📺'),
  'toaster': Palavra('TORRADEIRA', ['TOR', 'RA', 'DEI', 'RA'], '🍞'),
  'toilet seat': Palavra('SANITA', ['SA', 'NI', 'TA'], '🚽'),
  'tractor': Palavra('TRATOR', ['TRA', 'TOR'], '🚜'),
  'traffic light': Palavra('SEMÁFORO', ['SE', 'MÁ', 'FO', 'RO'], '🚦'),
  'tricycle': Palavra('TRICICLO', ['TRI', 'CI', 'CLO'], '🚲'),
  'umbrella': Palavra('GUARDA-CHUVA', ['GUAR', 'DA', 'CHU', 'VA'], '☂️'),
  'vacuum': Palavra('ASPIRADOR', ['AS', 'PI', 'RA', 'DOR'], '🧹'),
  'violin': _violino,
  'cello': _violino,
  'whistle': Palavra('APITO', ['A', 'PI', 'TO'], '📣'),
  'wig': Palavra('PERUCA', ['PE', 'RU', 'CA'], '💇'),
  'wardrobe': Palavra('ARMÁRIO', ['AR', 'MÁ', 'RIO'], '🚪'),
  'book jacket': _livro,
  'comic book': _livro,
  'street sign': Palavra('SINAL', ['SI', 'NAL'], '🪧'),
  'carton': _caixa,
  'crate': _caixa,
  'packet': _caixa,
  'spider web': Palavra('TEIA', ['TEI', 'A'], '🕸️'),
  'bubble': Palavra('BOLHA', ['BO', 'LHA'], '🫧'),

  // ---------------- COMIDA ----------------
  'ice cream': _gelado,
  'ice lolly': _gelado,
  'French loaf': _pao,
  'bagel': _pao,
  'cheeseburger': Palavra('HAMBÚRGUER', ['HAM', 'BÚR', 'GUER'], '🍔'),
  'mashed potato': Palavra('PURÉ', ['PU', 'RÉ'], '🥔'),
  'head cabbage': Palavra('COUVE', ['COU', 'VE'], '🥬'),
  'broccoli': Palavra('BRÓCOLOS', ['BRÓ', 'CO', 'LOS'], '🥦'),
  'cucumber': Palavra('PEPINO', ['PE', 'PI', 'NO'], '🥒'),
  'bell pepper': Palavra('PIMENTO', ['PI', 'MEN', 'TO'], '🫑'),
  'mushroom': _cogumelo,
  'agaric': _cogumelo,
  'bolete': _cogumelo,
  'Granny Smith': Palavra('MAÇÃ', ['MA', 'ÇÃ'], '🍏'),
  'strawberry': Palavra('MORANGO', ['MO', 'RAN', 'GO'], '🍓'),
  'orange': Palavra('LARANJA', ['LA', 'RAN', 'JA'], '🍊'),
  'lemon': Palavra('LIMÃO', ['LI', 'MÃO'], '🍋'),
  'pineapple': Palavra('ANANÁS', ['A', 'NA', 'NÁS'], '🍍'),
  'banana': Palavra('BANANA', ['BA', 'NA', 'NA'], '🍌'),
  'pomegranate': Palavra('ROMÃ', ['RO', 'MÃ'], '🍎'),
  'pizza': Palavra('PIZA', ['PI', 'ZA'], '🍕'),
  'corn': Palavra('MILHO', ['MI', 'LHO'], '🌽'),
  'acorn': Palavra('BOLOTA', ['BO', 'LO', 'TA'], '🌰'),
  'espresso': Palavra('CAFÉ', ['CA', 'FÉ'], '☕'),

  // ---------------- NATUREZA ----------------
  'daisy': _flor,
  "yellow lady's slipper": _flor,
  'volcano': Palavra('VULCÃO', ['VUL', 'CÃO'], '🌋'),
  'seashore': _praia,
  'sandbar': _praia,
  'lakeside': Palavra('LAGO', ['LA', 'GO'], '🏞️'),
};
