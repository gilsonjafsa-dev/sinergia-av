<!-- Versão em português da carta aberta. Versão em inglês: open-letter-harman-EN.md -->

# Finalmente: sua Soundcraft Ui24R funcionando como interface de áudio no Windows 11 (fim do Código 52)

### Nunca foi o Windows — sempre foi a HARMan. E o conserto definitivo custa a eles uns US$ 450.

Soundcraft Ui24R / Signature MTK no Windows 11, "Código 52 — o Windows não pode verificar a assinatura digital", o dispositivo não funciona como interface de áudio para gravação multipista? Aqui está a correção rápida — e por que a HARMAN poderia acabar com isso para todo mundo por cerca de US$ 450, mas não faz, há anos.

---

## ✅ Conserte sua máquina (5 minutos, permanente, sobrevive a reboots)

O conselho popular — entrar na Inicialização Avançada, apertar F7, "Desabilitar a Imposição de Assinatura de Driver" — desliga a segurança do seu SO INTEIRO e reseta a CADA boot. Pule isso. Em vez disso, assine SÓ o driver da Soundcraft, com uma chave gerada no seu próprio PC.

Requisitos: Secure Boot OFF (UEFI) + Test signing ON (bcdedit /set testsigning on → deixa marca d'água "Modo de Teste").

Rode o Fix-SoundcraftDriver.ps1 como admin:
    powershell -ExecutionPolicy Bypass -File .\Fix-SoundcraftDriver.ps1
Ele cria um certificado local, assina os arquivos .sys ORIGINAIS da HARMAN que já estão no seu disco, e reabilita o dispositivo → Status OK, Problema 0. O -Revert desfaz. Rode de novo após qualquer atualização de driver.

> Ainda é uma gambiarra (você refaz por PC, por atualização). A ÚNICA correção real é a HARMAN assinar o driver. Continue lendo.

---

## 🧨 Por que a culpa é da HARMAN, não do Windows

O Windows está fazendo o trabalho dele. O driver é sem assinatura e de 2015. Confira em qualquer máquina afetada:

| Arquivo | Status |
|---|---|
| SoundcraftUSBAudio*.cat | Válido, assinante "Harman Music Group Inc." — 2015 |
| SoundcraftUSBAudio_x64.sys / ...ks_x64.sys | NÃO ASSINADO |

pnputil /enum-drivers → 3.20.0.0, 09/03/2015, Atributos: Legacy. O Windows moderno rejeita esse catálogo velho para kernel-mode, e os .sys não têm assinatura própria → Código 52. É 100% reproduzível, não "alguns usuários". O erro tem o nome deles — o dano (harm) é da HARMan.

## 💸 A correção real custa a eles mais ou menos um cabo XLR por ano

A HARMAN só precisa passar o driver QUE JÁ EXISTE pelo attestation signing da Microsoft: um certificado EV (~US$ 450/ano) + a conta Partner Center que eles já têm. Sem recompilar, sem mudar código. Isso conserta permanentemente para TODO dono de Ui24R / MTK — sem Modo de Teste, sem scripts.

> Se US$ 450 é o impasse, a gente faz vaquinha. Imagine a manchete: "Usuários da Soundcraft passam o chapéu para comprar o certificado que o fabricante se recusa a comprar." Meio brincando.

## 📢 O que você pode fazer

- Vote / compartilhe para a HARMAN não poder chamar de reclamação de minoria.
- Mande e-mail pra HARMAN: "Por favor, façam attestation signing do driver USB do Ui24R/MTK — Código 52 no Windows 11."
- Comente que a correção funcionou + sua versão do Windows.

Renovem o certificado. Assinem o driver. Lancem. Ou um cara do Brasil continua fazendo o trabalho de vocês.

---

🇧🇷 Causa-raiz, correção e redação por um dono de Ui24R brasileiro / arquiteto de software. Um conglomerado bilionário não se deu ao trabalho; um cara com uma mesa e um terminal deu. Afirma fatos verificáveis + opinião; o script assina apenas os seus próprios arquivos instalados e não redistribui nenhum software da HARMAN.
