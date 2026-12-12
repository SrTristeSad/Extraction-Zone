# Extraction Zone — prototipo 0.2

Extraction shooter single-player, 3D, vista elevada, desenvolvido para Godot 4.x (renderizador Compatibility). Nome provisório.

## Abrir
1. Extraia a pasta inteira do ZIP.
2. No gerenciador de projetos do Godot 4, escolha Importar e selecione `project.godot`.
3. Aguarde a importação dos arquivos glTF e pressione F6 na cena principal ou F5 para executar o projeto.

Todos os modelos necessários já estão na pasta `assets/`, extraídos do Toon Shooter Game Kit fornecido. Nenhum pacote externo é necessário. A licença de redistribuição comercial deve ser confirmada pelo titular dos assets antes de publicar.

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
Inicie uma expedição no posto de comando, recolha suprimentos nas caixas e procure uma das duas áreas verdes ao norte. Permaneça nela cinco segundos. A extração preserva recursos e gera créditos para aprimorar o dano da arma. Morrer ou abandonar perde os recursos dessa expedição, mas não o progresso salvo. O equipamento inicial é reabastecido gratuitamente em cada partida.

## Estrutura
- `scripts/main.gd`: mapa, UI, expedições, IA, saque, combate e persistência.
- `scripts/actor.gd`: personagem, movimento, animações e modelo da arma.
- `assets/`: glTF originais do pacote enviado.
- `main.tscn`: cena inicial.

O save local está em `user://extraction_zone.json`.

## Limites da versão
Protótipo inicial: arma única com melhorias de dano, inventário de capacidade numérica (ainda sem slots), posto de comando por menu, IA com visão, audição e desvio básico de obstáculos. Não há navegação avançada, sistema de equipamento por slots, som ou multiplayer. A arma tem montagem visual inicial sem ajuste preciso ao esqueleto. O layout do mapa é fixo, com variação na distribuição de árvores, valores do saque e comportamento das patrulhas. Não foi executado no Godot neste ambiente; importação, animações e gameplay precisam de teste no editor.

## Versao 0.2
- Duas extracoes ao norte (poente e nascente), ambas com espera de cinco segundos.
- Limite de dez minutos por expedicao; saque perdido quando o tempo acaba.
- Contrato opcional: coletar tres caixas e extrair, com bonus de 75 creditos.
- Minimapa esquematico com jogador, estradas, postos e saidas; sem revelar inimigos.
- Roda do mouse ajusta o zoom. Correr consome vigor, que se recupera ao andar ou parar.
- Contagem de abates e resumo ao retornar. Save anterior continua compativel.
- O diretorio assets/ fica local e nao deve ser enviado ao repositorio publico.

Teste manual recomendado: inicie uma expedicao, verifique a roda do mouse, esgote o vigor, colete tres caixas, use qualquer uma das saidas, confira o bonus e reinicie o jogo para verificar o save. Em uma segunda expedicao, deixe o tempo acabar para conferir a perda do saque. Ainda nao houve execucao no motor neste ambiente.

### Atualizar no Windows
Feche o Godot e execute `atualizar.bat` na pasta do jogo. O script baixa somente o codigo publico da branch main, faz backup local do codigo anterior e preserva `assets/` e o save. O atualizador nao se sobrescreve durante a execucao. Para uma instalacao nova, use o ZIP completo fornecido nesta conversa; o GitHub nao inclui os modelos.
