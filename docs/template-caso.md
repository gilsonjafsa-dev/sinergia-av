# 📋 Template de caso — Sinergia AV

> Copie este arquivo para `disciplina/nome-do-caso/README.md` e preencha.
> O padrão da casa: **causa-raiz → passo a passo → script (quando dá)**.
> Referência de caso completo: [Soundcraft Ui24R — Código 52](../audio/soundcraft-ui24r-windows11-code52/).

**Nome da pasta:** `equipamento-ou-software` + `contexto` + `sintoma`, em kebab-case.
Ex.: `soundcraft-ui24r-windows11-code52`.

---

```markdown
# Equipamento/Software no Contexto — resolvendo o "Sintoma" de vez

> Uma ou duas linhas descrevendo o sintoma do jeito que a pessoa pesquisaria no Google.
> A promessa: está aqui o conserto.

**Resumo:** a causa-raiz em 3–4 linhas. O que está quebrado, por quê, e qual é a
correção definitiva (do fabricante) vs. a correção possível (a deste guia).

---

## ✅ Como corrigir (tempo estimado)

**Pré-requisitos:**
- Liste o que precisa estar pronto antes (BIOS, drivers, versões, permissões).

**Passo a passo:**
1. Cada passo numerado, com o comando exato em bloco de código quando houver.
2. O resultado esperado ao final ("Status OK", tela X, som saindo…).

**Desfazer:** como reverter, se aplicável.

> ⚠️ Avisos de recaída: situações em que o problema volta e o que fazer.

## 🧠 O que o script faz  *(se houver script)*

1. Explique cada ação do script em linguagem simples.
2. Deixe claro o que ele NÃO faz (não baixa nada, não desliga segurança global…).

## 🔒 Segurança e responsabilidade

- Riscos reais da correção e por que ela é mais segura que as alternativas.
- "Revise o script antes de rodar." · Use por sua conta e risco. Licença MIT.

---

## 🇺🇸 English (short)

Um parágrafo em inglês com sintoma, causa e correção, para alcance
internacional — com link para o material completo se houver.
```

---

## Checklist antes de publicar

- [ ] Testado em campo (não só em teoria).
- [ ] Título com os termos que a pessoa pesquisaria (equipamento + sintoma + código de erro).
- [ ] Script com `-Revert` ou seção "Desfazer".
- [ ] Resumo em inglês no final.
- [ ] Linha adicionada na tabela do README da disciplina **e** do README raiz.
