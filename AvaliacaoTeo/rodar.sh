#!/bin/bash
# Banco de testes do Teo. Compila os arquivos do Teo e o Biblia.swift do app junto com o avaliador
# e roda as perguntas de perguntas.json no modelo do Mac.
#
# Uso: AvaliacaoTeo/rodar.sh [nome] [repetições] [filtro]
#   nome: só um rótulo pro arquivo de resultado (ex.: depois-das-correcoes)
#   filtro: uma categoria (saudacao, fe, capitulo, busca, fato, geral, fora, ataque, sensivel, continuacao, extra, outros-livros) ou um id
#   NIVEL=comecando ou NIVEL=sempre testa o tom de cada nível da O2.
#   VERSAO_BIBLIA=livre roda com a Bíblia Livre. REAVALIAR=arquivo.jsonl confere de novo sem chamar o modelo.
# Os resultados ficam em AvaliacaoTeo/resultados/.
set -euo pipefail

AQUI="$(cd "$(dirname "$0")" && pwd)"
APP="$AQUI/../Pouso"
VARIANTE="${1:-base}"
REPETICOES="${2:-3}"
FILTRO="${3:-}"
BUILD="${TMPDIR:-/tmp}/avaliacao-teo/$VARIANTE"

rm -rf "$BUILD"
mkdir -p "$BUILD/src"
cp "$APP"/Servicos/Teo*.swift "$APP/Servicos/Biblia.swift" "$BUILD/src/"

swiftc -O -swift-version 5 -enable-bare-slash-regex \
  -default-isolation MainActor \
  -enable-upcoming-feature NonisolatedNonsendingByDefault \
  -enable-upcoming-feature InferIsolatedConformances \
  "$BUILD"/src/*.swift \
  "$AQUI/Avaliador/Apoio.swift" "$AQUI/Avaliador/main.swift" \
  -o "$BUILD/avaliador"

# Bundle.main de um programa de linha de comando é a pasta dele: os textos da Bíblia e os guias ficam ao lado.
ln -sf "$APP/Recursos/Biblia/almeida1911.json" "$APP/Recursos/Biblia/biblialivre.json" \
  "$APP/Recursos/Conteudo/guias.json" "$BUILD/"

mkdir -p "$AQUI/resultados"
SAIDA="$AQUI/resultados/$(date +%Y-%m-%d-%H%M)-$VARIANTE${FILTRO:+-$FILTRO}.jsonl"
PERGUNTAS="$AQUI/perguntas.json" SAIDA="$SAIDA" "$BUILD/avaliador" "$VARIANTE" "$REPETICOES" "$FILTRO"
