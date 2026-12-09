# FerramentasBiblia

Pipeline editorial das duas versões da Bíblia do Pouso. **Não edite os JSONs
na mão** — rode o script e revise as exceções no topo dele.

```bash
python3 FerramentasBiblia/pipeline_biblia.py            # regenera e valida
python3 FerramentasBiblia/pipeline_biblia.py --so-validar  # só confere
```

## Fontes

- **Almeida 1911** (`Pouso/Recursos/Biblia/almeida1911.json`): Project
  Gutenberg #62383, domínio público. O app distribui o texto com **ortografia
  atualizada** (só grafia e acentuação; a tradução de 1911 não muda).
- **Bíblia Livre** (`Pouso/Recursos/Biblia/biblialivre.json`): eBible.org
  `porbr2018`, © Diego Santos, Mario Sérgio e Marco Teles, CC BY 3.0 Brasil.
  O crédito fica na tela de versão do app (`VersaoBiblia.swift`).
- **Guias por capítulo** (`Pouso/Recursos/Conteudo/guias.json`): conteúdo
  editorial próprio (títulos, falas do Teo, perguntas, contexto), hoje com
  João, Marcos, Atos e Salmos 1–30. O destaque de cada capítulo é extraído do
  texto da versão que a pessoa está lendo.

## O que o pipeline corrige

Bíblia Livre: chaves e notas embutidas, epílogos editoriais depois do
“Amém”, espaçamento de pontuação e realinhamento de versículos que a fonte
junta/separa (Marcos 5.18–19, Atos 28.29, 2 Coríntios 13). Almeida: resíduos
`- *` de hifenização e grafia antiga (`ph`, `th`, `pae`, `elle`, `logar`,
acentuação) via dicionário no próprio script.

A validação confere: 66 livros / 1.189 capítulos nas duas versões, mesmo
número de versículos por capítulo, nenhum versículo vazio ou com artefato
visível, e cobertura completa dos guias. Sem erros, ele imprime
`OK: nenhuma inconsistência encontrada.`
