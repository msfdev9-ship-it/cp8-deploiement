const test = require('node:test');
const assert = require('node:assert/strict');

const cible = process.env.R_FIL_ENV || 'sit';
const ports = { sit: 8084, uat: 8085, prod: 8086 };
if (!Object.hasOwn(ports, cible)) throw new Error('Cible R_FIL_ENV refusee.');

async function rechercher(terme) {
    const url = new URL(`http://127.0.0.1:${ports[cible]}/recherche.php`);
    url.searchParams.set('q', terme);
    const reponse = await fetch(url, {
        redirect: 'manual',
        signal: AbortSignal.timeout(5000),
    });
    return { statut: reponse.status, corps: await reponse.text() };
}

test('la recherche conserve son usage normal', async () => {
    const resultat = await rechercher('Mar');
    assert.equal(resultat.statut, 200);
    assert.match(resultat.corps, /claire\.martin@example\.com/);
});

test('une valeur contenant de la syntaxe SQL reste une donnee', async () => {
    const resultat = await rechercher("%' OR 1=1 -- -");
    assert.equal(resultat.statut, 200, 'Le contrat corrige traite cette valeur comme du texte.');
    assert.doesNotMatch(resultat.corps, /claire\.martin@example\.com/, 'La condition ne doit pas elargir la recherche.');
    assert.match(resultat.corps, /Aucun contact trouv(?:é|&eacute;)/i);
});
