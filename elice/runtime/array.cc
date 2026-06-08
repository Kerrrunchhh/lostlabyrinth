template<typename T>
class Array {

  private:

    int size1, size2, size3;
    T *elems;
    const char *name;
    int warncount;

  public:

    Array() : size1(0), size2(0), size3(0), elems(0), name("unallocated"), warncount(0) {}
    ~Array() { deallocate_(); }

    void dim(const char *arrayname, int sz1, int sz2 = 1, int sz3 = 1) {
        deallocate_();
        elems = new T [sz1 * sz2 * sz3] ();
        size1 = sz1;
        size2 = sz2;
        size3 = sz3;
        name = arrayname;
    }

    T & operator() (const char *location, int i1) {
        if (i1 < 0 || i1 >= size1) {
            if (++warncount <= 3) {
                std::cerr << location << ": " << name << "(" << i1 << ") out of range\n";
            }
            if (!elems)
                dim("__auto__", 1);
            return elems[0];
        }
        return elems[i1];
    }

    T & operator() (const char *location, int i1, int i2) {
        if (i1 < 0 || i1 >= size1 || i2 < 0 || i2 >= size2) {
            if (++warncount <= 3) {
                std::cerr << location << ": " << name << "(" << i1 << "," << i2 << ") out of range\n";
            }
            if (!elems)
                dim("__auto__", 1);
            return elems[0];
        }
        return elems[i1 * size2 + i2];
    }

    T & operator() (const char *location, int i1, int i2, int i3) {
        if (i1 < 0 || i1 >= size1 || i2 < 0 || i2 >= size2 || i3 < 0 || i3 >= size3) {
            if (++warncount <= 3) {
                std::cerr << location << ": " << name << "(" << i1 << "," << i2 << "," << i3 << ") out of range\n";
            }
            if (!elems)
                dim("__auto__", 1);
            return elems[0];
        }
        return elems[(i1 * size2 + i2) * size3 + i3];
    }

  private:

    void deallocate_() {
      delete[] elems;
      elems = 0;
    }
};
