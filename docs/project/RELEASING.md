# Vydání nové verze APGE

**Kdy:** po každém nasazení nového `APGE.exe` na PC uživatele (pravidlo uživatele z 1. 12. 2026). Vydává se
**jen engine** – žádný zdrojový kód, projekty ani assety uživatele.

## 1. Připrav soubory (cloud)

```bash
# skript je v tomto repu (tools/release/) i na PC (tools/engine_build/release/); potřebuje makensis a zip
apt-get install -y nsis zip            # jednou za session
tools/release/make_release.sh <cesta k APGE.exe> <verze> <výstupní složka>
# → APGE-Setup-<verze>.exe, APGE-update.zip (APGE.exe + apge_version.txt), SHA256SUMS.txt
```

Verze `RRRR.MM.N` (např. `2026.12.3`); zjisti poslední vydanou (`git ls-remote --tags origin` nebo stránka
Releases) a zvyš N. Na PC zapiš stejné číslo do `apge_version.txt` vedle `APGE.exe`.

## 2. Zveřejni přes upload větev (automatizace v repu)

Release API není z cloudové session povolené, proto vydání dělá GitHub Actions
(`.github/workflows/publish-release.yml`): **push do větve `upload/<verze>`** se soubory ve složce `release/`
→ workflow vytvoří GitHub Release `v<verze>` s assety a upload větev smaže.

```bash
cd /home/claude/apge                         # klon eda9777cz-gif/apge (add_repo s access push)
git fetch --depth=1 origin main && git checkout -B upload/<verze> origin/main
mkdir -p release
cp <výstup>/* release/   # instalátor, APGE-update.zip (nebo jejich části *.partNN) a SHA256SUMS.txt
printf '<verze>' > release/VERSION
cat > release/NOTES.md <<'EOF'
Co je nového (stručně česky, z ADR této verze).
Instalace: stáhni APGE-Setup-<verze>.exe. Aktualizace: v enginu karta Tools → Check for updates.
EOF
git add release && git commit -m "Release <verze>"
git -c push.negotiate=true push -u origin upload/<verze>
```

Ověř: stránka Releases má `v<verze>` jako Latest s oběma soubory; `curl -s https://api.github.com/repos/eda9777cz-gif/apge/releases/latest`
vrací nový `tag_name`. Stará rozpracovaná (draft) vydání smaž.

## 3. Aktualizuj dokumentaci v repu

- `docs/project/` = zrcadlo `docs/` z PC (bez `_archiv`), `docs/HANDBOOK.md` sekce 11 (aktuální stav),
  `CHANGELOG.md` v kořeni repa (verze → seznam ADR).
- Commit do `main` (jen dokumentace a skripty vydávání).

## Když něco nejde

- Push odmítnut → Claude GitHub App není nainstalovaná na repo `apge` (github.com/apps/claude/installations/select_target)
  nebo GitHub není propojený s Claude (claude.ai → Customize → Connectors). Řekni to uživateli.
- Soubor > 100 MiB git nepřijme. Od ADR-440 (12. 12. 2026) `make_release.sh` dělí soubory nad 45 MB na části
  `<soubor>.part00`, `.part01` … a workflow je před `gh release create` spojí a ověří `sha256sum -c SHA256SUMS.txt`
  (selže-li kontrola, vydání nevznikne). Do vydání jdou celé soubory – instalátor a aktualizace se nemění.
  Velikost s Landrem: aktualizace ~102 MB, instalátor ~90 MB.
- Workflow selže → záložka Actions v repu; vydání jde dokončit i ručně na stránce Releases (uživatel přetáhne soubory).

## Grafika APGE před buildem v cloudu (ADR-475)
Cloudový strom Godotu nemá jistě aktuální brand. Před každým buildem vydání v cloudu: stáhnout z PC
`tools/engine_build/brand/` a `tools/engine_build/apply_apge_*.py`, spustit
`python3 apply_apge_brand.py <strom_godotu> <brand>` (smaže i starý prostředek ikony a vygenerované hlavičky), pak build.
Kontrola: ikona v exe = `brand/apge_icon.ico` (pefile), logo a splash uvnitř exe.
