// Image loading. Sheets are loaded straight from the game's pb/tiles/ folder.

export const images = {};

function loadImage(src) {
  return new Promise((resolve, reject) => {
    const img = new Image();
    img.onload = () => resolve(img);
    img.onerror = () => reject(new Error(`failed to load ${src}`));
    img.src = src;
  });
}

/**
 * Copy of an image with black made transparent (DisplayTransparentSprite).
 * @param limit channels below it count as black: the spell and projectile pictures have dark seams around
 *   their black (8); the NPC tiles (trainers, mercenaries) are full of near-black pixels that must stay (1)
 */
function keyBlack(img, limit = 8) {
  const c = document.createElement("canvas");
  c.width = img.width;
  c.height = img.height;
  const ctx = c.getContext("2d");
  ctx.drawImage(img, 0, 0);
  const data = ctx.getImageData(0, 0, c.width, c.height);
  const px = data.data;
  for (let i = 0; i < px.length; i += 4) if (px[i] < limit && px[i + 1] < limit && px[i + 2] < limit) px[i + 3] = 0;
  ctx.putImageData(data, 0, 0);
  return c;
}

export async function loadAssets() {
  const list = {
    tiles: "../pb/tiles/tiles.png",
    characters: "../pb/tiles/characters.png",
    projectiles: "../pb/tiles/projektile.png",
    items: "../pb/tiles/items.png",
    spells: "../pb/tiles/spells.png",
    curses: "../pb/tiles/negative_effect.png",
    body: "../pb/tiles/body.png",
    shapes: "../pb/tiles/monsteranim.png",
    animations: "../pb/tiles/animationen.png",   // heal, drain life, whirlwind
    fx: "../pb/tiles/fx.png",                     // eating, drinking
    swing: "../pb/tiles/swing.png",               // sweeping attack
    stars: "../pb/tiles/stars.png",               // the glimmer of a teleporter (Sternchen)   // the chicken and the shapes of the players (PlayerSpriteMacro)
  };
  await Promise.all(
    Object.entries(list).map(async ([name, src]) => (images[name] = await loadImage(src)))
  );
  images.tiles = keyBlack(images.tiles, 1);   // DrawTile: DisplayTransparentSprite, e.g. gold lies on the floor
  images.projectiles = keyBlack(images.projectiles);
  images.items = keyBlack(images.items);
  images.spells = keyBlack(images.spells);
  images.curses = keyBlack(images.curses);
  images.body = keyBlack(images.body);
  images.shapes = keyBlack(images.shapes, 1);
  for (const k of ["animations", "fx", "swing", "stars"]) images[k] = keyBlack(images[k]);     // the adventurer of the backpack screen (DrawInventoryCharacter)
}

// Monster sprites: loaded on first use from pb/monsters*/<name>/<image>, scaled to 32x32 per tile
// like LoadOneMonster (ResizeImage), black is transparent (DisplayTransparentSprite).
const monsterSprites = new Map();

/** Canvas with the monster's picture, or null while it is still loading. */
export function monsterSprite(info) {
  let entry = monsterSprites.get(info.image);
  if (!entry) {
    entry = { canvas: null };
    monsterSprites.set(info.image, entry);
    loadImage(`../pb/${info.image}`).then((img) => {
      const key = keyBlack(img);

      const c = document.createElement("canvas");
      c.width = 32 * info.size[0];
      c.height = 32 * info.size[1];
      const ctx = c.getContext("2d");
      ctx.imageSmoothingQuality = "high";
      ctx.drawImage(key, 0, 0, c.width, c.height);
      entry.canvas = c;
    }).catch((err) => console.warn(err.message));
  }
  return entry.canvas;
}
