import nbformat as nbf, json, textwrap
nb = nbf.v4.new_notebook()
nb.metadata["kernelspec"] = {"display_name": "Python 3 (ipykernel)", "language": "python", "name": "python3"}
C = []
md = lambda s: C.append(nbf.v4.new_markdown_cell(textwrap.dedent(s).strip("\n")))
code = lambda s: C.append(nbf.v4.new_code_cell(textwrap.dedent(s).strip("\n")))

md('''
# Everforest Dark Medium
## Heading two, orange
### Heading three, yellow
#### Heading four, green
##### Heading five, blue
###### Heading six, purple

A paragraph with **bold text**, *italic text*, ***both***, ~~strikethrough~~, `inline code`, a [hyperlink](https://jupyter.org) and a <mark>highlighted phrase</mark>. Press <kbd>Shift</kbd> + <kbd>Enter</kbd> to run a cell. Water is H<sub>2</sub>O and E = mc<sup>2</sup>.

> A blockquote sits on a soft blue rule.
> It can span several lines and contain `code`.

- Unordered item one
  - Nested item
    - Deeply nested item
- Unordered item two

1. Ordered item
2. Another ordered item
   1. Nested ordered

- [x] A finished task
- [ ] A pending task

| Role | Hex | Used for |
|---|---|---|
| Background | `#2D353B` | Base surface |
| Foreground | `#D3C6AA` | Text |
| Green | `#A7C080` | Strings, success |

---

Inline math $e^{i\\pi} + 1 = 0$ and display math:

$$\\int_{-\\infty}^{\\infty} e^{-x^2}\\,dx = \\sqrt{\\pi}$$

```python
def greet(name: str) -> str:
    return f"hello, {name}"
```

<details><summary>A details block</summary>Hidden content that expands.</details>
''')

code('''
import math, os
from dataclasses import dataclass

@dataclass
class Point:
    """A point in 2D space."""
    x: float = 0.0
    y: float = 0.0

    def norm(self) -> float:
        return math.hypot(self.x, self.y)  # comment

def fib(n: int) -> list[int]:
    a, b, out = 0, 1, []
    while a < n:
        out.append(a); a, b = b, a + b
    return out

print(fib(100), Point(3, 4).norm(), f"{os.getcwd()!r}", 0xFF, 1e-3, None, True)
''')

code('''
import sys
print("stdout line: the quick brown fox jumps over the lazy dog 0123456789")
print("\\x1b[31mred\\x1b[0m \\x1b[32mgreen\\x1b[0m \\x1b[33myellow\\x1b[0m \\x1b[34mblue\\x1b[0m \\x1b[35mmagenta\\x1b[0m \\x1b[36mcyan\\x1b[0m \\x1b[1mbold\\x1b[0m \\x1b[4munderline\\x1b[0m")
print("\\x1b[41m bg red \\x1b[42m bg green \\x1b[43m bg yellow \\x1b[44m bg blue \\x1b[45m bg magenta \\x1b[46m bg cyan \\x1b[0m")
print("stderr follows", file=sys.stderr)
print("Nerd icons:    󰊢   ")
''')

code('''
import pandas as pd, numpy as np
rng = np.random.default_rng(7)
df = pd.DataFrame({
    "name": ["alder", "birch", "cedar", "dogwood", "elm", "fir", "ginkgo", "hazel"],
    "height_m": rng.uniform(4, 40, 8).round(1),
    "age_y": rng.integers(5, 300, 8),
    "leaf": rng.choice(["needle", "broad", "scale"], 8),
    "healthy": rng.choice([True, False], 8),
})
df
''')

code('''
import matplotlib.pyplot as plt
x = np.linspace(0, 4 * np.pi, 300)
fig, ax = plt.subplots(figsize=(7, 3))
ax.plot(x, np.sin(x), label="sin"); ax.plot(x, np.cos(x), label="cos")
ax.set_title("A default matplotlib figure"); ax.legend(); ax.grid(alpha=.3)
plt.show()
''')

code('''
import ipywidgets as w
from IPython.display import display, HTML, JSON, Markdown, Latex
s = w.IntSlider(value=42, description="slider")
d = w.Dropdown(options=["alder", "birch", "cedar"], description="tree")
b = w.Button(description="Click me", button_style="success")
t = w.Text(value="editable text", description="text")
p = w.FloatProgress(value=65, min=0, max=100, description="load")
c = w.Checkbox(value=True, description="checkbox")
display(w.VBox([s, d, t, c, p, b]))
display(Markdown("**Markdown output** with `code`"))
display(JSON({"palette": {"bg": "#2D353B", "fg": "#D3C6AA"}, "list": [1, 2, 3]}))
display(HTML("<p style='color:#E69875'>HTML output paragraph with <b>bold</b></p>"))
display(Latex(r"$\\\\alpha + \\\\beta = \\\\gamma$"))
''')

code('''
def divide(a, b):
    return a / b

def run():
    return divide(1, 0)

run()
''')

code('''
for i in range(60):
    print(f"line {i:02d}: scrolling output keeps its own max-height ----------------------------------------")
''')

C.append(nbf.v4.new_raw_cell("This is a raw cell. It is not executed or rendered."))
md('''
### Last cell

Selected / unselected / active cells, collapsers, prompts and the toolbar are all visible in this notebook.
''')
nb.cells = C
import os; os.makedirs("fixtures", exist_ok=True); nbf.write(nb, "fixtures/demo.ipynb")

open("fixtures/sample.py","w").write('''"""Module docstring."""
from __future__ import annotations
import asyncio, json, re
from pathlib import Path

CONSTANT = 3.14159
PATTERN = re.compile(r"^(?P<key>\\\\w+)=(?P<value>.*)$")

class Config(dict):
    @classmethod
    def load(cls, path: str | Path) -> "Config":
        with open(path) as fh:           # open a file
            return cls(json.load(fh))

async def main(*args, **kwargs):
    await asyncio.sleep(0.1)
    items = [x ** 2 for x in range(10) if x % 2 == 0]
    return {"items": items, "ok": not False and None is None}

if __name__ == "__main__":
    asyncio.run(main())
''')
open("fixtures/notes.md","w").write("# Notes\n\nSome **markdown** with `code`, a [link](https://example.com)\n\n- one\n- two\n\n```rust\nfn main() { println!(\"hi\"); }\n```\n")
open("fixtures/data.csv","w").write("name,height,age\nalder,12.5,40\nbirch,20.1,80\ncedar,35.0,250\n")
json.dump({"palette":{"bg":"#2D353B","fg":"#D3C6AA"},"n":3,"ok":True,"tags":["a","b"]}, open("fixtures/config.json","w"), indent=2)
open("fixtures/main.rs","w").write('fn main() { println!("hello"); }\n')
open("fixtures/script.sh","w").write('#!/usr/bin/env bash\nset -euo pipefail\necho "hello $USER" # comment\n')
