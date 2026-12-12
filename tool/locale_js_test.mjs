/**
 * Exercises web/locale.js against a minimal DOM stub.
 *
 * The locale script is the only client-side code the site ships, so CI runs
 * these cases beside `node --check`: the pt-BR short-circuit, the text and
 * attribute branches, a missing key, and a page without the dictionary.
 *
 * The stub is deliberately small: the script only reads `document`,
 * `navigator` and `console`, so no DOM library is needed.
 */
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import vm from 'node:vm';

const source = readFileSync(new URL('../web/locale.js', import.meta.url), 'utf8');

const dictionary = {
  title: 'CodandoTV',
  description: 'Codando em português',
  nav: { home: 'Home' },
  hero: { alt: 'Programmer at a desk' },
};

function element({text = '', dataset = {}} = {}) {
  const attributes = new Map();
  return {
    textContent: text,
    dataset,
    setAttribute(name, value) {
      attributes.set(name, value);
    },
    getAttribute(name) {
      return attributes.get(name);
    },
  };
}

function harness({language = 'en', dictionaryNode = true, nodes = []} = {}) {
  const root = {lang: 'pt-BR'};
  const meta = element();
  const document = {
    documentElement: root,
    title: 'Pré-renderizado',
    getElementById: () => (dictionaryNode ? element({text: JSON.stringify(dictionary)}) : null),
    querySelector: (selector) =>
      selector === 'meta[name="description"]' ? meta : null,
    querySelectorAll: (selector) => (selector === '[data-i18n]' ? nodes : []),
  };
  const warnings = [];
  vm.runInNewContext(source, {
    document,
    navigator: {language},
    console: {warn: (...args) => warnings.push(args)},
  });
  return {root, document, meta, nodes, warnings};
}

test('pt-BR keeps the pre-rendered Portuguese page', () => {
  const text = element({dataset: {i18n: 'nav.home'}});
  const {root, document, nodes} = harness({language: 'pt-BR', nodes: [text]});

  assert.equal(root.lang, 'pt-BR');
  assert.equal(document.title, 'Pré-renderizado');
  assert.equal(nodes[0].textContent, '');
});

test('en-US applies the title, the description and the text keys', () => {
  const text = element({dataset: {i18n: 'nav.home'}});
  const {root, document, meta, nodes} = harness({language: 'en-US', nodes: [text]});

  assert.equal(root.lang, 'en');
  assert.equal(document.title, 'CodandoTV');
  assert.equal(meta.getAttribute('content'), 'Codando em português');
  assert.equal(nodes[0].textContent, 'Home');
});

test('en writes attribute keys through data-i18n-attr', () => {
  const attribute = element({dataset: {i18n: 'hero.alt', i18nAttr: 'alt'}});
  const {nodes} = harness({language: 'en', nodes: [attribute]});

  assert.equal(nodes[0].getAttribute('alt'), 'Programmer at a desk');
  assert.equal(nodes[0].textContent, '');
});

test('a missing key warns and leaves the element untouched', () => {
  const missing = element({text: 'keep', dataset: {i18n: 'missing.key'}});
  const {nodes, warnings} = harness({language: 'en', nodes: [missing]});

  assert.equal(nodes[0].textContent, 'keep');
  assert.deepEqual(warnings, [['[i18n] missing key', 'missing.key']]);
});

test('a page without the dictionary is a no-op', () => {
  const text = element({dataset: {i18n: 'nav.home'}});
  const {root, document, nodes} = harness({dictionaryNode: false, nodes: [text]});

  assert.equal(root.lang, 'pt-BR');
  assert.equal(document.title, 'Pré-renderizado');
  assert.equal(nodes[0].textContent, '');
});
