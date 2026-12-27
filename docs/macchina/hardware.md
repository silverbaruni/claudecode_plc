# Hardware

> Compilare solo la parte della piattaforma scelta in [project.md](../project.md).

## OpenPLC

| Voce | Valore |
|------|--------|
| Versione OpenPLC Editor | TODO (provato con 4.4.1) |
| Versione OpenPLC Runtime | TODO (provato con v4.4.1) |
| Indirizzo del Runtime | 127.0.0.1 (Docker) |

Le sezioni seguenti riguardano **solo Siemens TIA Portal**.

## Software

| Voce | Valore |
|------|--------|
| Versione TIA Portal | TODO (es. V19) |
| Versione Openness | TODO (deve coincidere con TIA) |
| PLCSIM / PLCSIM Advanced | TODO |

## PLC

| Voce | Valore |
|------|--------|
| CPU | TODO (es. CPU 1516F-3 PN/DP) |
| Codice articolo (MLFB) | TODO |
| Firmware | TODO |
| CPU F (safety) | Sì / No — se sì, vedi [guardrails.md](../../guardrails.md) |
| Accesso ottimizzato ai blocchi | Sì (standard aziendale) |

## Schede I/O

| Rack / Slot | Modulo | Codice articolo | Indirizzi | Note |
|-------------|--------|-----------------|-----------|------|
| 0 / 2 | TODO (es. DI 32x24VDC HF) | TODO | %I0.0–%I3.7 | |
| 0 / 3 | TODO (es. DQ 32x24VDC/0.5A HF) | TODO | %Q0.0–%Q3.7 | |
| 0 / 4 | TODO (es. AI 8xU/I/RTD/TC ST) | TODO | %IW64–%IW78 | |
| — | Moduli F (F-DI / F-DQ) | TODO | | Solo riferimento |

## Rete

| Dispositivo | Nome PROFINET | Indirizzo IP | Note |
|-------------|---------------|--------------|------|
| PLC | TODO | TODO | |
| HMI | TODO | TODO | |
| Periferia decentrata (ET 200SP) | TODO | TODO | |

## HMI

| Voce | Valore |
|------|--------|
| Pannello | TODO (es. TP1200 Comfort / Unified MTP1200) |
| Runtime | TODO (WinCC Comfort/Advanced o WinCC Unified) |
| Gestione allarmi | Allarmi discreti su word (vedi `FB_Allarmi`) |
