"""
Richer notebook output for the Everforest theme  (IPython startup file).

Install once (runs in every kernel, costs nothing until numpy/pandas/torch are used):
    mkdir -p ~/.ipython/profile_default/startup
    cp 00-nthx-display.py ~/.ipython/profile_default/startup/

What it does
  * numpy arrays  : vector -> 1-row table, matrix -> table, 3-D+ "tensor" -> stacked 2-D slices, all with a shape/dtype caption
  * torch tensors : same as arrays + device / requires_grad (registered lazily, torch is never imported by us)
  * dict          : key | value | type table, nested dicts rendered as nested tables
  * pandas Series : rendered as a one-column table with a name/dtype/length caption
  * numpy/pandas print options (precision, no scientific noise, wider lines)

Styling uses CSS classes (nthx-cap, nthx-dict), not inline styles, because JupyterLab strips inline
styles from untrusted notebooks; the Nthx theme styles the classes, other themes just show plain tables.

Only the *last expression* of a cell and display(x) use these rich views. print(x) always prints plain text.
The plain-text repr is untouched, so exported/diffed notebooks still work.
"""
import html as _html
import sys as _sys

try:
    _ip = get_ipython()  # noqa: F821  (defined by IPython)
except NameError:
    _ip = None

MAX_SLICES = 6        # 3-D+ arrays: how many 2-D slices to draw
MAX_DICT_ROWS = 60
MAX_DEPTH = 3         # nested dict depth
_CAP = '<div class="nthx-cap">{}</div>'


def _cap(text):
    return _CAP.format(_html.escape(text))


# ----------------------------------------------------------------------------- arrays / tensors
def _slices(a, prefix, budget):
    """Yield (label, 2-D-or-1-D array) for an n-D array, depth-first, at most `budget[0]` of them."""
    if a.ndim <= 2:
        budget[0] -= 1
        yield prefix, a
        return
    for i in range(a.shape[0]):
        if budget[0] <= 0:
            return
        yield from _slices(a[i], prefix + [str(i)], budget)


def _array_html(a, caption):
    import numpy as np
    import pandas as pd
    if a.dtype.names:                       # structured arrays: let the default repr handle them
        return None
    if a.ndim == 0:
        return _cap(caption) + f"<pre>{_html.escape(repr(a.item()))}</pre>"
    if a.size == 0:
        return _cap(caption + " (empty)")
    parts = [_cap(caption)]
    budget = [MAX_SLICES]
    shown = 0
    for prefix, sl in _slices(a, [], budget):
        shown += 1
        df = pd.DataFrame(sl.reshape(1, -1) if sl.ndim == 1 else sl)
        if sl.ndim == 1:
            df.index = [""]
        if prefix:
            parts.append(_cap("[" + ", ".join(prefix) + ", " + ", ".join(":" * (a.ndim - len(prefix))).replace(", ", ", ") + "]"))
        h = df._repr_html_()
        if h is None:
            return None
        parts.append(h)
    if a.ndim > 2:
        total = int(np.prod(a.shape[:-2]))
        if total > shown:
            parts.append(_cap(f"… {total - shown} more {a.shape[-2]}×{a.shape[-1]} slices"))
    return "".join(parts)


def _ndarray(a):
    return _array_html(a, f"ndarray  shape={a.shape}  dtype={a.dtype}")


def _tensor(t):
    try:
        x = t.detach().cpu()
        try:
            a = x.numpy()
        except Exception:
            a = x.float().numpy()          # bfloat16 etc.
    except Exception:
        return None
    flags = " requires_grad" if getattr(t, "requires_grad", False) else ""
    return _array_html(a, f"Tensor  shape={tuple(t.shape)}  dtype={t.dtype}  device={t.device}{flags}")


# ----------------------------------------------------------------------------- dict
def _short(v, n=110):
    s = repr(v)
    return s if len(s) <= n else s[: n - 1] + "…"


def _dict_html(d, depth=0):
    rows = []
    for i, (k, v) in enumerate(d.items()):
        if i >= MAX_DICT_ROWS:
            rows.append(f'<tr><td colspan="3">… {len(d) - MAX_DICT_ROWS} more keys</td></tr>')
            break
        if isinstance(v, dict) and v and depth + 1 < MAX_DEPTH:
            cell = _dict_html(v, depth + 1)
        elif hasattr(v, "shape") and hasattr(v, "dtype"):
            cell = _html.escape(f"{type(v).__name__} shape={tuple(v.shape)} dtype={v.dtype}")
        else:
            cell = _html.escape(_short(v))
        rows.append(f'<tr><th>{_html.escape(str(k))}</th><td>{cell}</td><td class="nthx-type">{type(v).__name__}</td></tr>')
    return ('<table class="dataframe nthx-dict"><thead><tr><th>key</th><th>value</th><th>type</th></tr></thead>'
            "<tbody>" + "".join(rows) + "</tbody></table>")


def _dict(d):
    if not d:
        return None
    return _cap(f"{type(d).__name__}  {len(d)} keys") + _dict_html(d)


# ----------------------------------------------------------------------------- pandas Series
def _series(s):
    name = "" if s.name is None else f"name={s.name!r}  "
    h = s.to_frame()._repr_html_()
    return None if h is None else _cap(f"Series  {name}length={len(s)}  dtype={s.dtype}") + h


# ----------------------------------------------------------------------------- print options (lazy)
_configured = set()


def _late_config(*_):
    if "numpy" in _sys.modules and "numpy" not in _configured:
        _configured.add("numpy")
        _sys.modules["numpy"].set_printoptions(precision=4, suppress=True, linewidth=110, threshold=200)
    if "pandas" in _sys.modules and "pandas" not in _configured:
        _configured.add("pandas")
        o = _sys.modules["pandas"].options.display
        o.max_rows, o.max_columns, o.precision = 40, 30, 4


if _ip is not None:
    _html_fmt = _ip.display_formatter.formatters["text/html"]
    _html_fmt.for_type_by_name("numpy", "ndarray", _ndarray)
    _html_fmt.for_type_by_name("torch", "Tensor", _tensor)
    _html_fmt.for_type_by_name("pandas.core.series", "Series", _series)   # pandas < 3
    _html_fmt.for_type_by_name("pandas", "Series", _series)               # pandas >= 3
    _html_fmt.for_type(dict, _dict)
    _ip.events.register("post_run_cell", _late_config)
