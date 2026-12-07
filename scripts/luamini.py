"""A tiny Lua 5.1 subset interpreter, standard library only.

It runs the addon's data files (Library*.lua, Retail*.lua, Forever*.lua) so
the check scripts can compare what each TOC registers without needing a Lua
install. It covers the syntax those files use: locals, functions, tables,
if/for/while, string concatenation and a few library calls. It is not a
general Lua implementation and never touches the file system.
"""

import re

KEYWORDS = {
    "and", "break", "do", "else", "elseif", "end", "false", "for", "function",
    "if", "in", "local", "nil", "not", "or", "repeat", "return", "then",
    "true", "until", "while",
}
SYMBOLS = [
    "...", "..", "==", "~=", "<=", ">=", "<", ">", "=", "(", ")", "{", "}",
    "[", "]", ";", ":", ",", ".", "+", "-", "*", "/", "%", "^", "#",
]
ESCAPES = {"n": "\n", "t": "\t", "r": "\r", "a": "\a", "b": "\b", "f": "\f",
           "v": "\v", "\\": "\\", '"': '"', "'": "'", "\n": "\n"}


class LuaError(Exception):
    pass


# ---------------------------------------------------------------- lexer

def _long_bracket(src, i):
    """If src[i:] opens a long bracket, return (level, index after it)."""
    m = re.compile(r"\[(=*)\[").match(src, i)
    if not m:
        return None
    return len(m.group(1)), m.end()


def tokenize(src, name="?"):
    toks = []
    i, n, line = 0, len(src), 1
    while i < n:
        c = src[i]
        if c == "\n":
            line += 1
            i += 1
            continue
        if c in " \t\r":
            i += 1
            continue
        if src.startswith("--", i):
            lb = _long_bracket(src, i + 2)
            if lb:
                close = "]" + "=" * lb[0] + "]"
                j = src.find(close, lb[1])
                if j < 0:
                    raise LuaError(f"{name}:{line}: unfinished long comment")
                line += src.count("\n", i, j)
                i = j + len(close)
            else:
                j = src.find("\n", i)
                i = n if j < 0 else j
            continue
        lb = _long_bracket(src, i) if c == "[" else None
        if lb:
            close = "]" + "=" * lb[0] + "]"
            j = src.find(close, lb[1])
            if j < 0:
                raise LuaError(f"{name}:{line}: unfinished long string")
            start = lb[1]
            if src.startswith("\r\n", start):
                start += 2
            elif src.startswith("\n", start):
                start += 1
            toks.append(("str", src[start:j], line))
            line += src.count("\n", i, j)
            i = j + len(close)
            continue
        if c in "\"'":
            j, buf = i + 1, []
            while True:
                if j >= n or src[j] == "\n":
                    raise LuaError(f"{name}:{line}: unfinished string")
                ch = src[j]
                if ch == c:
                    break
                if ch == "\\":
                    nx = src[j + 1]
                    if nx in ESCAPES:
                        buf.append(ESCAPES[nx])
                        j += 2
                    elif nx.isdigit():
                        m = re.compile(r"\d{1,3}").match(src, j + 1)
                        buf.append(chr(int(m.group())))
                        j = m.end()
                    else:
                        raise LuaError(f"{name}:{line}: bad escape \\{nx}")
                    continue
                buf.append(ch)
                j += 1
            toks.append(("str", "".join(buf), line))
            i = j + 1
            continue
        m = re.compile(r"0[xX][0-9a-fA-F]+|\d+\.?\d*(?:[eE][+-]?\d+)?|\.\d+(?:[eE][+-]?\d+)?").match(src, i)
        if m:
            text = m.group()
            num = int(text, 16) if text[:2].lower() == "0x" else float(text)
            if isinstance(num, float) and num.is_integer():
                num = int(num)
            toks.append(("num", num, line))
            i = m.end()
            continue
        m = re.compile(r"[A-Za-z_][A-Za-z0-9_]*").match(src, i)
        if m:
            word = m.group()
            toks.append(("kw" if word in KEYWORDS else "name", word, line))
            i = m.end()
            continue
        for sym in SYMBOLS:
            if src.startswith(sym, i):
                toks.append(("op", sym, line))
                i += len(sym)
                break
        else:
            raise LuaError(f"{name}:{line}: unexpected character {c!r}")
    toks.append(("eof", None, line))
    return toks


# ---------------------------------------------------------------- parser

BINARY = {
    "or": (1, 1), "and": (2, 2),
    "<": (3, 3), ">": (3, 3), "<=": (3, 3), ">=": (3, 3), "~=": (3, 3), "==": (3, 3),
    "..": (9, 8),  # right associative
    "+": (10, 10), "-": (10, 10),
    "*": (11, 11), "/": (11, 11), "%": (11, 11),
    "^": (14, 13),  # right associative, binds tighter than unary
}
UNARY_PRIORITY = 12


class Parser:
    def __init__(self, toks, name):
        self.toks, self.pos, self.name = toks, 0, name

    def peek(self, k=0):
        return self.toks[self.pos + k]

    def check(self, kind, value=None):
        t = self.peek()
        return t[0] == kind and (value is None or t[1] == value)

    def accept(self, kind, value=None):
        if self.check(kind, value):
            self.pos += 1
            return True
        return False

    def expect(self, kind, value=None):
        t = self.peek()
        if not self.check(kind, value):
            raise LuaError(f"{self.name}:{t[2]}: expected {value or kind}, got {t[1]!r}")
        self.pos += 1
        return t[1]

    def block(self):
        stmts = []
        while True:
            t = self.peek()
            if t[0] == "eof" or (t[0] == "kw" and t[1] in ("end", "else", "elseif", "until")):
                return stmts
            if t[0] == "kw" and t[1] == "return":
                self.pos += 1
                exprs = []
                if not (self.check("eof") or self.check("op", ";") or
                        (self.peek()[0] == "kw" and self.peek()[1] in ("end", "else", "elseif", "until"))):
                    exprs = self.exprlist()
                self.accept("op", ";")
                stmts.append(("return", exprs))
                return stmts
            stmts.append(self.statement())
            self.accept("op", ";")

    def statement(self):
        t = self.peek()
        line = t[2]
        if t[0] == "kw":
            w = t[1]
            if w == "local":
                self.pos += 1
                if self.accept("kw", "function"):
                    name = self.expect("name")
                    return ("localfunc", name, self.funcbody(), line)
                names = [self.expect("name")]
                while self.accept("op", ","):
                    names.append(self.expect("name"))
                exprs = self.exprlist() if self.accept("op", "=") else []
                return ("local", names, exprs, line)
            if w == "function":
                self.pos += 1
                target = ("name", self.expect("name"))
                method = False
                while self.check("op", ".") or self.check("op", ":"):
                    sep = self.peek()[1]
                    self.pos += 1
                    key = self.expect("name")
                    target = ("index", target, ("const", key))
                    if sep == ":":
                        method = True
                        break
                return ("assign", [target], [self.funcbody(method)], line)
            if w == "if":
                self.pos += 1
                clauses = []
                cond = self.expr()
                self.expect("kw", "then")
                clauses.append((cond, self.block()))
                orelse = None
                while True:
                    if self.accept("kw", "elseif"):
                        cond = self.expr()
                        self.expect("kw", "then")
                        clauses.append((cond, self.block()))
                    elif self.accept("kw", "else"):
                        orelse = self.block()
                        self.expect("kw", "end")
                        break
                    else:
                        self.expect("kw", "end")
                        break
                return ("if", clauses, orelse, line)
            if w == "for":
                self.pos += 1
                first = self.expect("name")
                if self.accept("op", "="):
                    start = self.expr()
                    self.expect("op", ",")
                    stop = self.expr()
                    step = self.expr() if self.accept("op", ",") else ("const", 1)
                    self.expect("kw", "do")
                    body = self.block()
                    self.expect("kw", "end")
                    return ("fornum", first, start, stop, step, body, line)
                names = [first]
                while self.accept("op", ","):
                    names.append(self.expect("name"))
                self.expect("kw", "in")
                exprs = self.exprlist()
                self.expect("kw", "do")
                body = self.block()
                self.expect("kw", "end")
                return ("forin", names, exprs, body, line)
            if w == "while":
                self.pos += 1
                cond = self.expr()
                self.expect("kw", "do")
                body = self.block()
                self.expect("kw", "end")
                return ("while", cond, body, line)
            if w == "do":
                self.pos += 1
                body = self.block()
                self.expect("kw", "end")
                return ("do", body, line)
            if w == "break":
                self.pos += 1
                return ("break", line)
        exp = self.suffixedexp()
        if self.check("op", "=") or self.check("op", ","):
            targets = [exp]
            while self.accept("op", ","):
                targets.append(self.suffixedexp())
            self.expect("op", "=")
            return ("assign", targets, self.exprlist(), line)
        if exp[0] not in ("call", "method"):
            raise LuaError(f"{self.name}:{line}: syntax error")
        return ("callstat", exp, line)

    def funcbody(self, method=False):
        self.expect("op", "(")
        params, vararg = (["self"] if method else []), False
        if not self.check("op", ")"):
            while True:
                if self.accept("op", "..."):
                    vararg = True
                    break
                params.append(self.expect("name"))
                if not self.accept("op", ","):
                    break
        self.expect("op", ")")
        body = self.block()
        self.expect("kw", "end")
        return ("function", params, vararg, body)

    def exprlist(self):
        exprs = [self.expr()]
        while self.accept("op", ","):
            exprs.append(self.expr())
        return exprs

    def expr(self, limit=0):
        t = self.peek()
        if (t[0] == "kw" and t[1] == "not") or (t[0] == "op" and t[1] in ("-", "#")):
            self.pos += 1
            left = ("unop", t[1], self.expr(UNARY_PRIORITY))
        else:
            left = self.simpleexp()
        while True:
            t = self.peek()
            op = t[1] if t[0] in ("op", "kw") else None
            if op not in BINARY or BINARY[op][0] <= limit:
                return left
            self.pos += 1
            right = self.expr(BINARY[op][1])
            left = ("binop", op, left, right)

    def simpleexp(self):
        t = self.peek()
        if t[0] == "num" or t[0] == "str":
            self.pos += 1
            return ("const", t[1])
        if t[0] == "kw":
            if t[1] == "nil":
                self.pos += 1
                return ("const", None)
            if t[1] in ("true", "false"):
                self.pos += 1
                return ("const", t[1] == "true")
            if t[1] == "function":
                self.pos += 1
                return self.funcbody()
        if self.accept("op", "..."):
            return ("vararg",)
        if self.check("op", "{"):
            return self.table()
        return self.suffixedexp()

    def primaryexp(self):
        if self.accept("op", "("):
            e = self.expr()
            self.expect("op", ")")
            return ("paren", e)
        return ("name", self.expect("name"))

    def suffixedexp(self):
        e = self.primaryexp()
        while True:
            if self.accept("op", "."):
                e = ("index", e, ("const", self.expect("name")))
            elif self.accept("op", "["):
                k = self.expr()
                self.expect("op", "]")
                e = ("index", e, k)
            elif self.accept("op", ":"):
                name = self.expect("name")
                e = ("method", e, name, self.callargs())
            elif self.check("op", "(") or self.check("op", "{") or self.check("str"):
                e = ("call", e, self.callargs())
            else:
                return e

    def callargs(self):
        if self.check("str"):
            return [("const", self.expect("str"))]
        if self.check("op", "{"):
            return [self.table()]
        self.expect("op", "(")
        args = [] if self.check("op", ")") else self.exprlist()
        self.expect("op", ")")
        return args

    def table(self):
        self.expect("op", "{")
        items = []
        while not self.check("op", "}"):
            if self.accept("op", "["):
                k = self.expr()
                self.expect("op", "]")
                self.expect("op", "=")
                items.append(("keyed", k, self.expr()))
            elif self.check("name") and self.peek(1)[0] == "op" and self.peek(1)[1] == "=":
                k = self.expect("name")
                self.expect("op", "=")
                items.append(("keyed", ("const", k), self.expr()))
            else:
                items.append(("pos", self.expr()))
            if not (self.accept("op", ",") or self.accept("op", ";")):
                break
        self.expect("op", "}")
        return ("table", items)


# ---------------------------------------------------------------- runtime

class Table:
    __slots__ = ("hash",)

    def __init__(self):
        self.hash = {}

    @staticmethod
    def norm(k):
        if isinstance(k, float) and k.is_integer():
            return int(k)
        return k

    def get(self, k):
        return self.hash.get(self.norm(k))

    def set(self, k, v):
        if k is None:
            raise LuaError("table index is nil")
        k = self.norm(k)
        if v is None:
            self.hash.pop(k, None)
        else:
            self.hash[k] = v

    def length(self):
        n = 0
        while (n + 1) in self.hash:
            n += 1
        return n

    def array(self):
        return [self.hash[i] for i in range(1, self.length() + 1)]


class Function:
    def __init__(self, fn, name="?"):
        self.fn, self.name = fn, name

    def __call__(self, *args):
        return self.fn(*args)


class _Break(Exception):
    pass


class _Return(Exception):
    def __init__(self, values):
        self.values = values


class Scope:
    __slots__ = ("vars", "parent")

    def __init__(self, parent=None):
        self.vars, self.parent = {}, parent

    def find(self, name):
        s = self
        while s is not None:
            if name in s.vars:
                return s
            s = s.parent
        return None


def truthy(v):
    return v is not None and v is not False


def tostr(v):
    if v is None:
        return "nil"
    if v is True:
        return "true"
    if v is False:
        return "false"
    if isinstance(v, float) and v.is_integer():
        return str(int(v))
    if isinstance(v, (Table, Function)):
        return f"{type(v).__name__.lower()}: {id(v):#x}"
    return str(v)


def luatype(v):
    if v is None:
        return "nil"
    if isinstance(v, bool):
        return "boolean"
    if isinstance(v, (int, float)):
        return "number"
    if isinstance(v, str):
        return "string"
    if isinstance(v, Table):
        return "table"
    return "function"


def _find(s, pattern, init=1, plain=False):
    init = int(init or 1)
    if init < 0:
        init = max(len(s) + init + 1, 1)
    if not truthy(plain) and re.search(r"[\^$*+?.()\[\]%-]", pattern):
        raise LuaError(f"string.find pattern not supported here: {pattern!r}")
    i = s.find(pattern, init - 1)
    return [None] if i < 0 else [i + 1, i + len(pattern)]


def _sub(s, i=1, j=-1):
    n = len(s)
    i, j = int(i), int(j if j is not None else -1)
    if i < 0:
        i = max(n + i + 1, 1)
    elif i == 0:
        i = 1
    if j < 0:
        j = n + j + 1
    elif j > n:
        j = n
    return s[i - 1:j] if i <= j else ""


STRING_METHODS = {
    "lower": lambda s: [s.lower()],
    "upper": lambda s: [s.upper()],
    "len": lambda s: [len(s)],
    "find": lambda s, p, init=1, plain=False: _find(s, p, init, plain),
    "sub": lambda s, i=1, j=-1: [_sub(s, i, j)],
    "rep": lambda s, k: [s * int(k)],
}


class Interpreter:
    def __init__(self):
        self.globals = Scope()
        self._install_stdlib()

    # -- standard library pieces the data files touch
    def _install_stdlib(self):
        g = self.globals.vars

        def ipairs(t):
            def it(tbl, i):
                v = tbl.get(i + 1)
                return [None] if v is None else [i + 1, v]
            return [Function(it, "ipairs_iter"), t, 0]

        def pairs(t):
            keys = list(t.hash.keys())

            def it(tbl, k):
                idx = 0 if k is None else keys.index(Table.norm(k)) + 1
                while idx < len(keys):
                    nk = keys[idx]
                    if nk in tbl.hash:
                        return [nk, tbl.hash[nk]]
                    idx += 1
                return [None]
            return [Function(it, "next"), t, None]

        def lua_assert(v=None, msg="assertion failed!", *rest):
            if not truthy(v):
                raise LuaError(tostr(msg))
            return [v, msg, *rest]

        def lua_error(msg=None, *_):
            raise LuaError(tostr(msg))

        def tinsert(t, *args):
            arr_len = t.length()
            if len(args) == 1:
                t.set(arr_len + 1, args[0])
            else:
                pos, v = int(args[0]), args[1]
                for i in range(arr_len, pos - 1, -1):
                    t.set(i + 1, t.get(i))
                t.set(pos, v)
            return []

        def tremove(t, pos=None):
            n = t.length()
            if n == 0:
                return [None]
            pos = n if pos is None else int(pos)
            v = t.get(pos)
            for i in range(pos, n):
                t.set(i, t.get(i + 1))
            t.set(n, None)
            return [v]

        def tconcat(t, sep="", i=1, j=None):
            j = t.length() if j is None else int(j)
            return [sep.join(tostr(t.get(k)) for k in range(int(i), j + 1))]

        def tsort(t, comp=None):
            import functools
            arr = t.array()
            if comp is None:
                arr.sort()
            else:
                def cmp(a, b):
                    if truthy(comp(a, b)[0]):
                        return -1
                    if truthy(comp(b, a)[0]):
                        return 1
                    return 0
                arr.sort(key=functools.cmp_to_key(cmp))
            for i, v in enumerate(arr, 1):
                t.set(i, v)
            return []

        table_lib = Table()
        for k, fn in {"insert": tinsert, "remove": tremove, "concat": tconcat, "sort": tsort}.items():
            table_lib.set(k, Function(fn, "table." + k))
        string_lib = Table()
        for k, fn in STRING_METHODS.items():
            string_lib.set(k, Function(fn, "string." + k))

        g.update({
            "ipairs": Function(ipairs, "ipairs"),
            "pairs": Function(pairs, "pairs"),
            "assert": Function(lua_assert, "assert"),
            "error": Function(lua_error, "error"),
            "type": Function(lambda v=None: [luatype(v)], "type"),
            "tostring": Function(lambda v=None: [tostr(v)], "tostring"),
            "select": Function(lambda n, *a: [len(a)] if n == "#" else list(a[int(n) - 1:]), "select"),
            "table": table_lib,
            "string": string_lib,
        })

    def run(self, src, name="?", varargs=()):
        tree = Parser(tokenize(src, name), name).block()
        self.chunk = name
        scope = Scope(self.globals)
        try:
            self.exec_block(tree, scope, list(varargs), name)
        except _Return:
            pass

    # -- statements
    def exec_block(self, stmts, scope, varargs, name):
        for st in stmts:
            self.exec_stmt(st, scope, varargs, name)

    def exec_stmt(self, st, scope, va, name):
        kind = st[0]
        try:
            if kind == "local":
                values = self.eval_list(st[2], scope, va)
                for i, n in enumerate(st[1]):
                    scope.vars[n] = values[i] if i < len(values) else None
            elif kind == "localfunc":
                scope.vars[st[1]] = None
                scope.vars[st[1]] = self.make_function(st[2], scope)
            elif kind == "assign":
                values = self.eval_list(st[2], scope, va)
                for i, target in enumerate(st[1]):
                    v = values[i] if i < len(values) else None
                    if target[0] == "name":
                        s = scope.find(target[1]) or self.globals
                        s.vars[target[1]] = v
                    elif target[0] == "index":
                        obj = self.eval(target[1], scope, va)
                        if not isinstance(obj, Table):
                            raise LuaError(f"attempt to index a {luatype(obj)} value")
                        obj.set(self.eval(target[2], scope, va), v)
                    else:
                        raise LuaError("cannot assign")
            elif kind == "callstat":
                self.eval_multi(st[1], scope, va)
            elif kind == "if":
                for cond, body in st[1]:
                    if truthy(self.eval(cond, scope, va)):
                        self.exec_block(body, Scope(scope), va, name)
                        break
                else:
                    if st[2] is not None:
                        self.exec_block(st[2], Scope(scope), va, name)
            elif kind == "fornum":
                start, stop, step = (self.eval(e, scope, va) for e in st[2:5])
                i = start
                try:
                    while (step > 0 and i <= stop) or (step < 0 and i >= stop):
                        inner = Scope(scope)
                        inner.vars[st[1]] = i
                        self.exec_block(st[5], inner, va, name)
                        i += step
                except _Break:
                    pass
            elif kind == "forin":
                vals = self.eval_list(st[2], scope, va) + [None, None, None]
                f, state, ctl = vals[0], vals[1], vals[2]
                try:
                    while True:
                        res = self.call(f, [state, ctl])
                        if not res or res[0] is None:
                            break
                        ctl = res[0]
                        inner = Scope(scope)
                        for i, n in enumerate(st[1]):
                            inner.vars[n] = res[i] if i < len(res) else None
                        self.exec_block(st[3], inner, va, name)
                except _Break:
                    pass
            elif kind == "while":
                try:
                    while truthy(self.eval(st[1], scope, va)):
                        self.exec_block(st[2], Scope(scope), va, name)
                except _Break:
                    pass
            elif kind == "do":
                self.exec_block(st[1], Scope(scope), va, name)
            elif kind == "break":
                raise _Break()
            elif kind == "return":
                raise _Return(self.eval_list(st[1], scope, va))
            else:
                raise LuaError(f"unknown statement {kind}")
        except LuaError as e:
            line = st[-1] if isinstance(st[-1], int) else "?"
            if not str(e).startswith(name + ":"):
                raise LuaError(f"{name}:{line}: {e}") from None
            raise

    # -- expressions
    def make_function(self, node, scope):
        _, params, has_vararg, body = node
        fname = self.chunk  # errors inside report the file that defined it

        def fn(*args):
            inner = Scope(scope)
            for i, p in enumerate(params):
                inner.vars[p] = args[i] if i < len(args) else None
            extra = list(args[len(params):]) if has_vararg else []
            try:
                self.exec_block(body, inner, extra, fname)
            except _Return as r:
                return r.values
            return []
        return Function(fn, fname)

    def call(self, f, args):
        if not isinstance(f, Function):
            raise LuaError(f"attempt to call a {luatype(f)} value")
        res = f(*args)
        return list(res) if res is not None else []

    def eval_list(self, exprs, scope, va):
        out = []
        for i, e in enumerate(exprs):
            if i == len(exprs) - 1:
                out.extend(self.eval_multi(e, scope, va))
            else:
                out.append(self.eval(e, scope, va))
        return out

    def eval_multi(self, e, scope, va):
        k = e[0]
        if k == "call":
            f = self.eval(e[1], scope, va)
            return self.call(f, self.eval_list(e[2], scope, va))
        if k == "method":
            obj = self.eval(e[1], scope, va)
            args = self.eval_list(e[3], scope, va)
            if isinstance(obj, str):
                if e[2] not in STRING_METHODS:
                    raise LuaError(f"string method {e[2]} not supported")
                return list(STRING_METHODS[e[2]](obj, *args))
            if not isinstance(obj, Table):
                raise LuaError(f"attempt to index a {luatype(obj)} value")
            return self.call(obj.get(e[2]), [obj, *args])
        if k == "vararg":
            return list(va)
        return [self.eval(e, scope, va)]

    def eval(self, e, scope, va):
        k = e[0]
        if k == "const":
            return e[1]
        if k == "name":
            s = scope.find(e[1])
            return s.vars[e[1]] if s else None
        if k == "index":
            obj = self.eval(e[1], scope, va)
            key = self.eval(e[2], scope, va)
            if isinstance(obj, str):
                return None
            if not isinstance(obj, Table):
                raise LuaError(f"attempt to index a {luatype(obj)} value")
            return obj.get(key)
        if k in ("call", "method", "vararg"):
            r = self.eval_multi(e, scope, va)
            return r[0] if r else None
        if k == "paren":
            return self.eval(e[1], scope, va)
        if k == "function":
            return self.make_function(e, scope)
        if k == "table":
            t = Table()
            n = 0
            for idx, item in enumerate(e[1]):
                if item[0] == "keyed":
                    t.set(self.eval(item[1], scope, va), self.eval(item[2], scope, va))
                elif idx == len(e[1]) - 1:
                    for v in self.eval_multi(item[1], scope, va):
                        n += 1
                        t.set(n, v)
                else:
                    n += 1
                    t.set(n, self.eval(item[1], scope, va))
            return t
        if k == "unop":
            v = self.eval(e[2], scope, va)
            if e[1] == "not":
                return not truthy(v)
            if e[1] == "-":
                return -v
            if isinstance(v, str):
                return len(v)
            return v.length()
        if k == "binop":
            op = e[1]
            if op == "and":
                left = self.eval(e[2], scope, va)
                return self.eval(e[3], scope, va) if truthy(left) else left
            if op == "or":
                left = self.eval(e[2], scope, va)
                return left if truthy(left) else self.eval(e[3], scope, va)
            a, b = self.eval(e[2], scope, va), self.eval(e[3], scope, va)
            if op == "..":
                for v in (a, b):
                    if not isinstance(v, (str, int, float)) or isinstance(v, bool):
                        raise LuaError(f"attempt to concatenate a {luatype(v)} value")
                return tostr(a) + tostr(b)
            if op == "==":
                return a is b if isinstance(a, (Table, Function)) else (luatype(a) == luatype(b) and a == b)
            if op == "~=":
                return not (a is b if isinstance(a, (Table, Function)) else (luatype(a) == luatype(b) and a == b))
            ops = {"<": lambda: a < b, ">": lambda: a > b, "<=": lambda: a <= b, ">=": lambda: a >= b,
                   "+": lambda: a + b, "-": lambda: a - b, "*": lambda: a * b, "/": lambda: a / b,
                   "%": lambda: a % b, "^": lambda: a ** b}
            try:
                return ops[op]()
            except TypeError:
                raise LuaError(f"bad operands for {op}: {luatype(a)}, {luatype(b)}") from None
        raise LuaError(f"unknown expression {k}")


def to_python(v, _seen=None):
    """Convert a Lua value to plain Python data for comparison."""
    if isinstance(v, Table):
        n = v.length()
        if n == len(v.hash):
            return [to_python(x) for x in v.array()]
        return {tostr(k): to_python(x) for k, x in sorted(v.hash.items(), key=lambda kv: tostr(kv[0]))}
    if isinstance(v, Function):
        return "<function>"
    return v
