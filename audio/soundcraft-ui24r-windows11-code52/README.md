# Soundcraft Ui24R no Windows 11 — corrigindo o "Código 52" de vez

> Sua **Soundcraft Ui24R / Signature MTK** não funciona como interface de áudio no Windows 11?
> Dá **Código 52 — "o Windows não pode verificar a assinatura digital"**? Está aqui o conserto.

**Resumo:** o driver USB da Soundcraft é de **2015 e não tem assinatura** que o kernel do Windows
moderno aceite. Resultado: Código 52. A correção definitiva é a HARMAN reassinar o driver — enquanto
isso não vem, este guia resolve **na sua máquina**, de forma permanente e **mais segura** que a
gambiarra do F7 (que desliga a segurança do sistema inteiro).

📄 Leia também a **[carta aberta à HARMAN (PT)](carta-aberta-harman-PT.md)** · **[open letter (EN)](open-letter-harman-EN.md)**

---

## ✅ Como corrigir (5 minutos, permanente)

**Pré-requisitos** (o script verifica e avisa):
- **Secure Boot OFF** na UEFI/BIOS.
- **Test signing ON** → no PowerShell **como administrador**: `bcdedit /set testsigning on` e reinicie.
  (Deixa a marca d'água "Modo de Teste" — é o preço da correção.)
- Driver **Multi-channel USB Audio** da Soundcraft já instalado.

**Rodar:**
1. Botão direito no PowerShell → **Executar como administrador**.
2. Na pasta onde salvou o script:
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\Fix-SoundcraftDriver.ps1
   ```
3. Pronto → **Status OK, Problema 0**. Reinicie uma vez para confirmar que persiste.

**Desfazer:** `... -File .\Fix-SoundcraftDriver.ps1 -Revert`

> ⚠️ Reinstalou/atualizou o driver da Soundcraft? Ele volta sem assinatura → **rode o script de novo**
> (reaproveita o mesmo certificado).

## 🧠 O que o script faz

1. Cria um **certificado de assinatura de código na sua própria máquina** (a chave nunca sai do seu PC).
2. Confia nesse certificado localmente (Raiz + Editores Confiáveis).
3. **Assina os arquivos `.sys` originais da HARMAN** já instalados — não baixa nem redistribui nada.
4. Reabilita o dispositivo.

A imposição de assinatura continua **ligada** para todo o resto do sistema — só este driver passa a ser
confiável. Por isso é mais seguro que desligar a verificação global (F7).

## 🔒 Segurança e responsabilidade

- O binário assinado é o **driver original da HARMAN**; só uma assinatura local é adicionada.
- Instalar um certificado próprio na Raiz Confiável é uma mudança de confiança — **revise o script antes de rodar**.
- Use por sua conta e risco. [Licença MIT](../../LICENSE).

---

## 🇺🇸 English (short)

Soundcraft Ui24R / Signature MTK failing on Windows 11 with **Code 52** ("Windows cannot verify the
digital signature")? The driver is unsigned and from 2015. Run **`Fix-SoundcraftDriver.ps1`** as admin
(needs Secure Boot OFF + Test signing ON). It creates a local code-signing cert and signs the **original
HARMAN `.sys` files already on your disk** — it does not redistribute any HARMAN software. Result:
**Status OK, Problem 0**, survives reboots. `-Revert` undoes it. Full write-up: [open letter](open-letter-harman-EN.md).
