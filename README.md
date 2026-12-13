# Extraction Zone — prototipo 0.14.1

Extraction shooter single-player, 3D, vista elevada, desenvolvido para Godot 4.x (renderizador Compatibility). Nome provisório.

## Abrir
Baixe o ZIP completo da branch main ou clone o repositorio. Nao ha instalador separado de modelos. Se estiver atualizando uma versao anterior a 0.10.1, extraia o novo ZIP sobre a pasta antiga com o Godot fechado (ou em uma nova pasta). O save em user:// nao e alterado.
1. Extraia a pasta inteira do ZIP.
2. No gerenciador de projetos do Godot 4, escolha Importar e selecione `project.godot`.
3. Aguarde a importação dos arquivos glTF e pressione F6 na cena principal ou F5 para executar o projeto.

Todos os 74 modelos agora fazem parte do repositorio, em `assets/`, extraidos do Toon Shooter Game Kit. Nenhum pacote externo é necessário. Os modelos sao CC0-1.0; veja assets/LICENSE.md e assets/manifest.json.

## Controles
- WASD: movimento
- Mouse: mira
- Botão esquerdo: disparar (segurar para fogo automático)
- Shift: correr (não atira enquanto corre)
- R: recarregar
- E: coletar item próximo
- H: usar kit médico
- Esc: abandonar expedição (perde saque)

## Ciclo
Inicie uma expedição no posto de comando, recolha suprimentos nas caixas e procure uma das duas áreas verdes ao norte. Permaneça nela cinco segundos. A extração preserva recursos e gera créditos para aprimorar o dano da arma. Morrer ou abandonar perde os recursos dessa expedição, mas não o progresso salvo. Desde a v0.4, armas avançadas e colete são arriscados na expedição; a AK inicial permanece gratuita. O saque extraído entra no depósito para venda ou recuperação de armas.

## Estrutura
- `scripts/main.gd`: mapa, UI, expedições, IA, saque, combate e persistência.
- `scripts/actor.gd`: personagem, movimento, animações e modelo da arma.
- `assets/`: glTF originais do pacote enviado.
- `main.tscn`: cena inicial.

O save local está em `user://extraction_zone.json`.

## Limites históricos da versão 0.1
Protótipo inicial: arma única com melhorias de dano, inventário de capacidade numérica (ainda sem slots), posto de comando por menu, IA com visão, audição e desvio básico de obstáculos. Não há navegação avançada, sistema de equipamento por slots, som ou multiplayer. A arma tem montagem visual inicial sem ajuste preciso ao esqueleto. O layout do mapa é fixo, com variação na distribuição de árvores, valores do saque e comportamento das patrulhas. Não foi executado no Godot neste ambiente; importação, animações e gameplay precisam de teste no editor.

## Versao 0.2
- Duas extracoes ao norte (poente e nascente), ambas com espera de cinco segundos.
- Limite de dez minutos por expedicao; saque perdido quando o tempo acaba.
- Contrato opcional: coletar tres caixas e extrair, com bonus de 75 creditos.
- Minimapa esquematico com jogador, estradas, postos e saidas; sem revelar inimigos.
- Roda do mouse ajusta o zoom. Correr consome vigor, que se recupera ao andar ou parar.
- Contagem de abates e resumo ao retornar. Save anterior continua compativel.
- Nota historica: a partir da v0.10.1, assets/ faz parte do repositorio publico.

Teste manual recomendado: inicie uma expedicao, verifique a roda do mouse, esgote o vigor, colete tres caixas, use qualquer uma das saidas, confira o bonus e reinicie o jogo para verificar o save. Em uma segunda expedicao, deixe o tempo acabar para conferir a perda do saque. Ainda nao houve execucao no motor neste ambiente.

### Atualizar no Windows
Feche o Godot e execute `atualizar.bat` na pasta do jogo. O script baixa somente o codigo publico da branch main, faz backup local do codigo anterior e preserva `assets/` e o save. O atualizador nao se sobrescreve durante a execucao. A partir da v0.10.1, baixe o ZIP completo do GitHub, que inclui os modelos.


## Versao 0.3
- Mochila de oito slots, com valor individual; TAB abre/fecha, teclas 1 a 8 selecionam, G larga. O tempo e a IA continuam ativos enquanto o painel esta aberto.
- Caixas de suprimentos contam para o contrato apenas se estiverem na mochila no momento da extracao. Largar e recolher a mesma caixa nao gera municao adicional.
- Inimigos deixam pecas ou AK recuperado para venda; esses itens nao contam como caixas de contrato. A extracao converte saque em creditos e recursos acumulados.
- AK inicial, SMG (180 creditos) e rifle de precisao (350 creditos) com capacidades, dano, alcance, cadencia e recargas diferentes. Selecione e desbloqueie no posto de comando.
- Colete desbloqueavel por 160 creditos, absorve ate metade do dano enquanto houver durabilidade (60 por expedicao). O cinto medico carrega ate tres kits.
- Desbloqueios e selecao de equipamento persistem no save anterior. Equipamentos desbloqueados nao sao perdidos ao morrer; saque da expedicao e perdido. Colete ainda nao possui modelo visual separado.
- Teste manual: preencher mochila, largar/recolher caixa, conferir municao e contrato; eliminar inimigo e recolher saque; extrair, comprar arma/colete, reiniciar, conferir persistencia e recarregar cada arma. A montagem das armas e o gameplay precisam de teste no Godot.

## Versao 0.4
- Deposito persistente de 32 slots. Saque extraido nao vira dinheiro automaticamente, exceto excedente por falta de espaco. Venda individual ou total no comerciante.
- Armas avancadas compradas ou recuperadas entram no estoque por unidade. A unidade levada e debitada no inicio da expedicao e devolvida apenas na extracao. AK gratuita evita bloqueio por falta de creditos.
- Inimigos usam AK, SMG ou rifle de precisao; armas recuperadas correspondem ao modelo usado. SMG e rifle recuperados podem ser incorporados ao estoque ou vendidos. AK recuperada pode ser vendida.
- Colete conserva durabilidade na extracao; e perdido na morte ou abandono quando equipado. Reparo custa 2 creditos por ponto. Arma de emergencia, municao e kit inicial continuam gratuitos; melhorias globais de dano persistem.
- Migracao de saves v0.3: cada arma avancada desbloqueada vira uma unidade; colete desbloqueado vira um colete de 60 pontos. Creditos e historico preservados.
- Teste manual: extrair itens, reiniciar, vender um item, recuperar arma, morrer equipado, conferir estoque e iniciar com AK; testar colete, dano, extracao e reparo; conferir save antigo e fechamento durante raid. Ainda nao executado no Godot.

## Versao 0.5
- Tres perfis de expedicao: Terminal de carga (6 inimigos), Perimetro militar (10) e Distrito industrial (8). Quatro setores por mapa; cada setor tem seu proprio modelo de distribuicao, rotacao e deslocamento. Posicoes de vias, caixas, patrulhas e arvores variam conforme uma seed local. Os dois pontos de extracao continuam ao norte e o spawn ao sudoeste.
- Cada setor tem um corredor central reservado ao saque e aos NPCs, com caixas de valores distintos conforme a area. Os mesmos assets do Toon Shooter sao reutilizados.
- Minimapa desenha as vias, setores e obstaculos reais definidos no layout. Nao revela saque ou inimigos. HUD e resumo exibem perfil e seed para diagnostico.
- Na base, escolher arma sem estoque bloqueia a partida ate comprar ou selecionar uma arma disponivel. O save continua na versao 4; nao exige reinicio do progresso.
- Teste headless (Godot 4, depois de importar assets): `godot --headless --path . --script scripts/tests/layout_test.gd`. Valida 100 seeds, contagens, determinismo, existencia de recursos e pontos livres de colisores planejados. Teste ainda nao executado neste ambiente. Verifique no editor a escala visual dos modelos, as rotas de IA e o enquadramento do minimapa.

## Versao 0.6
- Guardas (anel azul) e saqueadores (anel laranja) ocupam setores diferentes. Ambos sao hostis ao jogador e a faccao rival; aliados nao sao selecionados como alvos, mas disparos podem acertar aliados por colisao.
- IA separada em scripts/enemy_ai.gd: patrulha, investigacao de sons, busca por ultima posicao conhecida, combate e cobertura tentativa quando ferido. Visao exige distancia, arco frontal e raycast; sem perseguicao por coordenadas atuais de alvo invisivel. Contatos podem ser compartilhados entre aliados proximos.
- Baixas entre faccoes deixam saque recuperavel normalmente, mas nao contam como abates do jogador. Resumo registra baixas entre faccoes separadamente. Anéis usam geometria nativa, sem assets extras.
- Desvio de obstaculos com raycasts e memoria curta de direcao. Nao usa NavigationMesh: NPCs ainda podem ficar presos em geometrias complexas; cobertura depende de colisores e nao e garantida.
- Teste unitario de regras de faccao e memoria: `godot --headless --path . --script scripts/tests/enemy_ai_test.gd`. Teste manual: observar combate entre grupos, romper contato visual, provocar ruido, verificar busca e retorno a patrulha, conferir saque e contadores. Testes Godot ainda pendentes de execucao.

## Versao 0.7
- Ferimentos de jogo: impactos que passam pelo colete podem causar sangramento (ate 3 niveis, perda de vida a cada 2 segundos) ou lesao de mobilidade (velocidade reduzida em 30%, sem corrida). Efeitos probabilisticos e limitados ao jogador.
- H: kit medico (+45 vida, 2,5 s); B: bandagem (remove sangramento, 1,2 s); J: tala (remove lesao, 1,8 s). Movimento, disparo, abrir mochila ou dano direto cancelam o tratamento sem consumir o item; o consumo ocorre na conclusao. Sangramento continua durante tratamento. Cinto separado da mochila, limite de 3 por tipo; inicio de raid com 1 kit e 1 bandagem gratuitos. Talas precisam ser encontradas. Suprimentos medicos restantes e ferimentos nao persistem entre raids.
- Caixas com nomes variados (alimentos, ferramentas, eletronicos, suprimentos militares), continuam contando para contrato e rendem os valores anteriores. Usam os modelos existentes. Pontos medicos e parte dos inimigos mortos fornecem kits, bandagens e talas, com o mesmo modelo e etiquetas distintas. HUD mostra lesoes, quantidades e tratamento em curso; resumo mostra vida final.
- Teste unitario: `godot --headless --path . --script scripts/tests/medical_test.gd`. Teste manual: sofrer dano, observar sangramento, tentar tratamento andando, testar interrupcao por ataque, concluir bandagem/tala, testar coleta com cinto cheio e extracao. O motor nao esta instalado neste ambiente, portanto os testes ainda nao foram executados.

## Versao 0.8
- Aba Oficina no posto de comando. Um modulo opcional por expedicao, compativel com as tres armas: Capacidade (90 cr, carregador +30% arredondado para cima), Agilidade (110 cr, recarga -25%) ou Impacto (140 cr, dano de jogo +6). A interface mostra a previa da arma e os valores. Sao modificadores abstratos de gameplay, nao alteracoes reais ou representacao fisica dos acessorios.
- Modulos comprados ou recuperados no deposito ficam em estoque separado. O modulo equipado e debitado ao iniciar a raid e devolvido apenas na extracao; derrota ou encerramento do jogo durante a raid perde a unidade. A opcao Padrao e gratuita. Um modulo de saque adicional por mapa reutiliza o modelo de caixa de papelao existente; pode ser vendido ou incorporado na oficina.
- Save v5 com migracao automatica dos campos anteriores; modulos comecam vazios para saves antigos. O nivel global de dano anterior permanece. 
- Teste unitario: `godot --headless --path . --script scripts/tests/workshop_test.gd`. Teste manual: comprar e equipar, conferir atributos, extrair e morrer com modulo, recuperar item do deposito, reiniciar e conferir save. Testes do motor ainda pendentes.

## Correcao 0.8.1 — modelos ausentes
- Antes da v0.10.1, a branch publica continha somente codigo. Se o projeto foi baixado do GitHub sem os assets, o erro de Structure_1.gltf (ou outro modelo) ocorre na tentativa de iniciar uma raid.
- Extraia o pacote de reparo de assets fornecido na conversa na pasta que contem project.godot. Deve existir assets/Environment/glTF/Structure_1.gltf, alem de assets/Characters/glTF e assets/Guns/glTF. Nao coloque a pasta assets dentro de outra pasta assets. Abra o projeto no editor Godot 4 e aguarde a importacao.
- A verificacao previa lista os 24 modelos utilizados pelo jogo e impede iniciar a raid se algum arquivo estiver ausente ou nao importado. Mostra um dialogo com diagnostico antes de debitar armas, colete ou modulos. Nao altera saves existentes nem substitui modelos por caixas.
- Nota historica: a partir da v0.10.1, os modelos CC0 estao incluidos no repositorio. Teste no Godot pendente neste ambiente.

## Versao 0.9
- Contrato sorteado por expedicao: extrair 3 caixas (75 cr), extrair 150 cr em saque (100 cr), ou eliminar 3 inimigos pessoalmente e extrair (120 cr). Objetivos opcionais; nao pagam em derrota. HUD e resumo refletem o contrato atual.
- Dois eventos programados por raid, em ordem aleatoria: carga rara de 125 cr e reforcos de 2 NPCs de uma faccao existente. Primeiro evento entre 40 e 75 s; segundo 65 a 100 s depois. Eventos tentam pontos de estrada distantes do jogador, das extracoes e sem ocupacao/colisao. Se nenhum ponto serve, tentam novamente 10 s depois; nao ocorrem no ultimo minuto. Carga marcada no minimapa enquanto estiver no chao, com caixa ja existente. Nenhum novo asset.
- A verificacao de assets da 0.8.1 continua ativa. O save v5 nao muda. Teste unitario: `godot --headless --path . --script scripts/tests/raid_director_test.gd`. Teste manual: esperar os dois eventos, conferir colisoes, recolher carga, verificar contratos e bonus. Testes Godot pendentes de execucao.

## Versao 0.10 — movimentacao e feedback
- Os glTF Character_Soldier e Character_Enemy contem 14 meshes de armas ligados ao osso Index1.R, confirmados nos arquivos originais. O ator agora esconde todos os modelos embutidos exceto o selecionado, preservando a pose e a animacao da mao. Se o importador nao preservar um modelo nomeado, usa a montagem externa anterior como fallback. Sem alteracao de assets.
- Aceleracao e frenagem na movimentacao; parada imediata para mochila/tratamento, orientacao na direcao do movimento durante corrida e animacoes Walk/Walk_Shoot/Run_Gun em vez de correr sempre. Reacao breve a dano com HitReact.
- Reticula em tela durante a raid, branca normalmente e laranja quando o raycast atinge o cenario. Marcador de acerto e eliminacao, efeito de borda ao receber dano; cursor do sistema visivel na mochila e base. Camera inicial centralizada e acompanhamento suavizado independente da taxa de quadros da fisica. Sem novos modelos ou texturas.
- Save e regras de economia mantidos. Verificacao de modelos da v0.8.1 preservada. Teste manual: alternar as tres armas, confirmar somente um mesh visivel e alinhado durante caminhada/corrida/tiro, abrir mochila, conferir cursor, mover diagonalmente, observar camera, acertar NPC e obstaculo. Ainda nao executado no Godot.

## Versao 0.10.1 — integracao definitiva dos assets
- Todos os 74 glTF originais versionados em assets/; correspondencia verificada com o ZIP fornecido. Licenca CC0-1.0, credito e manifesto de hashes Git em assets/.
- Atualizador unico copia codigo e modelos, verifica hashes antes e depois da copia, e restaura backup em caso de falha. A versao antiga do .bat nao copia assets nem atualiza a si mesma: migre uma vez pelo ZIP completo do GitHub. Depois utilize o novo atualizar.bat. Teste Windows/Godot pendente.

## Versao 0.11 — ambientes distintos
- Quatro perfis base (terminal, perimetro militar, industria e bosque), todos usando os modelos CC0 ja versionados. Bosque inclui setores arborizados, estradas de terra mais estreitas e mais arvores. Minimap acompanha cores, larguras e vegetacao.
- Expansao opcional: bairro abandonado e ruinas, mais arvores de natureza. Para ativar, extraia `Extraction-Zone-assets-v011.zip` na raiz do projeto (pasta assets/complementary) e aguarde a importacao no Godot. Os modelos complementares nao estao publicados neste commit. O jogo so sorteia os perfis extras se todos os modelos requeridos estiverem importados; nao usa caixas de substituicao. O menu indica o estado. Modelos FBX sao ajustados por escala uniforme ao espaco reservado; construcoes possuem colisores solidos, sem interiores jogaveis nesta versao.
- Antes de debitar equipamento, valida os modelos planejados para a raid. Economia, controles, save v5, combate e IA existentes preservados. Teste de layout ampliado para 200 seeds. Testes Godot e materiais FBX ainda precisam ser executados no editor.

## Versao 0.12 — selecao de regioes e audio
- Posto de comando permite selecionar a regiao ou deixar aleatoria; informa inimigos iniciais, caixas, extracoes e duracao. Bairro e ruinas sao habilitados independentemente conforme os modelos importados; natureza complementar funciona independentemente dos outros pacotes. Sem alteracao do save.
- Audio opcional baseado nos arquivos originais CC0 Kenney Impact Sounds do pacote complementar, em `assets/complementary/impact_sounds/Audio/`. Passos do jogador dependem da distancia efetivamente percorrida e da superficie; impactos variam entre metal, madeira, generico e personagens. Coleta tem efeito proprio; 12 vozes simultaneas no maximo, volume por distancia, variacao de pitch. Sem audio inventado quando o pacote nao esta instalado. O pacote nao contem disparos: som de disparo ainda pendente. Toggle de audio no posto de comando, sem persistencia nesta versao.
- Corrigida centralizacao de modelos externos com origem deslocada. Caminhos conferidos contra o ZIP complementar; arquivos glTF e dependencias externas conferidos. Binarios complementares continuam fora do repositorio; extraia o ZIP na raiz e importe no Godot. Os testes foram ampliados, mas nao executados no motor neste ambiente.

## Versao 0.13 — resposta do combate
- Mira usa o plano na altura do raio de disparo, em vez do chao, para alinhar cursor e colisao. Camera inicial mais proxima. Sem mudanca de dano, cadencia ou economia.
- Efeitos visuais curtos por disparo: flash, tracador limitado pela colisao e particulas estilizadas de impacto. Reticula pulsa visualmente conforme a arma (nao altera precisao), e mostra o progresso da recarga.
- Aceleracao e frenagem do jogador mais rapidas. Animacoes de movimento usam deslocamento real, inclusive diante de obstaculos; menor blend. Recarga usa clipe original se o modelo o oferecer; sem clipe nao inventa animacao.
- NPCs verificam tres linhas para desviar, considerando a largura do corpo; mais alternativas de direcao. Ainda nao e navegacao global por NavMesh.
- Testes manuais necessarios: mirar em alvos nas quatro direcoes, conferir tiros contra parede, recarregar parado e andando, observar NPC passando por canto estreito e andar contra obstaculo. Nao executado no Godot neste ambiente.

## Versao 0.14 — navegacao de NPCs
- Grade A* de 87 por 87 celulas, reconstruida por expedicao com as dimensoes planejadas de props e troncos, margem de 0,55m e diagonais sem cortar cantos. Rotas recalculadas aproximadamente a cada 0,8s ou quando o destino muda; desvio local continua tratando personagens e colisoes reais. NPCs pausam entre patrulhas. Nao altera visao, memoria, combate ou saves.
- Teste `godot --headless --path . --script scripts/tests/navigation_test.gd` verifica desvio de parede e conectividade em 48 layouts. Grade usa footprints conservadores, nao NavMesh nem interior de predios. Testes do motor ainda pendentes.

### Validacao automatizada
O workflow `Godot validation` importa os modelos, verifica erros de script, executa os testes em `scripts/tests/` e inicia a cena principal em modo headless com Godot 4.4.1. Consulte a aba Actions. Nao substitui teste visual, de controles ou dos assets complementares opcionais.

## Versao 0.14.1 — correcao de navegacao
- Primeiro CI: importacao e testes de faccao/memoria, layout e medicina passaram; teste de navegacao relatou 177 falhas. A grade era reutilizada sem invalidar o estado de celulas solidas. Agora cada build cria uma nova grade. Teste de regressao confirma que obstaculo anterior nao permanece ao reconstruir.
- Antes de debitar equipamento, valida conectividade de spawn, extracoes, NPCs e suprimentos; tenta ate seis seeds, mantendo o perfil escolhido. Se nenhuma serve, retorna ao menu sem perda. Corrigido temporizador de rota em repouso e recuperacao de patrulha sem rota.
- Novo teste de integracao abre uma raid real, aguarda 90 frames de fisica, verifica NPCs e saque e retorna ao posto. Usa save isolado. Ainda aguarda resultado da nova execucao CI; nao afirma que os testes passaram.
