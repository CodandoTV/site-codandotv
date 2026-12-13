/// Attributes that mark an element for client-side translation.
///
/// The value is a dot path into `assets/content/en.json`. When [attribute] is
/// omitted, `locale.js` replaces the element's text content; otherwise it
/// replaces that attribute (`alt`, `title`, `aria-label`).
Map<String, String> i18n(String key, {String? attribute}) => {
  'data-i18n': key,
  if (attribute != null) 'data-i18n-attr': attribute,
};
