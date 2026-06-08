static void putpixel(SDL_Surface *surface, int x, int y, uint32_t color) {
	if (x < 0 || y < 0 || x > surface->w || y > surface->h)
		return;

	switch (surface->format->BytesPerPixel) {
	case 1:
		((uint8_t *)surface->pixels)[x + y * surface->pitch] = color;
		break;
	case 2:
		((uint16_t *)surface->pixels)[x + y * surface->pitch/2] = color;
		break;
	case 4:
		((uint32_t *)surface->pixels)[x + y * surface->pitch/4] = color;
		break;
	}
}

static void linedraw(int x, int y, int dx, int dy, Uint32 color) {
	int i, j;

	SDL_LockSurface(screen);

	if (abs(dx) > abs(dy)) {
		/* Normalize dx positive */
		if (dx < 0) {
			x += dx;
			y += dy;
			dx = -dx;
			dy = -dy;
		}
		j = 0;
		for (i = 0; i < dx; i++) {
			putpixel(screen, x + i, y, color);
			j += abs(dy);
			if (j >= dx) {
				j -= dx;
				y += dy > 0 ? 1 : -1;
			}
		}
	} else {
		/* Normalize dy positive */
		if (dy < 0) {
			x += dx;
			y += dy;
			dx = -dx;
			dy = -dy;
		}
		j = 0;
		for (i = 0; i < dy; i++) {
			putpixel(screen, x, y + i, color);
			j += abs(dx);
			if (j >= dy) {
				j -= dy;
				x += dx > 0 ? 1 : -1;
			}
		}
	}

	SDL_UnlockSurface(screen);
}

static void circledraw(int x, int y, int r, Uint32 color) {
	int i,j,r2;

	SDL_LockSurface(screen);
	for (i = x-r; i <= x+r; i++) {
		putpixel(screen, i, y, color);
	}
	for (j = 1; j <= r; j++) {
		r2 = sqrt(r*r - j*j + .5);
		for (i = x-r2; i <= x+r2; i++) {
                        putpixel(screen, i, y+j, color);
 		        putpixel(screen, i, y-j, color);
		}
		                        
	}

	SDL_UnlockSurface(screen);
}
