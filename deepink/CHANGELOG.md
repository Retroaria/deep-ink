# Deep Ink — histórico de versões

Cada versão vira uma pré-release própria no GitHub, com os APKs:
- **deep-ink-arm.apk**: celulares antigos / 32 bits (ex.: LG F100, F200, F300)
- **deep-ink-arm64.apk**: celulares modernos

Funciona a partir do Android 4.3. Os ajustes do Deep Immersion (DI) ficam na aba **Deep Ink**, o primeiro ícone do menu de cima (o "p" com a gota).

## Beta 25 — 2026-12-02

- **Layout padrão de leitura:** letra tamanho **50**; margens esquerda/direita no **6º** bloco, superior no **5º** e inferior no **6º**. Qualquer ajuste feito num livro continua valendo para todos.
- **Botão Voltar no livro:** fecha o livro e volta para a estante dele, sem "Histórico de localizações vazio" e sem a pergunta para sair.
- **Botão Voltar nas estantes:** o primeiro toque avisa "Toque Voltar mais uma vez para sair"; o segundo fecha o app, sem caixa de confirmação.
- **Sem "Banco de dados atualizado":** as mensagens do KOReader sobre banco de dados de livros e de estatísticas na primeira abertura foram removidas.

## Beta 24 — 2026-12-02

- **Deslizes pelas bordas pensados para o polegar:** os dois lados agora funcionam igual, espelhados (para quem segura o celular com a mão esquerda ou com a direita). Deslizando da borda para o centro:
  - **metade de cima da tela →** capítulos do livro;
  - **metade de baixo da tela →** estantes.

## Beta 23 — 2026-12-02

- **Desbloqueio pelo deslize corrigido:** em Androids antigos, o pedido de desbloqueio podia se perder e a tela do Deep Ink ficava travada até apertar Voltar. Agora o Deep Ink se afasta e deixa o bloqueio do sistema aparecer na hora; cada deslize pede o desbloqueio de novo.
- **Sem aviso ao mudar as margens:** o menu de baixo não some mais nem mostra "Margens definidas…" ao ajustar margens (nem outros ajustes de leitura); a página muda por trás, na hora.
- **Sem "Abrindo arquivo…":** a mensagem rápida do KOReader ao abrir um livro (inclusive ao reabrir o app no livro onde você parou) foi removida.

## Beta 22 — 2026-12-02

- **Abertura sem tela preta:** enquanto o app carrega, aparece o logo do Deep Ink sobre o cinza do papel e-ink, em vez da tela preta (e do ícone do KOReader sobre fundo branco).
- **Piscada de inicialização como no Kindle:** ao terminar de carregar, a tela do logo pisca em negativo e positivo duas vezes, e a primeira tela (estantes, boas-vindas ou o livro) entra com a transição e-ink.

## Beta 21 — 2026-12-02

- **Idioma do aparelho:** na primeira abertura, o Deep Ink usa o idioma do Android. Português sem país definido, ou de qualquer país que não seja Portugal, vira português do Brasil (Androids antigos não separam os dois). A troca manual pelo menu continua possível.
- **Deep Ink em português:** as abas Deep Ink e Estantes, as mensagens e as ajudas do Deep Ink agora têm tradução para português.
- **Sem aviso de cores:** a mensagem do KOReader sobre "renderização em cores" na primeira abertura foi removida.
- **Começa em 300 ppi:** a resolução simulada padrão agora é a mais alta (300 ppi). A tela de boas-vindas traz uma dica: para a sensação dos primeiros Kindles, diminua a resolução na aba Deep Ink.

## Beta 20 — 2026-11-30

- **Sem guia do KOReader:** o "Quickstart guide" (o livro de instruções que o KOReader abria na primeira vez) foi removido do app e do menu. Ao abrir o Deep Ink pela primeira vez, ou depois de reinstalar, a primeira tela é a de boas-vindas do Deep Ink, com o logo e o botão para criar a primeira estante.
- Removido também o aviso sobre o Deep Immersion que aparecia na primeira abertura.
- **Controle já no sentido certo:** o botão principal do controle Bluetooth (AB Shutter) agora avança a página por padrão, e o segundo botão volta, sem precisar ativar nada. *Swap page-turn buttons* continua na aba Deep Ink para quem quiser o contrário.
- **Sem avisos ao ajustar a leitura:** mudar margens, tamanho da letra, espaçamento e os demais ajustes do menu de baixo não mostra mais o retângulo "Margens definidas…" no meio da tela; a mudança aparece direto na página.

## Beta 19 — 2026-11-30

- **Um só layout para todos os livros:** o tamanho da letra, as margens, o espaçamento entre linhas, a fonte e os demais ajustes do menu de baixo, feitos em qualquer livro, valem para todos os livros (EPUB e outros formatos de texto). Não há mais configuração por livro nem "definir como padrão".
- **Letras maiores:** a fileira de tamanhos vai agora de 16 a 56 (antes de 12 a 44). Os botões de ajuste fino continuam permitindo qualquer tamanho.

## Beta 18 — 2026-11-30

- **Desinstalar apaga tudo:** configurações, estantes, histórico e dados de leitura agora ficam no armazenamento do próprio app (Android/data), que o Android apaga ao desinstalar. Antes ficavam na pasta "koreader" da memória, compartilhada com o KOReader e nunca apagada; era de lá que vinha a estante "Português" com 24 livros. Nada mais é gravado nas pastas dos livros.
- **Estante = pasta, sempre:** criar uma estante (pelo **+** ou pela aba Estantes) é sempre escolher uma pasta; o nome da pasta vira o nome da estante. Para adicionar livros, basta copiá-los para a pasta.
- **Tela de boas-vindas:** sem nenhuma estante, o app mostra o logo, uma explicação curta e o botão *Criar a primeira estante*, em vez de uma tela vazia.
- A coleção "Favoritos" do KOReader não aparece mais entre as estantes.

## Beta 17 — 2026-11-30

- **Sem explorador de arquivos no caminho:** as estantes são a tela principal e não há mais nada "por baixo". Fechar uma estante volta para a lista de estantes; sair da lista de estantes (Voltar ou X) fecha o app, como em qualquer tela inicial do Android. O explorador só aparece quando é preciso escolher uma pasta ou um livro (nova estante, adicionar livro).
- **Menu de cima nas estantes:** deslize para baixo a partir do topo da tela, ou toque no título, para abrir o menu (Deep Ink, Estantes, configurações), como na leitura.

## Beta 16 — 2026-11-30

- **As estantes são a Home do Deep Ink:** o app abre nas estantes (ou no livro que você estava lendo), e não mais na lista de pastas do Android. O ícone da casinha leva às estantes, e fechar um livro volta para a estante dele. O explorador de arquivos continua disponível: é a tela que aparece ao fechar as estantes (botão Voltar ou X).
- **Estante espelha a pasta:** uma estante criada com *New bookshelf from folder* agora mostra exatamente os livros que estão na pasta. Livros apagados, renomeados ou tirados da pasta também saem da estante (antes ela só acrescentava, e entradas antigas podiam aparecer em dobro). Para estantes criadas antes desta versão, basta criá-las de novo a partir da pasta.

## Beta 15 — 2026-11-30

- **Inverter os botões do controle:** nova opção na aba Deep Ink, *Swap page-turn buttons (remote control)*. Se os botões do controle Bluetooth (AB Shutter) ou as teclas de volume virarem a página no sentido errado, um toque aqui inverte os dois. A escolha fica salva.

## Beta 14 — 2026-11-30

- **Capítulos pela borda direita:** durante a leitura, deslize a partir da borda direita da tela em direção ao centro para abrir o índice (capítulos) do livro. Pode ser desligado na aba Estantes, em *Swipe from the right edge: chapters*.
- **Desbloqueio mais rápido:** sem senha no celular (bloqueio só por deslize), a tela do Deep Ink fecha no instante do deslize. Com PIN ou digital, ela fecha assim que o Android confirma o desbloqueio: o app verifica a cada 0,1 s (antes, a cada 0,5 s) e também no momento em que volta ao primeiro plano.

## Beta 13 — 2026-11-30

- **Atalho para as estantes pela borda esquerda:** durante a leitura, deslize o dedo a partir da borda esquerda da tela em direção ao centro. Abre um painel com as suas estantes, com a estante do livro atual em primeiro lugar (marcada com ▸), além de *My bookshelves* e *Recently read*. Um deslize e um toque levam do livro à estante dele. Pode ser desligado na aba Estantes.

## Beta 12 — 2026-11-30

- **Navegação por deslize:** nas estantes, no explorador e nas listas, as setas de página da parte de baixo saíram. Deslize para a esquerda ou para a direita para trocar de página, como num carrossel. Os pontinhos (● ○ ○) mostram em que página você está, e a troca de página usa a transição e-ink.
- **Capas por página:** na aba Estantes, *Covers per page* escolhe o formato: carrossel com 2 capas grandes, estante 3 × 2, grade 3 × 3 ou 4 × 4.
- **Pastas mais fáceis:** o botão Voltar do Android agora sobe para a pasta anterior, e a navegação não passa mais da pasta inicial (Home) para as pastas de sistema do Android. Vale também para escolher a pasta de uma nova estante.

## Beta 11 — 2026-11-30

- **Abre onde você parou:** o app volta ao último livro que estava aberto, na página em que estava; ou à última estante; ou ao explorador de arquivos, conforme o lugar em que você estava. A opção aparece como *where I left off* em *Start with*.
- **Livros com linhas sobrepostas:** alguns EPUBs (convertidos com altura de linha fixa, como "Made in Japan") empilhavam as linhas quando a fonte era aumentada. O Deep Ink agora ignora a altura de linha da editora e usa o espaçamento do próprio app (ajuste *Ignore publisher line heights* ligado por padrão).
- **Estante com nome repetido:** criar uma estante de uma pasta cujo nome já existe agora acrescenta os livros à estante existente, em vez de criar "Nome (2)".
- O cabeçalho do explorador de arquivos mostra **Deep Ink** em vez de "KOReader".

## Beta 10 — 2026-11-30

- **"Estantes" no lugar de "coleções":** em todo o app, as coleções do KOReader agora se chamam *Bookshelves* (inglês) e *Estantes* (português), nos menus, janelas e mensagens.
- **Nova estante a partir de uma pasta:** na aba Estantes, *New bookshelf from folder* pede uma pasta; a estante é criada com o nome da pasta e todos os livros dela (subpastas incluídas). A pasta fica vinculada: livros copiados para ela depois aparecem na estante automaticamente.

## Beta 9 — 2026-11-30

- **Aba Estantes no menu de cima:** um ícone novo (a estante de livros), logo depois do Deep Ink, abre as suas estantes em capas, sem a pasta de navegação "..". Cada estante é uma coleção: crie quantas quiser (português, inglês…) pelo botão **+**, e dentro dela use o menu para **adicionar um livro** ou **todos os livros de uma pasta**. Também dá acesso direto aos Favoritos e aos livros lidos recentemente.
- **Controle AB Shutter sem letras nos menus:** o controle se apresenta ao Android como um teclado, e o app mostrava atalhos Q, W, E, R, T, Y nos menus mesmo depois de corrigir o layout, ao reconectar. Agora os atalhos só aparecem se você ligar *Physical keyboard shortcuts* na aba Deep Ink (para quem usa um teclado de verdade). O controle continua virando as páginas.

## Beta 8 — 2026-11-30

- **Tela de bloqueio só desbloqueia deslizando:** um toque simples não faz mais nada.
- **Dica para o controle AB Shutter:** se ao conectá-lo o Android mostrar "Select keyboard layout" e escolher um layout como "Google Voice Typing", os menus passam a mostrar letras (Q, W, E, R, T, Y) e os botões podem ficar invertidos. Basta desmarcar esse layout nas configurações do Android.

## Beta 7 — 2026-11-30

- **Tela de bloqueio espera o deslize:** ao ligar a tela, a tela do Deep Ink fica parada até você deslizar ou tocar, como a tela de descanso de um e-reader. Antes ela sumia sozinha em cerca de 1 segundo e voltava direto ao livro.
- **Controle remoto de câmera (AB Shutter):** o segundo botão (o que envia "Enter") agora vira a página no sentido oposto ao botão principal (volume +). Os dois botões funcionam.
- **Número da versão:** o Android (Informações do app) mostra "beta7-v2026.11-7-…", e *About Deep Ink* mostra "Deep Ink Beta 7". Antes aparecia "v0000.00".

## Beta 6 — 2026-11-24

- **Tela de bloqueio do Deep Ink:** ao apagar a tela com o Deep Ink aberto, a tela do Deep Ink (logo, frase e créditos, em tons de cinza) aparece por cima do bloqueio do Android quando o aparelho é ligado de novo. Deslize ou toque para desbloquear (PIN ou digital, se houver) e voltar ao livro. O livro só aparece depois do desbloqueio. Pode ser desligada em *Deep Ink lock screen*.
- O botão Power continua funcionando como sempre: o Android não permite que apps o interceptem.

## Beta 5 — 2026-11-24

- **Transição de página como no Kindle:** ao virar a página, as letras da página antiga se desfazem em fragmentos enquanto as novas surgem, misturadas por um instante (três quadros rápidos). Pode ser desligada em *Page turn transition*.
- **Piscada cinza, não preta:** a piscada de atualização agora é um cinza médio com o texto invertido bem apagado, como no Kindle, e dura um pouco mais (cerca de 0,08 s) para ser percebida. Ela acontece junto com a transição.

## Beta 4 — 2026-11-24

- **Aba própria do Deep Ink no menu de cima:** o primeiro ícone (o "p" com a gota de tinta) reúne todas as opções do Deep Immersion, sem precisar entrar em Configurações.
- **Piscada mais leve e mais rápida:** em vez de inverter a tela (o que deixava as letras brancas e perfeitas), a página escurece pela metade por cerca de 0,05 s. As letras mantêm a textura.
- **Fantasmas removidos:** o rastro da página anterior ficava legível demais em áreas em branco e atrapalhava a leitura.

## Beta 3 — 2026-11-24

- **Piscada de atualização (o "carregar" do e-ink):** em viradas de página aleatórias, a tela pisca invertida por um instante antes da página nova. Frequência em *Page refresh flash*: Off, Rare (12–20 páginas), Normal (6–12, padrão) ou Frequent (2–5).
- **Fantasmas (ghosting):** um rastro leve da página anterior fica na tela até a próxima piscada. Intensidade em *Ghosting*, de 0 a 100% (padrão 40%).
- **Tom do papel de 1 a 5:** em *Paper shade*, do 1 (mais claro) ao 5 (mais escuro). Padrão 3, mais escuro que antes.
- *Paper tone* agora muda só a tonalidade: cinza e-ink, neutro ou quente.
- Resolução simulada padrão passou a ser **167 ppi**, a que funcionou melhor no LG F200.

## Beta 2 — 2026-11-24

- Ícone do Deep Ink corrigido: a variante do Android usada sobrepunha o ícone do KOReader.
- Deep Immersion **ligado por padrão**, com aviso na primeira abertura mostrando onde fica o menu.
- Nova opção de resolução simulada: **130 ppi (efeito forte)**, para telas de densidade mais baixa.

## Beta 1 — 2026-11-24

- Primeira versão do **Deep Immersion (DI)**, baseada no KOReader: resolução simulada (300, 220 ou 167 ppi), 4/8/16 tons de cinza com dithering, espalhamento da tinta nas bordas das letras, grão e tom do papel.
- Ação *Toggle Deep Immersion* para associar a um gesto e comparar com a tela normal.
- App próprio ("Deep-Ink"), que instala ao lado do KOReader, com pasta de dados separada.
