// usage: node scenes.mjs <outdir> scene1,scene2,...
import { launch, openLab, sleep, cmd } from './lib.mjs';
import fs from 'fs';
const [outdir, names] = [process.argv[2], (process.argv[3] || 'notebook').split(',')];
fs.mkdirSync(outdir, { recursive: true });
const { browser, page } = await launch(1600, 1000);
const shot = async n => { await sleep(600); await page.screenshot({ path: `${outdir}/${n}.png` }); console.log('shot', n); };
const ev = (f, ...a) => page.evaluate(f, ...a);
const closeAll = async () => { await page.keyboard.press('Escape'); await cmd(page, 'docmanager:save-all').catch(() => {}); await sleep(600); await cmd(page, 'application:close-all').catch(() => {}); await sleep(500); };
const openNb = async () => { await cmd(page, 'docmanager:open', { path: 'demo.ipynb' }); await page.waitForSelector('.jp-NotebookPanel .jp-Cell', { timeout: 60000 }); await sleep(3500); };
const clickText = async (sel, text) => { const h = await page.evaluateHandle((sel, text) => [...document.querySelectorAll(sel)].find(e => e.textContent.trim() === text), sel, text); await h.asElement().click(); };
const cellAt = i => page.$$('.jp-NotebookPanel:not(.lm-mod-hidden) .jp-Notebook .jp-Cell').then(a => a[i]);
const scrollToCell = async i => { await ev(i => document.querySelectorAll('.jp-NotebookPanel:not(.lm-mod-hidden) .jp-Cell')[i].scrollIntoView({ block: 'start' }), i); await sleep(800); };

await openLab(page);
await ev(() => window.jupyterapp.shell.activateById('filebrowser'));
const S = {
  async notebook() { await openNb(); await (await cellAt(0)).click({ offset: { x: 30, y: 20 } }); await shot('notebook'); },
  async nb_code() { await openNb(); await scrollToCell(1); const c = await cellAt(2); await c.click({ offset: { x: 30, y: 10 } }); await shot('nb_code_selected'); await (await page.$$('.jp-CodeCell .cm-content'))[0].click(); await page.keyboard.press('End'); await shot('nb_code_edit'); },
  async nb_outputs() { await openNb(); await scrollToCell(3); await shot('nb_out_stream'); await scrollToCell(4); await shot('nb_out_df'); await scrollToCell(5); await shot('nb_out_plot'); await scrollToCell(6); await shot('nb_out_widgets'); await scrollToCell(7); await shot('nb_out_error'); await scrollToCell(8); await shot('nb_out_scroll'); },
  async nb_end() { await openNb(); await scrollToCell(9); await shot('nb_raw'); },
  async menu() { await openNb(); await clickText('.lm-MenuBar-itemLabel', 'File'); await shot('menu_file'); await page.keyboard.press('ArrowRight'); await page.keyboard.press('ArrowRight'); await page.keyboard.press('ArrowRight'); await shot('menu_view'); await page.keyboard.press('Escape'); },
  async ctx() { await openNb(); await scrollToCell(1); const c = await cellAt(1); const b = await c.boundingBox(); await page.mouse.click(b.x + 400, b.y + 60, { button: 'right' }); await shot('ctx_cell'); await page.keyboard.press('Escape'); const f = await page.$('.jp-DirListing-item'); await f.click({ button: 'right' }); await shot('ctx_file'); await page.keyboard.press('Escape'); },
  async palette() { await openNb(); await cmd(page, 'apputils:activate-command-palette'); await sleep(800); await page.keyboard.type('notebook'); await shot('palette'); },
  async dialog() { await openNb(); cmd(page, 'docmanager:rename'); await sleep(1200); await shot('dialog_rename'); await page.keyboard.press('Escape'); await sleep(400); cmd(page, 'help:about'); await sleep(1200); await shot('dialog_about'); await page.keyboard.press('Escape'); },
  async dialog2() { await openNb(); cmd(page, 'notebook:restart-kernel'); await sleep(1500); await shot('dialog_restart'); await page.keyboard.press('Escape'); },
  async settings() { await cmd(page, 'settingeditor:open'); await sleep(3500); await shot('settings'); await page.keyboard.type('terminal'); await sleep(1500); await shot('settings_search'); },
  async terminal() { await cmd(page, 'terminal:create-new'); await sleep(5000); await page.keyboard.type('ls --color=always -la / | head -12; echo -e "\\e[31mred \\e[32mgreen \\e[33myellow \\e[34mblue \\e[35mmagenta \\e[36mcyan\\e[0m"; echo "Nerd:   󰊢  "\n'); await sleep(2000); await shot('terminal'); },
  async console() { await cmd(page, 'console:create', { activate: true, kernelPreference: { name: 'python3' } }); await sleep(7000); await page.keyboard.type('import math\nprint(math.pi)\n'); await page.keyboard.down('Shift'); await page.keyboard.press('Enter'); await page.keyboard.up('Shift'); await sleep(2500); await page.keyboard.type('1/0'); await page.keyboard.down('Shift'); await page.keyboard.press('Enter'); await page.keyboard.up('Shift'); await sleep(2500); await shot('console'); },
  async editor() { await cmd(page, 'docmanager:open', { path: 'sample.py', factory: 'Editor' }); await sleep(4000); await shot('editor_py'); await page.keyboard.down('Control'); await page.keyboard.press('f'); await page.keyboard.up('Control'); await sleep(500); await page.keyboard.type('async'); await sleep(800); await shot('editor_search'); },
  async mdfile() { await cmd(page, 'docmanager:open', { path: 'notes.md', factory: 'Editor' }); await sleep(2500); await cmd(page, 'markdownviewer:open', { path: 'notes.md' }); await sleep(3000); await shot('md_viewer'); },
  async viewers() { await cmd(page, 'docmanager:open', { path: 'data.csv' }); await sleep(3500); await shot('csv'); await cmd(page, 'docmanager:open', { path: 'config.json', factory: 'JSON' }).catch(() => {}); await sleep(3000); await shot('json'); },
  async launcher() { await cmd(page, 'launcher:create'); await sleep(2000); await shot('launcher'); },
  async sidebars() { for (const id of ['jp-running-sessions', 'table-of-contents', 'extensionmanager.main-view', 'command-palette']) { if (id === 'table-of-contents') await openNb(); await ev(id => window.jupyterapp.shell.activateById(id), id); await sleep(1500); await shot('sb_' + id.replace(/\W/g, '_')); } await ev(() => window.jupyterapp.shell.activateById('jp-property-inspector')); await sleep(1500); await shot('sb_inspector'); },
  async search() { await openNb(); await (await cellAt(0)).click({ offset: { x: 30, y: 20 } }); await page.keyboard.down('Control'); await page.keyboard.press('f'); await page.keyboard.up('Control'); await sleep(500); await page.keyboard.type('the'); await sleep(1500); await shot('nb_search'); },
  async complete() { await openNb(); await scrollToCell(1); await (await page.$$('.jp-CodeCell .cm-content'))[0].click(); await page.keyboard.down('Control'); await page.keyboard.press('End'); await page.keyboard.up('Control'); await page.keyboard.type('\nmath.'); await page.keyboard.press('Tab'); await sleep(2500); await shot('completer'); await page.keyboard.press('Escape'); await page.keyboard.type('hypot(');  await page.keyboard.down('Shift'); await page.keyboard.press('Tab'); await page.keyboard.up('Shift'); await sleep(2500); await shot('tooltip'); },
  async widgets() { await openNb(); await cmd(page, 'notebook:run-all-cells'); await sleep(14000); await scrollToCell(5); await shot('widgets_live'); },
  async terminal2() { await cmd(page, 'terminal:create-new'); await sleep(4500); await page.keyboard.type('bash --norc\n'); await sleep(1200); await page.keyboard.type('export PYXTERM_DIMENSIONS=1; source ' + process.env.JUPYTER_CONFIG_DIR + '/nthx-terminal.sh\n'); await sleep(800); await page.keyboard.type('clear; ls --color=always / | head -6; printf "\\e[31mred \\e[32mgreen \\e[33myellow \\e[34mblue \\e[35mmagenta \\e[36mcyan\\e[0m \\e[1;31mbold-red\\e[0m\\n"; printf "\\ue725 \\uf015 \\uf07b \\uf121 \\U000f02a2 nerd glyphs\\n"\n'); await sleep(2000); await shot('terminal_osc'); },
  async hover() { await openNb(); const t = await page.$('.jp-NotebookPanel-toolbar .jp-ToolbarButtonComponent'); await t.hover(); await sleep(500); await shot('hover_toolbar'); const items = await page.$$('.jp-DirListing-item'); await items[2].hover(); await sleep(300); await shot('hover_file'); },
};
for (const n of names) { try { await S[n](); } catch (e) { console.log('SCENE FAIL', n, e.message.slice(0, 160)); } await closeAll(); }
await browser.close();
