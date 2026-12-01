# LizLand 6.0 — Jardim das Estrelas

Protótipo independente em Godot 4.3+ (GDScript, renderer Compatibility). Não substitui o LizLand 5 online e usa salvamento separado. Esta primeira entrega é uma base de exploração, não a versão final nem um clone de Roblox.

## Abrir no computador
1. Instale Godot 4.3 ou superior, edição Standard (não precisa da versão .NET): https://godotengine.org/download/
2. Baixe a branch godot-v6 em ZIP e extraia.
3. Abra Godot, clique Importar e selecione v6/project.godot.
4. Clique em Executar (F6/F5, use F5 para a cena principal).

WASD ou setas: andar. Shift: correr. Espaço: pular. Q/R ou arrastar com botão direito: olhar. C: alternar primeira/terceira pessoa. E: interagir. No tablet: joystick, botões e arrastar para olhar.

## Conteúdo
Seis destinos, modelos de ambiente GLB Kenney (CC0), física CharacterBody3D, câmera SpringArm3D com colisão, oito cristais, trilha de saltos, visita aos locais, tesouro final e salvamento local. Os locais inicialmente são marcos do cenário, não minijogos completos. O botão Destinos teletransporta a personagem para o marco escolhido. O modelo do avatar padrão é provisório; o script opcional tools/fetch_character.py importa o personagem Mage CC0 de KayKit. A aparência final e o conjunto de animações ainda precisam de seleção e testes.

## Exportação web para iPad
Instale os templates de exportação correspondentes à versão do editor (Editor > Manage Export Templates). O preset Web usa Compatibility e thread única. Exporte em build/index.html e sirva toda a pasta por HTTP(S), incluindo os arquivos WASM/PCK. Não abra apenas index.html por file://. O Safari/iPad exige WebGL 2 e testes no dispositivo. A hospedagem nova deve usar subpasta ou endereço próprio; não substituir a versão 5 sem aprovação. Não há telemetria, anúncios, contas, chat ou compras.

## Testes pendentes
Abrir/importar no Godot, verificar erros de GDScript, renderização e controles, conferir alcance da trilha e colisões dos modelos, testar exportação Web no Safari do iPad. O projeto não foi executado no motor durante a criação. Selecione os modelos finais e só depois recrie os jogos da v5.
