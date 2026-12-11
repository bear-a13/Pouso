import Foundation

/// O que o Teo precisa saber e o modelo do iPhone não lembra direito. O app escolhe a entrada e manda o texto pronto:
/// sozinho, o modelo pequeno ficava vago ("Moisés deixou um legado") ou errava quem escreveu Atos.
enum TeoGlossario {
    struct Termo: Equatable {
        let palavra: String
        let significado: String
        /// Começo da palavra, sem acento. Com espaço no fim, só a palavra inteira ("mana " não pega "manada").
        let raizes: [String]
    }

    /// Palavras da época. Quem pergunta recebe a explicação; pra quem está começando (O2), o Teo também explica
    /// quando a palavra aparece nos versículos.
    static let termos = [
        Termo(palavra: "sinagoga", significado: "o lugar onde os judeus se reuniam pra orar e ouvir as Escrituras", raizes: ["sinagog", "synagog"]),
        Termo(palavra: "fariseus", significado: "um grupo religioso judeu que seguia a Lei com muito rigor", raizes: ["farise", "pharise"]),
        Termo(palavra: "saduceus", significado: "um grupo de líderes judeus ligado ao templo, que não acreditava na ressurreição", raizes: ["saduce", "sadduce"]),
        Termo(palavra: "samaritanos", significado: "um povo vizinho dos judeus, e os dois não se davam bem", raizes: ["samaritan"]),
        Termo(palavra: "escribas", significado: "os estudiosos que copiavam e ensinavam a Lei", raizes: ["escriba"]),
        Termo(palavra: "publicanos", significado: "os cobradores de impostos pra Roma", raizes: ["publican"]),
        Termo(palavra: "gentios", significado: "quem não era judeu", raizes: ["gentio"]),
        Termo(palavra: "Sinédrio", significado: "o conselho que julgava entre os judeus", raizes: ["sinedri", "synedri"]),
        Termo(palavra: "sumo sacerdote", significado: "o líder dos sacerdotes do templo", raizes: ["sumo sacerdote", "summo sacerdote", "sumo pontifice", "summo pontifice"]),
        Termo(palavra: "levitas", significado: "os homens da tribo de Levi, que ajudavam no serviço do templo", raizes: ["levita"]),
        Termo(palavra: "centurião", significado: "o oficial romano que comandava uns cem soldados", raizes: ["centuria", "centurio"]),
        Termo(palavra: "procônsul", significado: "o governador romano de uma província", raizes: ["proconsul"]),
        Termo(palavra: "eunuco", significado: "um homem castrado, que muitas vezes servia na corte de reis e rainhas", raizes: ["eunuc"]),
        Termo(palavra: "Messias", significado: "“ungido”, o rei que Deus prometeu enviar; em grego é Cristo", raizes: ["messias"]),
        Termo(palavra: "rabi", significado: "“mestre”, o jeito respeitoso de chamar quem ensinava", raizes: ["rabi ", "rabbi ", "raboni", "rabboni"]),
        Termo(palavra: "Hosana", significado: "um grito que quer dizer “salva-nos” e virou louvor", raizes: ["hosan"]),
        Termo(palavra: "parábola", significado: "uma história curta, do dia a dia, que ensina alguma coisa sobre Deus", raizes: ["parabola"]),
        Termo(palavra: "apóstolos", significado: "“enviados”, os que Jesus escolheu pra espalhar a mensagem dele", raizes: ["apostol"]),
        Termo(palavra: "Páscoa", significado: "a festa que lembra a saída do Egito", raizes: ["pascoa", "paschoa"]),
        Termo(palavra: "Pentecostes", significado: "a festa judaica da colheita, cinquenta dias depois da Páscoa; foi quando o Espírito Santo desceu sobre os discípulos", raizes: ["pentecoste"]),
        Termo(palavra: "Festa dos Tabernáculos", significado: "a festa que lembra os anos em que Israel morou em tendas no deserto", raizes: ["tabernaculos", "festa das cabanas"]),
        Termo(palavra: "sábado", significado: "o dia de descanso dos judeus", raizes: ["sabado", "sabbado"]),
        Termo(palavra: "hora sexta", significado: "perto do meio-dia", raizes: ["hora sexta"]),
        Termo(palavra: "hora nona", significado: "perto das três da tarde", raizes: ["hora nona"]),
        Termo(palavra: "denário", significado: "a moeda que pagava um dia de trabalho", raizes: ["denario"]),
        Termo(palavra: "circuncisão", significado: "o corte do prepúcio, sinal da aliança de Deus com Abraão", raizes: ["circuncis"]),
        Termo(palavra: "holocausto", significado: "a oferta em que o animal era todo queimado no altar", raizes: ["holocaust"]),
        Termo(palavra: "pães sem fermento", significado: "o pão da Páscoa, porque Israel saiu do Egito com pressa e não deu tempo de fermentar a massa", raizes: ["asmos", "azimos", "paes sem fermento"]),
        Termo(palavra: "Sião", significado: "o monte de Jerusalém, usado também como nome da cidade", raizes: ["siao "]),
        Termo(palavra: "Selá", significado: "uma palavra dos Salmos que talvez marque uma pausa na música; ninguém sabe ao certo", raizes: ["sela ", "selah "]),
        Termo(palavra: "unguento", significado: "um óleo perfumado", raizes: ["unguento"]),
        Termo(palavra: "Areópago", significado: "o conselho que se reunia em Atenas", raizes: ["areopag"]),
    ]

    /// Pessoas, livros e assuntos. Só entram quando a pergunta é sobre eles.
    static let notas = [
        // Antigo Testamento
        Termo(palavra: "Adão e Eva", significado: "o primeiro homem e a primeira mulher. Viviam no jardim do Éden, comeram o fruto que Deus tinha proibido e foram mandados embora de lá (Gênesis 2 e 3)", raizes: ["adao", "eva "]),
        Termo(palavra: "Noé", significado: "um homem justo que construiu uma arca quando Deus avisou do dilúvio. A família dele e os animais se salvaram, e o arco-íris virou sinal da aliança de Deus (Gênesis 6 a 9)", raizes: ["noe "]),
        Termo(palavra: "Abraão", significado: "o pai do povo de Israel. Deus o chamou pra deixar a terra dele e prometeu uma família tão grande quanto as estrelas. Já velhos, ele e Sara tiveram Isaque (Gênesis 12 a 21)", raizes: ["abraao"]),
        Termo(palavra: "Jacó", significado: "filho de Isaque e neto de Abraão. Enganou o pai pra ficar com a bênção do irmão, Esaú. Depois recebeu de Deus o nome de Israel, e dos doze filhos dele vieram as doze tribos (Gênesis 25 a 35)", raizes: ["jaco "]),
        Termo(palavra: "Raquel", significado: "filha de Labão e esposa de Jacó. Ele trabalhou sete anos pra casar com ela, foi enganado e casou com a irmã, Lia, e trabalhou mais sete. Raquel foi mãe de José e de Benjamim (Gênesis 29, 30 e 35)", raizes: ["raquel"]),
        Termo(palavra: "Absalão", significado: "filho do rei Davi. Mandou matar o meio-irmão Amnom, que tinha violentado Tamar, irmã de Absalão. Anos depois tentou tomar o trono do pai e morreu na batalha (2 Samuel 13 a 18)", raizes: ["absalao"]),
        Termo(palavra: "Boaz", significado: "um dono de terras de Belém, parente do marido de Noemi. Deixou Rute colher nos campos dele, casou com ela e foi bisavô do rei Davi (Rute 2 a 4)", raizes: ["boaz"]),
        Termo(palavra: "José do Egito", significado: "filho de Jacó, vendido pelos irmãos como escravo. No Egito, explicou os sonhos do Faraó, virou governador e acabou salvando a própria família da fome (Gênesis 37 a 50)", raizes: ["jose do egito"]),
        Termo(palavra: "Moisés", significado: "um hebreu criado pela filha do Faraó. Adulto, ouviu Deus falar numa sarça em chamas e foi enviado pra tirar Israel da escravidão no Egito. Ele atravessou o mar com o povo, recebeu os dez mandamentos no monte Sinai e morreu antes de entrar na terra prometida (Êxodo e Deuteronômio 34)", raizes: ["moises"]),
        Termo(palavra: "Gideão", significado: "um juiz de Israel que se achava pequeno demais pra missão. Deus reduziu o exército dele pra trezentos homens, e mesmo assim eles venceram os midianitas, com trombetas, tochas e jarros (Juízes 6 e 7)", raizes: ["gideao"]),
        Termo(palavra: "Débora", significado: "profetisa e juíza de Israel. Chamou Baraque pra enfrentar o exército de Sísera e foi junto pra batalha, que Israel venceu (Juízes 4 e 5)", raizes: ["debora"]),
        Termo(palavra: "a arca da aliança", significado: "uma caixa de madeira coberta de ouro que guardava as tábuas dos dez mandamentos. Ela representava a presença de Deus no meio de Israel (Êxodo 25; Deuteronômio 10)", raizes: ["arca da alianca", "arca do concerto"]),
        Termo(palavra: "Josué", significado: "o ajudante de Moisés que virou líder depois dele. Levou Israel pra terra prometida, e os muros de Jericó caíram na frente do povo (Josué 1 a 6)", raizes: ["josue"]),
        Termo(palavra: "Sansão", significado: "um juiz de Israel com uma força enorme, ligada à promessa de não cortar o cabelo. Dalila descobriu o segredo e o entregou aos filisteus (Juízes 13 a 16)", raizes: ["sansao"]),
        Termo(palavra: "Rute", significado: "uma viúva de Moabe que não quis abandonar a sogra, Noemi. Foi com ela pra Belém, casou com Boaz e virou bisavó do rei Davi (Rute 1 a 4)", raizes: ["rute "]),
        Termo(palavra: "Samuel", significado: "o profeta que ouviu Deus chamar de noite quando era menino. Adulto, ungiu Saul e depois Davi como reis de Israel (1 Samuel 3, 10 e 16)", raizes: ["samuel"]),
        Termo(palavra: "Davi", significado: "o pastor de ovelhas que venceu Golias com uma funda e virou rei de Israel. Muitos Salmos levam o nome dele. Ele errou feio com Bate-Seba e Urias e se arrependeu. Jesus nasceu da família dele (1 Samuel 16 e 17; 2 Samuel 11 e 12)", raizes: ["davi "]),
        Termo(palavra: "Golias", significado: "o guerreiro gigante dos filisteus que desafiava Israel. Davi, ainda jovem, o derrubou com uma pedra de funda (1 Samuel 17)", raizes: ["golias"]),
        Termo(palavra: "Salomão", significado: "o filho de Davi que pediu sabedoria a Deus e construiu o templo de Jerusalém. No fim da vida, se afastou e adorou outros deuses (1 Reis 3, 6 e 11)", raizes: ["salomao"]),
        Termo(palavra: "Acabe", significado: "Acabe foi o rei de Israel que a Bíblia diz ter feito mais mal que todos os que vieram antes dele. Casou com Jezabel, adorou Baal e perseguiu o profeta Elias (1 Reis 16.30-33)", raizes: ["acabe ", "pior rei", "rei mais mal", "rei mais mau"]),
        Termo(palavra: "Elias", significado: "o profeta que enfrentou o rei Acabe e os profetas de Baal no monte Carmelo, onde caiu fogo do céu. No fim, foi levado ao céu num redemoinho (1 Reis 18; 2 Reis 2)", raizes: ["elias"]),
        Termo(palavra: "Isaías", significado: "um profeta de Jerusalém que falou ao povo uns 700 anos antes de Jesus. O livro dele fala do servo que sofre pelos outros, e os cristãos veem Jesus ali (Isaías 53)", raizes: ["isaias"]),
        Termo(palavra: "Daniel", significado: "um jovem judeu levado pra Babilônia. Ele continuou orando a Deus mesmo proibido, foi jogado na cova dos leões e saiu sem um arranhão (Daniel 1 e 6)", raizes: ["daniel"]),
        Termo(palavra: "Jonas", significado: "o profeta que fugiu de barco pra não ir a Nínive. Passou três dias dentro de um grande peixe, acabou indo, e a cidade se arrependeu (Jonas 1 a 4)", raizes: ["jonas"]),
        Termo(palavra: "Ester", significado: "uma judia que virou rainha da Pérsia. Ela arriscou a vida falando com o rei pra salvar o povo dela de um massacre planejado por Hamã (Ester 4 a 7)", raizes: ["ester "]),
        Termo(palavra: "Neemias", significado: "um judeu que servia vinho ao rei da Pérsia. Com a permissão do rei, voltou pra Jerusalém e liderou a reconstrução dos muros em 52 dias, mesmo com gente tentando atrapalhar (Neemias 1 a 6)", raizes: ["neemias"]),
        Termo(palavra: "Jó", significado: "um homem justo que perdeu os bens, os filhos e a saúde. Ele questionou Deus com sinceridade, Deus respondeu, e a vida dele foi restaurada (Jó 1, 38 e 42)", raizes: ["jo "]),
        Termo(palavra: "as dez pragas do Egito", significado: "foram dez: água virando sangue, rãs, piolhos, moscas, morte do gado, feridas, granizo, gafanhotos, escuridão e a morte dos primogênitos. Depois da última, o Faraó deixou Israel sair (Êxodo 7 a 12)", raizes: ["praga"]),
        Termo(palavra: "o templo de Jerusalém", significado: "o lugar central da adoração de Israel, com sacerdotes, ofertas e festas. O primeiro foi construído por Salomão. O da época de Jesus foi destruído pelos romanos no ano 70 (1 Reis 6; Marcos 13.2)", raizes: ["era o templo", "e o templo", "foi o templo"]),
        Termo(palavra: "os dez mandamentos", significado: "não ter outros deuses, não fazer ídolos, não usar o nome de Deus em vão, guardar o sábado, honrar pai e mãe, não matar, não adulterar, não roubar, não mentir contra o próximo e não cobiçar (Êxodo 20)", raizes: ["dez mandamentos", "10 mandamentos"]),
        Termo(palavra: "o maná", significado: "o alimento que Deus mandava pra Israel no deserto. Aparecia no chão toda manhã, fininho e branco, com gosto de mel (Êxodo 16)", raizes: ["mana "]),
        // Novo Testamento
        Termo(palavra: "Maria, mãe de Jesus", significado: "uma jovem de Nazaré. O anjo Gabriel avisou que ela teria Jesus pelo poder do Espírito Santo. Ela estava em Caná, no primeiro sinal, e perto da cruz (Lucas 1; João 2 e 19)", raizes: ["maria mae", "mae de jesus"]),
        Termo(palavra: "Maria Madalena", significado: "uma seguidora de Jesus, que a tinha livrado de sete demônios. Ela estava perto da cruz e foi a primeira a ver Jesus ressuscitado no evangelho de João (Lucas 8.2; João 20)", raizes: ["madalena", "magdalena"]),
        Termo(palavra: "João Batista", significado: "o profeta que batizava no rio Jordão e preparava o povo pra chegada de Jesus. Era parente de Jesus e o batizou. Foi preso e morto por ordem de Herodes Antipas (Marcos 1 e 6)", raizes: ["joao batista", "joao baptista"]),
        Termo(palavra: "o evangelho de João", significado: "um dos quatro livros que contam a vida de Jesus. Segundo a tradição, foi escrito por João, pescador, filho de Zebedeu e um dos doze. O livro diz que foi escrito pra que as pessoas creiam que Jesus é o Filho de Deus (João 20.31)", raizes: ["evangelho de joao", "livro de joao", "escreveu joao", "escreveu o joao", "discipulo amado", "apostolo joao", "joao apostolo"]),
        Termo(palavra: "Pedro", significado: "um pescador da Galileia que se chamava Simão. Virou um dos discípulos mais próximos de Jesus, negou que o conhecia três vezes e depois foi perdoado. Em Atos, é um dos líderes da primeira igreja (João 1, 18 e 21; Atos 2)", raizes: ["pedro"]),
        Termo(palavra: "Paulo", significado: "também chamado Saulo. Era um fariseu que perseguia os cristãos até encontrar Jesus no caminho de Damasco. Saulo era o nome judeu e Paulo o nome romano; Atos passa a usar Paulo quando ele começa a viajar entre os gentios. Fundou igrejas e escreveu várias cartas da Bíblia (Atos 9 e 13)", raizes: ["paulo", "saulo"]),
        Termo(palavra: "os doze discípulos", significado: "Pedro, André, Tiago e João (filhos de Zebedeu), Filipe, Bartolomeu, Mateus, Tomé, Tiago (filho de Alfeu), Tadeu, Simão, o zelote, e Judas Iscariotes. Depois, Matias entrou no lugar de Judas (Marcos 3; Atos 1)", raizes: ["doze discipulos", "12 discipulos", "doze apostolos", "12 apostolos", "eram os discipulos", "foram os discipulos"]),
        Termo(palavra: "Judas Iscariotes", significado: "um dos doze discípulos. Ele cuidava do dinheiro do grupo e entregou Jesus aos líderes por trinta moedas de prata (Mateus 26; João 12 e 13)", raizes: ["judas"]),
        Termo(palavra: "Tomé", significado: "um dos doze discípulos. Não estava junto quando Jesus apareceu ressuscitado e disse que só acreditava vendo as marcas. Uma semana depois ele viu e falou: “Meu Senhor e meu Deus” (João 20)", raizes: ["tome "]),
        Termo(palavra: "Lázaro", significado: "amigo de Jesus e irmão de Marta e Maria, de Betânia. Estava morto havia quatro dias quando Jesus o chamou pra fora do túmulo (João 11)", raizes: ["lazaro"]),
        Termo(palavra: "Zaqueu", significado: "um chefe dos cobradores de impostos em Jericó. Era baixinho e subiu numa árvore pra ver Jesus, que foi pra casa dele. Zaqueu prometeu devolver quatro vezes o que tinha roubado (Lucas 19)", raizes: ["zaqueu"]),
        Termo(palavra: "Nicodemos", significado: "um fariseu e líder dos judeus que foi conversar com Jesus de noite. Depois defendeu Jesus diante dos outros líderes e ajudou a sepultá-lo (João 3, 7 e 19)", raizes: ["nicodemos"]),
        Termo(palavra: "Pilatos", significado: "o governador romano da Judeia. Disse que não via crime em Jesus, mas cedeu à pressão e mandou crucificá-lo (João 18 e 19)", raizes: ["pilatos"]),
        Termo(palavra: "Herodes", significado: "é o nome de vários governantes da mesma família. Herodes, o Grande, quis matar Jesus quando ele era bebê. O filho dele, Herodes Antipas, mandou matar João Batista. Herodes Agripa mandou matar Tiago (Mateus 2; Marcos 6; Atos 12)", raizes: ["herodes"]),
        Termo(palavra: "Anás e Caifás", significado: "Caifás era o sumo sacerdote naquele ano, e Anás, sogro dele, já tinha sido. Jesus foi levado aos dois antes de ir pra Pilatos (João 18)", raizes: ["anas ", "caifas"]),
        Termo(palavra: "Estêvão", significado: "um dos sete escolhidos pra cuidar da distribuição de comida na igreja. Foi apedrejado por falar de Jesus e é o primeiro mártir cristão (Atos 6 e 7)", raizes: ["estevao"]),
        Termo(palavra: "Barnabé", significado: "um líder da primeira igreja, com fama de encorajar os outros. Ele confiou em Paulo quando todo mundo tinha medo e viajou com ele (Atos 4, 9 e 13)", raizes: ["barnabe"]),
        // Livros
        Termo(palavra: "o livro de Atos", significado: "conta o começo da igreja, de Jerusalém até Roma. Segundo a tradição, foi escrito por Lucas, médico e companheiro de viagem de Paulo, o mesmo autor do evangelho de Lucas. Os dois livros são dedicados a Teófilo (Atos 1.1)", raizes: ["atos ", "lucas"]),
        Termo(palavra: "o evangelho de Marcos", significado: "o mais curto dos quatro evangelhos, cheio de ação. Segundo a tradição, foi escrito por João Marcos, que era próximo de Pedro e viajou com Paulo e Barnabé (Atos 12 e 13)", raizes: ["marcos"]),
        Termo(palavra: "Mateus", significado: "um cobrador de impostos que largou tudo quando Jesus o chamou. Segundo a tradição, escreveu o evangelho de Mateus, que mostra Jesus cumprindo as promessas do Antigo Testamento (Mateus 9.9)", raizes: ["mateus"]),
        Termo(palavra: "os Salmos", significado: "150 orações e canções do povo de Israel, escritas ao longo de séculos. Muitas levam o nome de Davi, e outras são de Asafe e dos filhos de Corá. Tem louvor, pedido de ajuda, tristeza e gratidão", raizes: ["salmos"]),
        Termo(palavra: "Romanos", significado: "uma carta de Paulo aos cristãos de Roma. Ela diz que todo mundo errou, que Deus aceita a pessoa pela fé em Jesus, e não pelas obras, e que isso muda o jeito de viver", raizes: ["carta aos romanos", "livro de romanos", "explica romanos", "sobre romanos", "escreveu romanos", "resume romanos"]),
        Termo(palavra: "Apocalipse", significado: "o último livro da Bíblia, com as visões que João teve na ilha de Patmos. Usa muitos símbolos pra animar igrejas perseguidas e termina com Deus fazendo tudo novo (Apocalipse 1 e 21)", raizes: ["apocalipse"]),
        Termo(palavra: "Gênesis", significado: "o primeiro livro da Bíblia. Conta a criação, o dilúvio e a história de Abraão, Isaque, Jacó e José", raizes: ["genesis"]),
    ]

    /// Perguntas sobre a fé que não dependem da leitura do dia. Sem isto, o modelo respondia com o capítulo aberto
    /// ("o que é graça?" virava a história de Lázaro) ou trocava a posição das igrejas. Vão prontas, sem o modelo. Nos assuntos que dividem as igrejas, só o que é consenso.
    static let temas = [
        Termo(palavra: "o que Jesus escreveu no chão", significado: "a Bíblia não conta o que foi. Só diz que ele se abaixou e escreveu na terra com o dedo enquanto acusavam a mulher (João 8.6-8)", raizes: ["jesus escreveu", "escreveu no chao", "escreveu na areia"]),
        Termo(palavra: "quem matou Jesus", significado: "Judas entregou Jesus, mas não o matou. Os líderes do templo o acusaram, Pilatos, o governador romano, mandou crucificar, e os soldados romanos cumpriram a ordem. Jesus disse que dava a vida por vontade própria (João 10.18; João 18 e 19)", raizes: ["matou jesus", "mataram jesus", "matou o jesus", "crucificou jesus", "crucificaram jesus"]),
        Termo(palavra: "a Trindade", significado: "é a fé cristã de que existe um só Deus em três pessoas: Pai, Filho e Espírito Santo. A palavra não aparece na Bíblia, mas os três aparecem juntos em Mateus 28.19", raizes: ["trindade"]),
        Termo(palavra: "evangelho", significado: "quer dizer “boa notícia”: Jesus morreu pelos nossos pecados e ressuscitou (1 Coríntios 15.3-4). Também é o nome dos quatro livros que contam a vida dele: Mateus, Marcos, Lucas e João", raizes: ["evangelho"]),
        Termo(palavra: "o fruto do Espírito", significado: "é amor, alegria, paz, paciência, amabilidade, bondade, fidelidade, mansidão e domínio próprio (Gálatas 5.22-23)", raizes: ["fruto do espirito", "frutos do espirito"]),
        Termo(palavra: "Jesus", significado: "é o Filho de Deus, que nasceu em Belém e cresceu em Nazaré. Ele ensinou, curou e andou com doze discípulos. Foi crucificado em Jerusalém e ressuscitou no terceiro dia. Os cristãos creem que ele é Deus que virou gente pra salvar (João 1.14)", raizes: ["quem e jesus ", "quem foi jesus ", "quem era jesus "]),
        Termo(palavra: "onde Jesus nasceu", significado: "Jesus nasceu em Belém, na Judeia, como o profeta Miqueias tinha anunciado. Depois ele cresceu em Nazaré, na Galileia (Mateus 2.1-6; Lucas 2)", raizes: ["onde jesus nasceu", "onde nasceu jesus", "jesus nasceu onde", "cidade jesus nasceu"]),
        Termo(palavra: "os irmãos de Jesus", significado: "Marcos 6.3 cita quatro irmãos, Tiago, José, Judas e Simão, e também irmãs. Parte dos cristãos, como os católicos, entende que eram parentes próximos, e não filhos de Maria", raizes: ["jesus tinha irma", "jesus teve irma", "jesus tem irma"]),
        Termo(palavra: "a idade de Jesus", significado: "a Bíblia não diz com que idade Jesus morreu. Lucas 3.23 conta que ele tinha uns trinta anos quando começou a ensinar, e o evangelho de João mostra cerca de três anos de ministério. Por isso se fala em uns 33 anos", raizes: ["quantos anos jesus", "idade de jesus", "idade jesus", "anos jesus morreu", "anos jesus tinha"]),
        Termo(palavra: "por que Jesus morreu", significado: "a Bíblia diz que Jesus morreu pelos nossos pecados, no nosso lugar, pra nos reconciliar com Deus (Romanos 5.8; 1 Coríntios 15.3). Ele deu a vida por vontade própria (João 10.18) e ressuscitou no terceiro dia", raizes: ["jesus teve que morrer", "jesus precisou morrer", "jesus tinha que morrer", "por que jesus morreu", "porque jesus morreu", "jesus morreu por que", "jesus morreu na cruz"]),
        Termo(palavra: "a volta de Jesus", significado: "Jesus prometeu voltar (João 14.3; Atos 1.11), mas disse que ninguém sabe o dia nem a hora (Mateus 24.36)", raizes: ["jesus vai voltar", "jesus volta ", "volta de jesus"]),
        Termo(palavra: "o Espírito Santo", significado: "é Deus presente com quem crê, junto com o Pai e o Filho. Jesus o chamou de Consolador, que ensina e lembra o que ele disse (João 14.26). Em Atos 2, ele desceu sobre os discípulos e deu coragem pra falar de Jesus", raizes: ["quem e o espirito santo", "o que e o espirito santo"]),
        Termo(palavra: "se Deus existe", significado: "a Bíblia não tenta provar; ela já começa com Deus criando tudo (Gênesis 1.1) e diz que a criação aponta pra ele (Salmos 19.1). Os cristãos creem que Deus se mostrou em Jesus (João 1.18). Ter dúvida é normal: até Tomé duvidou", raizes: ["deus existe", "deus e real", "prova de deus", "provar que deus"]),
        Termo(palavra: "quem criou Deus", significado: "ninguém. Na Bíblia, Deus não teve começo: ele sempre existiu e criou todo o resto (Salmos 90.2; Gênesis 1.1)", raizes: ["quem criou deus", "quem fez deus", "deus surgiu", "de onde veio deus"]),
        Termo(palavra: "o sofrimento", significado: "a Bíblia não dá uma resposta única. Ela diz que o mundo se quebrou com o pecado (Romanos 8.20-22), mostra Jó sofrendo sem ter culpa e Jesus chorando com os amigos (João 11.35), e promete que um dia Deus vai acabar com a dor (Apocalipse 21.4)", raizes: ["deus permite", "deus deixa", "existe sofrimento", "existe o mal", "tanto sofrimento"]),
        Termo(palavra: "pecado", significado: "é errar o alvo: viver longe do que Deus quer, no que a gente faz, pensa ou deixa de fazer. A Bíblia diz que todo mundo pecou (Romanos 3.23) e que Deus perdoa quem confessa (1 João 1.9)", raizes: ["o que e pecado", "o que e o pecado", "o que e pecar", "que significa pecado"]),
        Termo(palavra: "graça", significado: "é o favor de Deus que ninguém merece nem consegue pagar. A salvação é presente, e não prêmio por boas obras (Efésios 2.8-9)", raizes: ["o que e graca", "o que e a graca", "que significa graca"]),
        Termo(palavra: "salvação", significado: "é ser perdoado e reconciliado com Deus por meio de Jesus. Começa agora e vai até a vida eterna. Vem pela graça, por meio da fé (Efésios 2.8; João 3.16)", raizes: ["o que e salvacao", "o que e a salvacao", "ser salvo", "que significa salvacao"]),
        Termo(palavra: "fé", significado: "é confiar em Deus mesmo sem ver. Hebreus 11.1 diz que é a certeza do que se espera. Não é nunca ter dúvida: um pai disse a Jesus “eu creio, ajuda a minha falta de fé” (Marcos 9.24)", raizes: ["o que e fe ", "o que e a fe ", "que significa fe ", "que significa ter fe "]),
        Termo(palavra: "oração", significado: "é conversar com Deus, com palavras simples. Dá pra começar agradecendo, contando como foi o dia e pedindo ajuda. Jesus ensinou o Pai Nosso como modelo (Mateus 6.9-13), e os Salmos são orações prontas pra ler", raizes: ["comeco a orar", "comecar a orar", "como orar", "como eu oro", "como se ora", "o que e orar", "o que e oracao", "como rezar", "aprender a orar"]),
        Termo(palavra: "jejum", significado: "é ficar um tempo sem comer pra se dedicar à oração. Jesus jejuou no deserto e ensinou a fazer isso sem se exibir (Mateus 4.2 e 6.16-18). Quem tem problema de saúde precisa de cuidado antes de tentar", raizes: ["o que e jejum", "o que e o jejum", "o que e jejuar", "como jejuar", "fazer jejum"]),
        Termo(palavra: "dízimo", significado: "quer dizer a décima parte. No Antigo Testamento, Israel entregava isso pra sustentar os levitas e ajudar os pobres (Números 18.21; Deuteronômio 14.28-29). O Novo Testamento fala em dar com alegria, sem obrigação (2 Coríntios 9.7). Cada igreja orienta de um jeito", raizes: ["dizimo"]),
        Termo(palavra: "batismo", significado: "é o sinal com água de que a pessoa pertence a Jesus e começou uma vida nova (Mateus 28.19; Romanos 6.4). As igrejas fazem de jeitos diferentes: por imersão ou derramando água, em adultos ou também em crianças", raizes: ["o que e batismo", "o que e o batismo", "ser batizado", "me batizar", "serve o batismo"]),
        Termo(palavra: "santa ceia", significado: "é a refeição com pão e vinho que Jesus deixou pra lembrarem da morte dele (Lucas 22.19-20; 1 Coríntios 11.23-26). Também é chamada de ceia do Senhor ou eucaristia", raizes: ["santa ceia", "eucaristia", "ceia do senhor"]),
        Termo(palavra: "os anjos", significado: "são mensageiros de Deus. Gabriel avisou Maria que ela teria Jesus (Lucas 1.26), e anjos apareceram no túmulo vazio (João 20.12). A Bíblia diz que eles servem a Deus e não devem ser adorados (Hebreus 1.14; Apocalipse 22.9)", raizes: ["o que sao anjos", "o que sao os anjos", "quem sao os anjos", "quem sao anjos", "anjos existem", "existem anjos", "anjo da guarda"]),
        Termo(palavra: "o diabo", significado: "a Bíblia fala do diabo como um ser que se opõe a Deus, chamado também de Satanás. Ele tentou Jesus no deserto (Mateus 4.1-11), e Jesus o chamou de pai da mentira (João 8.44). A Bíblia também diz que Jesus é mais forte (1 João 3.8)", raizes: ["diabo existe", "existe diabo", "existe o diabo", "quem e o diabo", "quem e satanas", "o que e o diabo", "satanas existe"]),
        Termo(palavra: "depois da morte", significado: "a Bíblia promete ressurreição e vida eterna com Deus pra quem crê em Jesus (João 11.25; 1 Tessalonicenses 4.14) e também fala de um julgamento (Hebreus 9.27). Os detalhes são discutidos entre as igrejas", raizes: ["depois da morte", "depois que a gente morre", "depois que morre", "quando a gente morre", "vida apos a morte"]),
        Termo(palavra: "o reino de Deus", significado: "é Deus governando, e não um lugar no mapa. Jesus disse que ele já tinha chegado perto (Marcos 1.15), explicou com parábolas, como a da semente de mostarda (Marcos 4.30-32), e prometeu que um dia será completo", raizes: ["o que e o reino de deus", "que significa reino de deus", "que e reino de deus"]),
        Termo(palavra: "quem escreveu a Bíblia", significado: "umas quarenta pessoas, ao longo de mais de mil anos: reis, pastores, pescadores, profetas e um médico. Os cristãos creem que Deus inspirou esses autores (2 Timóteo 3.16)", raizes: ["quem escreveu a biblia", "quem fez a biblia", "a biblia foi escrita"]),
        Termo(palavra: "o Antigo e o Novo Testamento", significado: "o Antigo conta a criação e a história de Deus com Israel, antes de Jesus. O Novo conta a vida de Jesus e o começo da igreja. São 39 e 27 livros, e testamento aqui quer dizer aliança", raizes: ["antigo testamento", "novo testamento", "antigo e o novo"]),
        Termo(palavra: "por onde começar a ler", significado: "um bom começo é um evangelho, que conta a vida de Jesus: João ou Marcos, que é o mais curto. Depois dá pra seguir com Atos e os Salmos. Um capítulo por dia já está ótimo", raizes: ["comeco a ler", "comecar a ler", "comecar a biblia", "comeco a biblia", "por onde comec"]),
        Termo(palavra: "tantas igrejas", significado: "os cristãos se separaram ao longo da história por diferenças de doutrina, de cultura e de liderança. As maiores divisões foram entre católicos e ortodoxos, em 1054, e a Reforma Protestante, em 1517. Jesus orou pra que os seguidores dele fossem um (João 17.21)", raizes: ["tantas igrejas", "igrejas diferentes", "tanta igreja", "catolico e evangelico", "catolicos e evangelicos"]),
        Termo(palavra: "bebida alcoólica", significado: "a Bíblia não proíbe o vinho, e Jesus até transformou água em vinho (João 2), mas ela condena a embriaguez (Efésios 5.18). Algumas igrejas preferem não beber nada. Vale conversar com a liderança, e menor de idade não deve beber", raizes: ["beber vinho", "beber cerveja", "pode beber", "beber alcool", "beber e pecado", "bebida alcoolica"]),
        Termo(palavra: "sexo e casamento", significado: "a Bíblia coloca o sexo dentro do casamento (1 Coríntios 7.2; Hebreus 13.4), e esse é o ensino histórico das igrejas. Ela também fala de perdão e recomeço. É um bom assunto pra conversar com alguém de confiança da igreja", raizes: ["sexo antes", "sexo e pecado", "fazer sexo", "transar", "virgindade", "casar virgem"]),
        Termo(palavra: "tatuagem", significado: "Levítico 19.28 proibia marcas no corpo, numa lei dada a Israel e ligada a costumes de luto dos povos vizinhos. O Novo Testamento não fala de tatuagem. Os cristãos pensam diferente sobre isso, então vale conversar com a liderança da igreja e com os pais", raizes: ["tatuagem", "tatuar"]),
        Termo(palavra: "amizade", significado: "Provérbios 17.17 diz que o amigo ama em todo tempo. Davi e Jônatas são o exemplo mais famoso (1 Samuel 18). Jesus chamou os discípulos de amigos e disse que o maior amor é dar a vida por eles (João 15.13-15)", raizes: ["fala sobre amizade", "fala de amizade", "diz sobre amizade", "sobre amizade"]),
        Termo(palavra: "perdão", significado: "a Bíblia diz pra perdoar como Deus perdoou a gente (Efésios 4.32). Jesus falou em perdoar setenta vezes sete (Mateus 18.22). Perdoar não é fingir que não doeu nem aceitar continuar sendo machucado", raizes: ["sobre perdao", "o que e perdao", "o que e perdoar", "como perdoar", "tenho que perdoar", "preciso perdoar"]),
    ]

    private struct Pronta {
        /// Todas precisam estar na pergunta, sem acento.
        let palavras: [String]
        let referencia: String
        let resposta: String
    }

    /// Perguntas sugeridas pelo app que o modelo errava mesmo com os versículos na mão.
    private static let prontas = [
        Pronta(palavras: ["esper", "dois dias"], referencia: "João 11.4", resposta: "O texto não explica direto, mas dá a pista. Jesus disse que aquela doença ia mostrar a glória de Deus (João 11.4) e, depois, que era bom não ter estado lá, pra os discípulos crerem (João 11.15). E não foi falta de carinho: João faz questão de dizer que Jesus amava os três irmãos (João 11.5)."),
        Pronta(palavras: ["pilatos", "verdade"], referencia: "João 18.38", resposta: "João não conta o tom da pergunta: pode ter sido ironia, cansaço ou dúvida de verdade. Jesus tinha acabado de dizer que veio ao mundo pra dar testemunho da verdade (João 18.37). Pilatos pergunta e já sai pra dizer aos líderes que não achou crime nenhum nele (João 18.38)."),
        Pronta(palavras: ["signific", "esta consumado"], referencia: "João 19.30", resposta: "Quer dizer “está completo”. Não é um grito de derrota: João conta que Jesus já sabia que tudo estava cumprido (João 19.28), disse essa frase e entregou o espírito (João 19.30). Pros cristãos, ali ele terminou o que veio fazer pra salvar a gente."),
        Pronta(palavras: ["jesus disse", "discipulo amado"], referencia: "João 21.22", resposta: "Pedro quis saber o que ia acontecer com ele, e Jesus respondeu mais ou menos assim: se eu quiser que ele fique até eu voltar, o que você tem com isso? Você, me segue (João 21.22). Aí correu o boato de que esse discípulo não ia morrer, mas o próprio texto corrige: Jesus não disse isso (João 21.23)."),
        Pronta(palavras: ["por que paulo", "hebraico"], referencia: "Atos 22.2", resposta: "Pra falar direto com o povo de Jerusalém, na língua deles. A multidão queria matar Paulo (Atos 21.31), e quando ouviu ele falando assim, fez ainda mais silêncio (Atos 22.2). Muitos estudiosos acham que era aramaico, a língua que os judeus dali usavam no dia a dia."),
        Pronta(palavras: ["onde", "malta"], referencia: "Atos 28.1", resposta: "É uma ilha no mar Mediterrâneo, ao sul da Sicília, e hoje é um país. O navio que levava Paulo pra Roma naufragou ali, e o povo da ilha acendeu uma fogueira pra receber todo mundo, no frio e na chuva (Atos 28.1-2). Eles só seguiram viagem três meses depois (Atos 28.11)."),
        Pronta(palavras: ["quem", "cuxe"], referencia: "Salmos 7.1", resposta: "Ninguém sabe direito. Esse Cuxe só aparece no título do Salmo 7, e a Bíblia não conta mais nada sobre ele. Benjamita quer dizer que ele era da tribo de Benjamim, a mesma do rei Saul, que perseguiu Davi. Pelo salmo, parece que ele acusou Davi de algo que Davi dizia não ter feito (Salmos 7.3-5)."),
    ]

    static func achar(em texto: String) -> [Termo] { achar(em: texto, termos) }

    /// A resposta que não passa pelo modelo. A de um tema é montada: "pecado" + "é errar o alvo…" vira "Pecado é errar o alvo…".
    static func respostaPronta(_ pergunta: String) -> (resposta: String, referencia: String?)? {
        let texto = TipoDePergunta.normal(pergunta)
        if let pronta = prontas.first(where: { $0.palavras.allSatisfy(texto.contains) }) {
            return (pronta.resposta, pronta.referencia)
        }
        return achar(em: pergunta, temas).first.map { tema in
            let completa = ["é ", "são ", "quer dizer "].contains(where: tema.significado.hasPrefix)
                ? "\(tema.palavra) \(tema.significado)." : "\(tema.significado)."
            return (completa.prefix(1).uppercased() + completa.dropFirst(), nil)
        }
    }

    /// Do que a pergunta fala: "quem foi Moisés?", "o que era um fariseu?". A entrada com a raiz mais comprida ganha
    /// ("João Batista" antes de "evangelho"). Em "por que Pedro negou Jesus?", quem responde é o capítulo.
    static func assunto(_ pergunta: String) -> Termo? {
        guard TipoDePergunta.normal(pergunta).contains(perguntaDireta) else { return nil }
        let frase = " " + TipoDePergunta.normal(pergunta) + " "
        return achar(em: pergunta, notas + termos).max { a, b in tamanho(a, frase) < tamanho(b, frase) }
    }

    static func aparece(_ termo: Termo, em versiculos: [String]) -> Bool {
        !achar(em: versiculos.joined(separator: " "), [termo]).isEmpty
    }

    private static let perguntaDireta = /\bquem (?:e|era|foi|foram|eram|sao|escreveu)\b|\b(?:o )?que (?:e|era|foi|foram|eram|sao|significa|quer dizer)\b|\b(?:quais|quantas|quantos|qual)\b|\b(?:explica|resume|fala|conta|historia)\b|por que saulo (?:virou|mudou)/

    private static func achar(em texto: String, _ lista: [Termo]) -> [Termo] {
        let frase = " " + TipoDePergunta.normal(texto) + " "
        return lista.filter { tamanho($0, frase) > 0 }
    }

    private static func tamanho(_ termo: Termo, _ frase: String) -> Int {
        termo.raizes.filter { frase.contains(" " + $0) }.map(\.count).max() ?? 0
    }
}
