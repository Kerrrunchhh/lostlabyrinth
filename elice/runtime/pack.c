static ssize_t fullwrite(int fd, unsigned char *buf, size_t count) {
	size_t n = 0;
	while (n < count) {
		ssize_t r = write(fd, buf + n, count - n);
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

static int copyfds(int out_fd, int in_fd, size_t count) {
	unsigned char buf[32768];
	size_t n = 0;
	ssize_t r, r2, maxread;
	while (n < count) {
		if (n + sizeof(buf) <= count) {
			maxread = sizeof(buf);
		} else {
			maxread = count - n;
		}
		r = read(in_fd, buf, maxread);
		if (r < 0 && errno == EINTR)
			continue;
		if (r < 0)
			return r;
		if (r == 0)
			return n;
		r2 = fullwrite(out_fd, buf, r);
		if (r2 < 0)
			return r2;
		if (r2 == 0)
			return n;
		n += r;
	}
	return n;
}

static int putword(int fd, uint32_t w) {
	unsigned char s[4];

	s[0] = w;
	s[1] = w >> 8;
	s[2] = w >> 16;
	s[3] = w >> 24;
	return fullwrite(fd, s, 4) == 4;
}

static int addpackfile(const char *name) {
	int fromfd;
	struct stat statbuf;
	int r;

	if (packfd < 0)
		return 0;
	fromfd = open(name, O_RDONLY);
	if (fromfd < 0)
		return 0;
	/* Get file size */
	if (fstat(fromfd, &statbuf) < 0) {
		close(fromfd);
		return 0;
	}

	/* Go to end to add new file */
	lseek(packfd, 0, SEEK_END);

	/* Store without compression, so compressed and uncompressed sizes
	 * will be the same. */
	putword(packfd, statbuf.st_size);
	putword(packfd, statbuf.st_size);

	r = copyfds(packfd, fromfd, statbuf.st_size);
	close(fromfd);
	if (r != statbuf.st_size)
		return 0;
	return 1;
}
