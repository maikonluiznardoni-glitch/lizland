# LizLand 6.0 — Jardim das Estrelas

Protótipo independente em Godot 4.3+ (GDScript, renderer Compatibility). Não substitui o LizLand 5 online e usa salvamento separado. Esta primeira entrega é uma base de exploração, não a versão final nem um clone de Roblox.

## Abrir no computador
1. Instale Godot 4.3 ou superior, edição Standard (não precisa da versão .NET): https://godotengine.org/download/
2. Baixe a branch godot-v6 em ZIP e extraia.
3. Abra Godot, clique Importar e selecione v6/project.godot.
4. Clique em Executar (F6/F5, use F5 para a cena principal).

WASD ou setas: andar. Shift: correr. Espaço: pular. Q/R ou arrastar com botão direito: olhar. C: alternar primeira/terceira pessoa. E: interagir. No tablet: joystick, botões e arrastar para olhar.

## Conteúdo
Seis destinos, modelos de ambiente GLB Kenney (CC0), física CharacterBody3D, câmera SpringArm3D com colisão, oito cristais, trilha de saltos, visita aos locais, tesouro final e salvamento local. O botão Destinos teletransporta a personagem para o marco escolhido. O avatar padrão é o Mage de KayKit (CC0), com animações de repouso, caminhada, corrida e salto. A trilha sobe por cinco plataformas até o último cristal. No tablet, mantenha o joystick pressionado enquanto usa os outros botões.

## Minijogos

Abra **Destinos**, escolha um local e toque em **Interagir**. No teclado, use **E**. Cada atividade concede cinco estrelas na primeira conclusão e pode ser jogada novamente.

- **Minha casa** — mude a cor ou a posição de três móveis diferentes e toque em **Salvar quarto**.
- **Ateliê criativo** — escolha uma escultura, pinte cada parte e toque em **Assinar obra**. Use **Girar escultura** para ver a pintura de outro ângulo.
- **Jardim dos amigos** — alimente o cachorro Bolota, brinque com ele e dê banho até completar as três barras.
- **Vila das flores** — monte dois buquês, tocando nas flores na ordem indicada em cada pedido.

## Exportação web para iPad
Instale os templates de exportação correspondentes à versão do editor (Editor > Manage Export Templates). O preset Web usa Compatibility e thread única. Exporte em build/index.html e sirva toda a pasta por HTTP(S), incluindo os arquivos WASM/PCK. Não abra apenas index.html por file://. O Safari/iPad exige WebGL 2 e testes no dispositivo. A hospedagem nova deve usar subpasta ou endereço próprio; não substituir a versão 5 sem aprovação. Não há telemetria, anúncios, contas, chat ou compras.

## Validação
O fluxo da branch importa o projeto no Godot 4.3, verifica a inicialização e gera a exportação Web. Para validar no iPad, jogue no Safari em paisagem e confira a câmera, o joystick com os botões de ação, a trilha de saltos e a persistência do progresso após recarregar a página.