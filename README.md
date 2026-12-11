# FPGeniusA

Implementação do jogo Genius da Brinquedos Estrela (também conhecido como Simon fora do Brasil) de 2 jogadores na FPGA Altera Cyclone II (kit DE2), feito em SystemVerilog.

Projeto de Laboratório de Circuitos Lógicos (LCL), Universidade de Brasília (UnB), semestre 26.2.

- **Professor:** Dr. Marcelo Grandi Mandelli
- **Grupo:** B5

| Discente                                            | Módulo |
| --------------------------------------------------- | ------ |
| [Caio Fonseca](https://github.com/Caio-Fonseca-UnB) | A      |
| [Gian Gonçalves](https://github.com/Gian-dev1608)   | B      |
| [Gustavo Rocha](https://github.com/n0ky4)           | C      |

## Como funciona

Cada jogador tem uma vez de 60 s. O jogo mostra uma sequência de cores nos LEDs, com uma nota por cor, e o jogador repete apertando os botões. A cada acerto a pontuação sobe e uma nova cor é sorteada no fim da sequência. A vez termina quando o jogador erra ou o tempo acaba. No fim, o maior placar vence, e o recorde é mantido entre as partidas.

A sequência de cores é sorteada pseudo-aleatoriamente usando um módulo LFSR de 16 bits.

O projeto também conta com um tocador de música no buzzer, que toca uma música de vitória para o jogador vencedor, ou uma música de empate caso os dois jogadores tenham a mesma pontuação. A música do J1 é o hino do Internacional (em homenagem ao time do professor), a música do J2 é o hino do Grêmio, e a música de empate é surpresa xD.

| Controle                       | Função                         |
| ------------------------------ | ------------------------------ |
| `SW[0]`                        | Liga/Desliga                   |
| `SW[1]`                        | Reset (mantém o recorde)       |
| `SW[2]`                        | Início/Pausa                   |
| `KEY[0..3]` ou botões externos | Verde, vermelho, azul, amarelo |

## Como usar

1. Abrir o projeto no Quartus II 13.0 com `genius_top` como top-level.
2. Adicionar todos os arquivos desta pasta, incluindo `genius_config.svh` e `genius_top.sdc`.
3. Importar os pinos da DE2, compilar e programar a placa.

Os tempos, notas e opções (botões, debounce, música) ficam em `genius_config.svh`.

## Arquivos

| Arquivo              | Módulo | Descrição                                |
| -------------------- | ------ | ---------------------------------------- |
| `genius_top.sv`      | C      | Top-level, liga os pinos da DE2 ao jogo  |
| `genius.sv`          | C      | Integração dos módulos A, B e C          |
| `game_fsm.sv`        | C      | Máquina de estados do jogo               |
| `buzzer.sv`          | C      | Notas, bips e música no buzzer           |
| `music_player.sv`    | C      | Sequenciador das músicas                 |
| `music_rom.sv`       | C      | Seleciona a ROM da música                |
| `rom_hino_j1.sv`     | C      | Música da vitória do J1                  |
| `rom_hino_j2.sv`     | C      | Música da vitória do J2                  |
| `rom_hino_empate.sv` | C      | Música do empate                         |
| `tone_gen.sv`        | C      | Gerador de onda quadrada                 |
| `genius_top.sdc`     | C      | Restrição de clock (50 MHz)              |
| `io_time.sv`         | A      | Agrupa entradas, tempo e displays        |
| `input_cond.sv`      | A      | Sincroniza chaves e botões               |
| `key_debounce.sv`    | A      | Debounce dos botões                      |
| `clock_div.sv`       | A      | Ticks de tempo e ondas das notas         |
| `timer60.sv`         | A      | Cronômetro de 60 a 00                    |
| `display_driver.sv`  | A      | Controle dos 8 displays                  |
| `decoder7.sv`        | A      | Decodificador de 7 segmentos             |
| `game_data.sv`       | B      | Sequência, pontuação, recorde e vencedor |
| `lfsr16.sv`          | B      | Sorteio das cores                        |
| `ram.sv`             | B      | Memória da sequência                     |
| `bcd_counter2.sv`    | B      | Contador BCD da pontuação                |
| `genius_config.svh`  | Todos  | Constantes do projeto                    |

## Agradecimento

Agradecemos ao professor Marcelo Grandi Mandelli pelos ensinamentos na disciplina de Circuitos Lógicos e pelo suporte durante toda a disciplina de laboratório.
