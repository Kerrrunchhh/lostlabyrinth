// Talks to the PHP API (server/api.php).

const API = "server/api.php";

export class ApiError extends Error {}

export async function api(action, data = {}, token = "") {
  const res = await fetch(API, {
    method: "POST",
    headers: { "Content-Type": "application/json", ...(token ? { "X-Player-Token": token } : {}) },
    body: JSON.stringify({ action, ...data }),
  });
  let body;
  try {
    body = await res.json();
  } catch {
    throw new ApiError(`Server antwortet nicht korrekt (HTTP ${res.status})`);
  }
  if (!res.ok) throw new ApiError(body.error || `HTTP ${res.status}`);
  return body;
}

// Tokens are kept per game code, so a reload resumes the same character.
export const tokens = {
  get: (code) => localStorage.getItem(`lostlaby:token:${code}`),
  set: (code, token) => localStorage.setItem(`lostlaby:token:${code}`, token),
  remove: (code) => localStorage.removeItem(`lostlaby:token:${code}`),
};
