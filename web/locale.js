/**
 * Applies the English content when the browser language is not pt-BR.
 *
 * The Portuguese page is pre-rendered. This is the only JavaScript the site
 * ships; library tabs, animations and GitHub stars never touch the client.
 */
(() => {
  try {
    const node = document.getElementById('site-locale-en');
    if (!node) {
      return;
    }

    const dictionary = JSON.parse(node.textContent);
    const language = navigator.language === 'pt-BR' ? 'pt-BR' : 'en';
    document.documentElement.lang = language;

    if (language === 'pt-BR') {
      return;
    }

    if (typeof dictionary.title === 'string') {
      document.title = dictionary.title;
    }

    if (typeof dictionary.description === 'string') {
      const description = document.querySelector('meta[name="description"]');
      if (description) {
        description.setAttribute('content', dictionary.description);
      }
    }

    const resolve = (path) => path
      .split('.')
      .reduce((value, key) => (value == null ? value : value[key]), dictionary);

    for (const element of document.querySelectorAll('[data-i18n]')) {
      const key = element.dataset.i18n;
      const value = resolve(key);

      if (typeof value !== 'string') {
        console.warn('[i18n] missing key', key);
        continue;
      }

      const attribute = element.dataset.i18nAttr;
      if (attribute) {
        element.setAttribute(attribute, value);
      } else {
        element.textContent = value;
      }
    }
  } catch (error) {
    console.warn('[i18n] could not apply the English content', error);
  }
})();
