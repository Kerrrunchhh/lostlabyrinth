// Loads the original language.txt files (KEY = "text") unchanged.

let table = {};
let current = "german";

/** The language loaded last (a directory name of pb/languages) */
export const language = () => current;

// Texts the web version needs beyond the original's (other languages fall back to English)
const EXTRA = {
  german: { MESSAGE_DAMAGE_SUFFERED: "#p nimmt #d Schaden durch #m" },
  english: { MESSAGE_DAMAGE_SUFFERED: "#p takes #d damage from #m" },
};

export async function loadLanguage(lang, base = "../pb/languages") {
  const res = await fetch(`${base}/${lang}/language.txt`);
  if (!res.ok) throw new Error(`language ${lang} not found`);
  table = { ...(EXTRA[lang] ?? EXTRA.english), ...parseLanguage(await res.text()) };
  current = lang;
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
