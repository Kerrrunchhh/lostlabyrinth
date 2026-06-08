static uint32_t word(unsigned char *w) {
	return w[0] | (w[1]<<8) | (w[2]<<16) | (w[3]<<24);
}

static ssize_t fullread(int fd, unsigned char *buf, size_t count) {
	size_t n = 0;
	ssize_t r = 0;
	while (n < count) {
		r = read(fd, buf + n, count - n);
		if (r < 0 && errno == EINTR)
			continue;
		if (r < 0)
			return r;
		if (r == 0)
			return n;
		n += r;
	}
	return n;
}

static unsigned char *packed;
static int packedsize;

static unsigned char *packp;
static uint64_t curword;
static int bitsleft;

static uint32_t getbits(int bits) {
	if (bits > bitsleft) {
		curword <<= 32;
		curword |= word(packp);
		packp += 4;
		bitsleft += 32;
	}
	bitsleft -= bits;
	return (curword >> bitsleft) & ((1 << bits) - 1);
}

static uint32_t decodegamma() {
	uint32_t w = 1;
	do {
		w = (w << 1) | getbits(1);
	} while (getbits(1));
	return w;
}

static int decode() {
	int indexbase = 8;
	int lastindex = 1;
	int minimumliteral = 0;
	int literalbits = 8;
	unsigned char *dest = packfile;

	bitsleft = 0;
	curword = 0;

	for (;;) {
		if (packp - packed > packedsize + 4)
			return 0;
		if (dest - packfile > packfilesize)
			return 0;
		if (getbits(1)) {
			/* 1 Literal */
			*dest++ = getbits(literalbits) + minimumliteral;
		} else if (getbits(1)) {
			/* 01 Normal phrase */
			int l;
			int g = decodegamma();
			if (g == 2) {
				/* 0100 repeated normal phrase */
				l = decodegamma();
			} else {
				lastindex = getbits(indexbase) | ((g-3) << indexbase);
				l = decodegamma();
				if (lastindex >= 0x10000)
					l += 3;
				else if (lastindex >= 0x37ff)
					l += 2;
				else if (lastindex >= 0x27f)
					l += 1;
				else if (lastindex <= 0x7f)
					l += 4;
			}
			if (dest - packfile < lastindex)
				return 0;
			if (dest - packfile + l > packfilesize)
				return 0;
			/* Unfortunately can't use memmove or memcpy here,
                         * because l > lastindex is allowed, and the
                         * overlapping copy should be handled in this
                         * specific way. */
			while (l--) {
				*dest = *(dest - lastindex);
				dest++;
			}
		} else if (getbits(1)) {
			int x = getbits(4);
			if (!x) {
				if (getbits(1)) {
					/* 00100001 Block sequence */
					do {
						int n;
						if (dest - packfile + 256 > packfilesize)
							return 0;
						for (n = 0; n < 256; n++) {
							*dest++ = getbits(8);
						}
					} while (getbits(1));
				} else if (getbits(1)) {
					/* 001000001 */
					literalbits = 8;
					minimumliteral = 0;
				} else {
					/* 001000000xxxxxxxx */
					literalbits = 7;
					minimumliteral = getbits(8);
				}
			} else if (x == 1) {
				/* 0010001 literal byte 00 */
				*dest++ = 0;
			} else {
				/* 001xxxx single byte match */
				if (dest - packfile < x-1)
					return 0;
				*dest = *(dest-(x-1));
				dest++;
			}
		} else {
			int x = getbits(7);
			int y = getbits(2);
			if (!x && !y) {
				/* 000000000000 done */
				return dest - packfile; /* decoded size */
			}
			if (x) {
				if (dest - packfile < x)
					return 0;
				if (dest - packfile + y+2 > packfilesize)
					return 0;
				/* 000xxxxxxxyy Short match */
				lastindex = x;
				y += 2;
				/* can't memmove, same reason as above */
			        while (y--) {
					*dest = *(dest - lastindex);
					dest++;
				}
			} else {
				/* 0000000000yybbbb New index base */
				indexbase = getbits(y+3);
			}
		}
	}
}

static int nextpack() {
	unsigned char sizes[8];
	if (packfd < 0)
		return 0;
	if (fullread(packfd, sizes, 8) < 8) {
		closepack();
		return 0;
	}
	packfilesize = word(sizes);
	packedsize = word(sizes + 4);
	if (packedsize > packfilesize) {
		closepack();
		return 0;
	}
	packfile = new unsigned char [packfilesize];
	if (packedsize == packfilesize) {  /* not compressed */
		if (fullread(packfd, packfile, packfilesize) < packfilesize) {
			closepack();
			return 0;
		}
		return 1;
	}
	packed = new unsigned char [packedsize];
	packp = packed + 10;
	if (packedsize < 14 ||
	    fullread(packfd, packed, packedsize) < packedsize ||
	    word(packed + 2) != packfilesize ||
	    packed[0] != 'J' || packed[1] != 'C' ||
	    decode() != packfilesize) {
		delete[] packed;
		closepack();
		return 0;
	}
	return 1;
}
