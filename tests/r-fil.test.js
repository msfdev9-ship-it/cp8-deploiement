'use strict';

const { test } = require('node:test');
const assert = require('node:assert/strict');

const ports = Object.freeze({
    sit: 8084,
    uat: 8085,
    prod: 8086,
});

const environment = process.env.R_FIL_ENV;
const mode = process.env.R_FIL_MODE ?? 'nominal';

if (!Object.hasOwn(ports, environment)) {
    throw new Error('R_FIL_ENV must be one of: sit, uat, prod.');
}

if (!['nominal', 'db-down'].includes(mode)) {
    throw new Error('R_FIL_MODE must be one of: nominal, db-down.');
}

const baseUrl = `http://127.0.0.1:${ports[environment]}`;
const scenarios = mode === 'nominal'
    ? [
        {
            name: 'home page returns HTTP 200 and the known contact',
            path: '/',
            status: 200,
            bodyAssertion(body) {
                assert.match(body, /claire\.martin@example\.com/);
            },
        },
        {
            name: 'health endpoint returns HTTP 200 and the expected count',
            path: '/sante.php',
            status: 200,
            bodyAssertion(body) {
                assert.equal(body.trim(), 'OK contacts=10');
            },
        },
    ]
    : [
        {
            name: 'home page returns a controlled HTTP 503',
            path: '/',
            status: 503,
        },
        {
            name: 'health endpoint returns a controlled HTTP 503',
            path: '/sante.php',
            status: 503,
        },
    ];

test(`${mode} HTTP contract for R-FIL ${environment}`, { timeout: 15_000 }, async (t) => {
    for (const scenario of scenarios) {
        await t.test(scenario.name, async () => {
            const response = await fetch(new URL(scenario.path, baseUrl), {
                redirect: 'manual',
                signal: AbortSignal.timeout(5_000),
            });
            const body = await response.text();

            assert.equal(
                response.status,
                scenario.status,
                `${scenario.path}: expected HTTP ${scenario.status}, received ${response.status}`
            );

            if (scenario.bodyAssertion) {
                scenario.bodyAssertion(body);
            }
        });
    }
});
