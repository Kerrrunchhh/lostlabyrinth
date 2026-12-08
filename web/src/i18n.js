// Loads the original language.txt files (KEY = "text") unchanged.

let table = {};

export async function loadLanguage(lang) {
  const res = await fetch(`../pb/languages/${lang}/language.txt`);
  if (!res.ok) throw new Error(`language ${lang} not found`);
  table = parseLanguage(await res.text());
}

export function parseLanguage(text) {
  const out = {};
  for (const line of text.split(/\r?\n/)) {
    const m = line.match(/^\s*([^#=\s][^=]*?)\s*=\s*"(.*)"\s*$/);
    if (m) out[m[1]] = m[2];
  }
  return out;
}

/** Translated text for a key; falls back to the key itself. */
export function t(key) {
  return table[key] ?? key;
}
