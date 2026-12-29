const test = require('node:test');
const assert = require('node:assert/strict');

const baseUrl = process.env.BASE_URL || 'http://127.0.0.1:8281';

async function lirePage() {
    const reponse = await fetch(baseUrl, {
        redirect: 'manual',
        signal: AbortSignal.timeout(5000),
        headers: { Connection: 'close' },
    });
    const corps = await reponse.text();
    return { statut: reponse.status, corps };
}

test('la page repond sur une instance web avec un compteur', async () => {
    const resultat = await lirePage();
    assert.equal(resultat.statut, 200);
    assert.match(resultat.corps, /^web[12]: Number of visits is: \d+/);
});

test('deux requetes consecutives augmentent exactement le compteur', async () => {
    const premier = await lirePage();
    const second = await lirePage();
    assert.equal(premier.statut, 200);
    assert.equal(second.statut, 200);
    const nombrePremier = Number(premier.corps.match(/is: (\d+)/)?.[1]);
    const nombreSecond = Number(second.corps.match(/is: (\d+)/)?.[1]);
    assert.equal(nombreSecond, nombrePremier + 1);
});

test('vingt requetes ont atteint les deux instances', async () => {
    const instances = new Set();
    for (let index = 0; index < 20; index += 1) {
        const resultat = await lirePage();
        assert.equal(resultat.statut, 200);
        const instance = resultat.corps.match(/^web([12]):/)?.[1];
        assert.ok(instance);
        instances.add(instance);
    }
    assert.deepEqual([...instances].sort(), ['1', '2']);
});
