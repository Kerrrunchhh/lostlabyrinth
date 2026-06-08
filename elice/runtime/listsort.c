/*
 * Define ordering functions for all the types needed
 */

typedef int (*ordered_fn)(ListElement *, ListElement*, int);

template <typename T>
static int e_asc(ListElement *elem1, ListElement *elem2, int offset) {
    T *e1 = reinterpret_cast<T *>(reinterpret_cast<char *>(elem1+1)+offset);
    T *e2 = reinterpret_cast<T *>(reinterpret_cast<char *>(elem2+1)+offset);
    return (*e1) <= (*e2);
}

template <typename T>
static int e_desc(ListElement *elem1, ListElement *elem2, int offset) {
    T *e1 = reinterpret_cast<T *>(reinterpret_cast<char *>(elem1+1)+offset);
    T *e2 = reinterpret_cast<T *>(reinterpret_cast<char *>(elem2+1)+offset);
    return (*e1) >= (*e2);
}

static int e_asc_cistring(ListElement *elem1, ListElement *elem2, int offset) {
    std::string *e1 = reinterpret_cast<std::string *>(reinterpret_cast<char *>(elem1+1)+offset);
    std::string *e2 = reinterpret_cast<std::string *>(reinterpret_cast<char *>(elem2+1)+offset);
    size_t upto = e1->length() < e2->length() ? e1->length() : e2->length();
    for (size_t i = 0; i < upto; i++) {
        if (tolower((*e1)[i]) < tolower((*e2)[i]))
            return 1;
        if (tolower((*e1)[i]) > tolower((*e2)[i]))
            return 0;
    }
    return e1->length() <= e2->length();
}

static int e_desc_cistring(ListElement *elem1, ListElement *elem2, int offset) {
    std::string *e1 = reinterpret_cast<std::string *>(reinterpret_cast<char *>(elem1+1)+offset);
    std::string *e2 = reinterpret_cast<std::string *>(reinterpret_cast<char *>(elem2+1)+offset);
    size_t upto = e1->length() < e2->length() ? e1->length() : e2->length();
    for (size_t i = 0; i < upto; i++) {
        if (tolower((*e1)[i]) > tolower((*e2)[i]))
            return 1;
        if (tolower((*e1)[i]) < tolower((*e2)[i]))
            return 0;
    }
    return e1->length() >= e2->length();
}

/* These are in the order of the PB_Sort_ constants */
static ordered_fn comparators_asc[] = {
    &e_asc<int8_t>, &e_asc<int16_t>, &e_asc<int32_t>,
    &e_asc<std::string>, &e_asc<float>, &e_asc<double>,
    &e_asc<int64_t>, &e_asc<uint8_t>, &e_asc<intptr_t>,
    &e_asc<uint8_t>, &e_asc<uint16_t>
};
static ordered_fn comparators_desc[] = {
    &e_desc<int8_t>, &e_desc<int16_t>, &e_desc<int32_t>,
    &e_desc<std::string>, &e_desc<float>, &e_desc<double>,
    &e_desc<int64_t>, &e_desc<uint8_t>, &e_desc<intptr_t>,
    &e_desc<uint8_t>, &e_desc<uint16_t>
};
/* For PB_Sort_String, indexed by option value */
static ordered_fn comparators_string[] = {
    &e_asc<std::string>, &e_desc<std::string>,
    &e_asc_cistring, &e_desc_cistring
};

/* opt = 0: ascending; opt = 1: descending;
 * opt = 2: case-insensitive asc; opt = 3: case-insensitive desc */
static ordered_fn comparator(int pb_sort, int opt) {
    if (pb_sort < 0 || pb_sort > 7)
        return 0;
    if (opt < 0 || opt > 3)
        return 0;
    if (pb_sort == 3)
        return comparators_string[opt];
    if  (opt == 0 || opt == 2)
        return comparators_asc[pb_sort];
    else
        return comparators_desc[pb_sort];
}

class SortedList {
  public:
    ListElement *root;
    ListElement *last;
    int length;
    ordered_fn ordered_p;
    int offset;
    SortedList(ordered_fn ordered_p, int offset)
      : root(), last(), length(), ordered_p(ordered_p), offset(offset) {};

    void clear() {
        this->root = 0;
        this->last = 0;
        this->length = 0;
    }

    void append(ListElement *first, ListElement *last, int length) {
        if (!this->root)
            this->root = first;
        first->prev = this->last;
        if (this->last)
            this->last->next = first;
        this->last = last;
        last->next = 0;
        this->length += length;
    }

    void append_one(ListElement *e) {
        if (!this->root)
            this->root = e;
        e->prev = this->last;
        if (this->last)
            this->last->next = e;
        this->last = e;
        e->next = 0;
        this->length += 1;
    }

    void insert_first(ListElement *e) {
        e->prev = 0;
        e->next = this->root;
        if (this->root)
            this->root->prev = e;
        this->root = e;
        if (!this->last)
            this->last = e;
        this->length += 1;
    }

    void insert_after(ListElement *p, ListElement *e) {
        e->prev = p;
        e->next = p->next;
        p->next = e;
        if (this->last == p)
            this->last = e;
        this->length += 1;
    }

    /* Put e in sorted location in list. Start checking from end of list
     * in order to keep a stable sort */
    void insert_sort(ListElement *e) {
        ListElement *p = this->last;
        while (p && !this->ordered_p(p, e, this->offset)) {
            p = p->prev;
        }
        if (!p)
            this->insert_first(e);
        else
            this->insert_after(p, e);
    }

    /* Take up to n elements from 'start' list and sort them into this list */
    ListElement *gobble_n(ListElement *start, int count) {
        ListElement *p = start;
        for (int i = 0; p && i < count; i++) {
            ListElement *n = p->next;
            this->insert_sort(p);
            p = n;
        }
        return p;
    }

    /* Take the elements from the start of 'start' list that can be
     * appended to this list without reordering */
    ListElement *gobble_more(ListElement *start) {
        if (!this->last && start) {
            ListElement *e = start;
            start = start->next;
            this->insert_first(e);
        }
        if (!start || !this->ordered_p(this->last, start, this->offset))
            return start;
        int count = 1;
        ListElement *p = start;
        while (p->next && this->ordered_p(p, p->next, this->offset)) {
            p = p->next;
            count += 1;
        }
        ListElement *n = p->next;
        this->append(start, p, count);
        return n;
    }

    /* Merge other list into this list. Destructive of other list. */
    void merge(SortedList &l1) {
        SortedList l2(*this);
        this->clear();
        /* Fast merge of already-ordered lists */
        if (this->ordered_p(l1.last, l2.root, this->offset)) {
            this->append(l1.root, l1.last, l1.length);
            this->append(l2.root, l2.last, l2.length);
            return;
        }
        ListElement *p1 = l1.root;
        ListElement *p2 = l2.root;
        ListElement *n;
        while (p1 && p2) {
            if (this->ordered_p(p1, p2, this->offset)) {
                n = p1->next;
                this->append_one(p1);
                p1 = n;
                l1.length -= 1;
            } else {
                n = p2->next;
                this->append_one(p2);
                p2 = n;
                l2.length -= 1;
            }
        }
        if (p1)
            this->append(p1, l1.last, l1.length);
        if (p2)
            this->append(p2, l2.last, l2.length);
    }

};

static void listsort(LinkedList& list, ordered_fn ordered_p, int offset) {
    std::stack<SortedList> stack;
    SortedList current(ordered_p, offset);
    ListElement *p = list.root;

    /* Natural merge sort variation:
     * Split the list into small chunks, sort each chunk with insertion sort
     * The chunks are at least 8 elements long, and are then extended
     * with whatever part of the list is ordered already.
     * Push the chunks onto a stack, and merge chunks with the top of the
     * stack when they are of similar size.
     * With some care in the helper functions, this approach is a stable
     * sort (it does not reorder already-ordered elements in the list)
     * and it is fast on already-ordered lists.
     */
    for (;;) {
        p = current.gobble_n(p, 8);
        p = current.gobble_more(p);
        if (!p)
            break;
        while (!stack.empty() && current.length * 2 > stack.top().length) {
            current.merge(stack.top());
            stack.pop();
        }
        stack.push(current);
        current.clear();
    }

    while (!stack.empty()) {
        current.merge(stack.top());
        stack.pop();
    }
    list.root = current.root;
    list.last = current.last;
    list.index = LISTINDEX_INVALID;
    return;
}
