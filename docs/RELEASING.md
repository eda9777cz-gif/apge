# Vydání nové verze APGE

**Kdy:** po každém nasazení nového `APGE.exe` na PC uživatele (pravidlo uživatele z 1. 12. 2026). Vydává se
**jen engine** – žádný zdrojový kód, projekty ani assety uživatele.

## 1. Připrav soubory (cloud)

**Před buildem** (ADR-388): zapiš číslo vydání do `tools/engine_build/apge_native/module/apge_release_version.gen.h`
(`#define APGE_RELEASE_VERSION "<verze>"`) – verze se zabuduje do APGE.exe, takže aktualizace nehlásí starou verzi,
ani když se `apge_version.txt` nepřepíše.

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
cp <výstup>/APGE-Setup-<verze>.exe <výstup>/APGE-update.zip <výstup>/SHA256SUMS.txt release/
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
- Soubor > 100 MB → GitHub ho nepřijme; `APGE-update.zip` (~73 MB) a instalátor (~62 MB) jsou pod limitem.
- Workflow selže → záložka Actions v repu; vydání jde dokončit i ručně na stránce Releases (uživatel přetáhne soubory).
