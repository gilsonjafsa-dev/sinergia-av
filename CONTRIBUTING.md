# 🤝 Como contribuir

Este repositório reúne correções **testadas em campo** para produção audiovisual.
Contribuições são bem-vindas — o filtro é um só: **funcionou de verdade?**

## Tem um problema sem solução?

Abra uma [issue](https://github.com/gilsonjafsa-dev/sinergia-av/issues) descrevendo:
equipamento/software, versão, sintoma exato (código de erro ajuda muito) e o que já tentou.

## Quer publicar uma correção?

1. Faça um fork e crie a pasta do caso na disciplina certa
   (`audio/`, `video/` ou `transmissao/`).
2. Siga o **[template de caso](docs/template-caso.md)** — causa-raiz, passo a passo,
   script quando der, e o checklist do final.
3. Abra um pull request contando onde e como testou.

## Regras da casa

- **Português primeiro**, com resumo em inglês para alcance.
- **Nada de redistribuir binários de terceiros** (drivers, instaladores) — o guia
  ensina a corrigir o que a pessoa já tem instalado.
- Scripts sempre com forma de **desfazer** (`-Revert` ou seção "Desfazer").
- Seja honesto sobre riscos: se a correção mexe em segurança do sistema, diga.

Licença [MIT](LICENSE) — ao contribuir, você concorda em licenciar sob os mesmos termos.
