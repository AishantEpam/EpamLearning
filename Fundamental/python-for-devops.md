# 🐍 Python for DevOps — Study Notes

---

## Day 1 — Python Basics

### Introduction

Python is a **high-level, interpreted, general-purpose** programming language emphasizing code readability via significant indentation. It is **dynamically-typed**, **garbage-collected**, and supports **procedural, object-oriented, and functional** paradigms.

```python
print("Hello, DevOps!")   # interpreted, no compilation step
x = 10                    # dynamically typed — no type declaration needed
```

---

### Virtual Environments

**pyenv** — manage multiple Python versions on the same machine:
```bash
pyenv install 3.12.0
pyenv global 3.12.0
pyenv local 3.11.0       # per-project version
```

**venv** — isolate project dependencies:
```bash
python -m venv .venv
source .venv/bin/activate       # Linux/macOS
.venv\Scripts\activate          # Windows
deactivate
```

---

### pip

```bash
pip install requests
pip install -r requirements.txt
pip freeze > requirements.txt
pip list
pip uninstall requests
```

---

### Scripts, Operators & Conditions

```python
# Operators
x = 10 + 3    # arithmetic: + - * / // % **
x == 10       # comparison: == != > < >= <=
x > 5 and x < 20   # logical: and, or, not

# Conditions
if x > 10:
    print("big")
elif x == 10:
    print("ten")
else:
    print("small")

# Input
name = input("Enter name: ")
```

---

## Day 2 — Data Structures & Functions

### Loops

```python
# for
for i in range(5):
    print(i)

# while with else (else runs if loop completes without break)
i = 0
while i < 3:
    i += 1
else:
    print("done")

# for with else
for i in [1, 2, 3]:
    if i == 99:
        break
else:
    print("no break occurred")
```

---

### Strings & f-strings

```python
s = "hello devops"
s.find("dev")        # returns index 6
s.count("o")         # returns 2
s.upper()
s.replace("hello", "hi")

name = "Docker"
version = 24
print(f"Using {name} version {version:.1f}")   # f-string formatting
```

---

### Lists, Tuples, Sets, Dictionaries

```python
# List — ordered, mutable
lst = [1, 2, 3]
lst.append(4); lst.pop(); lst.sort(); lst.reverse()
lst[1:3]             # slicing

# Tuple — ordered, immutable
t = (1, 2, 3)
t[0]                 # access only

# Set — unordered, unique elements
s = {1, 2, 3, 2}    # {1, 2, 3}
s.add(4); s.discard(1)
s1 & s2; s1 | s2; s1 - s2   # intersection, union, difference

# Dictionary — key-value pairs
d = {"host": "localhost", "port": 5432}
d["port"]            # 5432
d.get("user", "admin")
d.keys(); d.values(); d.items()
d.update({"port": 3306})
```

---

### Functions

```python
def deploy(service, env="prod", *args, **kwargs):
    print(f"Deploying {service} to {env}")
    print(args, kwargs)

deploy("nginx", "staging", "extra", region="us-east-1")

# Return multiple values
def get_status():
    return 200, "OK"

code, msg = get_status()
```

---

## Day 3 — Scopes, OOP & Modules

### Scopes & LEGB Rule

**LEGB** — the order Python resolves names:
1. **L**ocal — inside the current function
2. **E**nclosing — enclosing function scopes (closures)
3. **G**lobal — module-level
4. **B**uilt-in — Python built-ins (`len`, `print`, etc.)

```python
x = "global"

def outer():
    x = "enclosing"
    def inner():
        x = "local"
        print(x)         # "local"
    inner()

global_var = 0
def increment():
    global global_var    # declare to modify global
    global_var += 1
```

---

### Lambda & Anonymous Functions

```python
square = lambda x: x ** 2
square(5)    # 25

# Common with map, filter, sorted
nums = [3, 1, 4, 1, 5]
sorted_nums = sorted(nums, key=lambda x: -x)
evens = list(filter(lambda x: x % 2 == 0, nums))
doubled = list(map(lambda x: x * 2, nums))
```

---

### Classes & Objects

An **object** is an instance of a class. Memory is allocated only when an object is created.

```python
class Server:
    instance_count = 0              # class attribute

    def __init__(self, name, ip):   # constructor
        self.name = name            # instance attributes
        self.ip = ip
        Server.instance_count += 1

    def __repr__(self):             # magic method
        return f"Server({self.name}, {self.ip})"

    def ping(self):
        return f"Pinging {self.ip}"

s1 = Server("web-01", "10.0.0.1")
s1.name = "web-01-updated"          # attribute modification
print(Server.instance_count)        # 1
```

**Inheritance & MRO** — Python uses C3 linearization to determine method resolution order:
```python
class Base: pass
class A(Base): pass
class B(Base): pass
class C(A, B): pass     # MRO: C → A → B → Base
print(C.__mro__)
```

**Common Magic Methods:**

| Method | Triggered by |
|--------|-------------|
| `__init__` | Object creation |
| `__repr__` / `__str__` | `repr()` / `str()` / `print()` |
| `__len__` | `len()` |
| `__eq__` | `==` operator |
| `__enter__` / `__exit__` | `with` statement |

---

### Modules, Packages & File Handling

```python
# Modules
import os
from pathlib import Path
import sys

# File handling
with open("config.txt", "r") as f:    # auto-closes via __exit__
    content = f.read()

with open("output.log", "a") as f:
    f.write("deployment complete\n")

# Packages — directory with __init__.py
# mypackage/
#   __init__.py
#   utils.py
from mypackage import utils
```

---

## Day 4 — Exceptions, Web & HTTP

### Exceptions & Debugging

```python
# Exception handling
try:
    result = 10 / 0
except ZeroDivisionError as e:
    print(f"Error: {e}")
except (TypeError, ValueError) as e:
    print(f"Type/Value error: {e}")
else:
    print("success")        # runs if no exception
finally:
    print("always runs")    # cleanup

# Raise custom exceptions
class DeployError(Exception):
    pass

raise DeployError("Deployment failed: container not healthy")
```

**Logging** (preferred over `print` in production):
```python
import logging
logging.basicConfig(level=logging.DEBUG, format="%(asctime)s %(levelname)s %(message)s")
logging.info("Starting deployment")
logging.error("Failed to connect to DB")
```

**PDB** — Python Debugger:
```bash
python -m pdb script.py
```
```python
import pdb; pdb.set_trace()   # breakpoint in code
breakpoint()                  # Python 3.7+ shorthand
# Commands: n (next), s (step), c (continue), p var (print), q (quit)
```

---

### Jinja2

Template engine used in Ansible, Flask, and config generation:
```python
from jinja2 import Template

t = Template("Hello {{ name }}! Env: {{ env }}")
print(t.render(name="DevOps", env="prod"))

# Template with logic
t = Template("""
{% for host in hosts %}
  server {{ host }}
{% endfor %}
""")
print(t.render(hosts=["web-01", "web-02"]))
```

---

### Python Application Architecture

```
Browser / Client
     │
     ▼
Web Server Layer      (Nginx, Apache — serves static files, terminates SSL)
     │
     ▼
WSGI Server Layer     (Gunicorn, uWSGI — bridges web server ↔ Python app)
     │
     ▼
Web Framework         (Flask, Django — handles routing, logic, responses)
```

---

### Flask, HTTP & Requests

```python
# Flask — minimal web framework
from flask import Flask, request, jsonify

app = Flask(__name__)

@app.route("/health", methods=["GET"])
def health():
    return jsonify({"status": "ok"}), 200

@app.route("/deploy", methods=["POST"])
def deploy():
    data = request.json
    return jsonify({"deployed": data["service"]}), 201

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=True)
```

**requests library** — HTTP client:
```python
import requests

r = requests.get("https://api.github.com/repos/docker/docker")
r.status_code        # 200
r.json()             # parsed JSON

r = requests.post("http://localhost:5000/deploy",
                  json={"service": "nginx"},
                  headers={"Authorization": "Bearer token123"})
```

**urllib** — standard library HTTP:
```python
from urllib.request import urlopen
from urllib.parse import urlencode, urlparse

with urlopen("https://example.com") as response:
    body = response.read().decode()

params = urlencode({"key": "value", "env": "prod"})
```

---

## Day 5 — Testing & Dockerizing

### Testing Pyramid

```
        [ System Tests ]        ← slow, few, end-to-end
      [ Integration Tests ]     ← test component interactions
    [ Component Tests ]         ← test a module in isolation
  [ Unit Tests ]                ← fast, many, test single functions
```

**Maintainability goal:** most tests should be unit tests; fewer slow/expensive system tests.

---

### Unit Testing

```python
# test_deploy.py
import unittest

def add_port(base, offset):
    return base + offset

class TestDeploy(unittest.TestCase):

    def setUp(self):           # runs before each test
        self.base_port = 8000

    def test_port_offset(self):
        self.assertEqual(add_port(self.base_port, 80), 8080)

    def test_negative_offset(self):
        self.assertGreater(add_port(self.base_port, -1), 0)

if __name__ == "__main__":
    unittest.main()
```

```bash
python -m unittest discover -s tests
```

---

### Mocking

```python
from unittest.mock import patch, MagicMock

def get_server_status(ip):
    import requests
    return requests.get(f"http://{ip}/health").status_code

class TestStatus(unittest.TestCase):
    @patch("requests.get")
    def test_get_status(self, mock_get):
        mock_get.return_value = MagicMock(status_code=200)
        result = get_server_status("10.0.0.1")
        self.assertEqual(result, 200)
        mock_get.assert_called_once()
```

---

### nose + coverage, tox

```bash
# nose2 — test runner
pip install nose2 coverage
nose2 --with-coverage

# coverage only
coverage run -m unittest discover
coverage report -m
coverage html                    # generates htmlcov/index.html

# tox — test across multiple Python versions
pip install tox
```

`tox.ini`:
```ini
[tox]
envlist = py310, py311, py312

[testenv]
deps = pytest
       requests
commands = pytest tests/
```

---

### Dockerizing a Python App

`Dockerfile`:
```dockerfile
FROM python:3.12-slim

WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .
EXPOSE 5000

CMD ["gunicorn", "-w", "4", "-b", "0.0.0.0:5000", "app:app"]
```

```bash
docker build -t myapp:1.0 .
docker run -d -p 5000:5000 --name myapp myapp:1.0
```

`.dockerignore`:
```
.venv
__pycache__
*.pyc
.git
tests/
```

---

## Day 6 — File System Operations

### Directory & File Operations with `os` and `pathlib`

```python
import os
from pathlib import Path

# Directory listing
os.listdir(".")                  # list names
list(Path(".").iterdir())        # Path objects
list(Path(".").glob("*.py"))     # filtered listing

# Filename pattern matching
import glob
glob.glob("/etc/**/*.conf", recursive=True)
Path(".").rglob("*.log")         # recursive glob

# Making directories
os.mkdir("newdir")               # single level
os.makedirs("a/b/c", exist_ok=True)   # nested, no error if exists
Path("x/y/z").mkdir(parents=True, exist_ok=True)

# Traversing directories
for root, dirs, files in os.walk("/var/log"):
    for f in files:
        print(os.path.join(root, f))

# Temporary directories
import tempfile
with tempfile.TemporaryDirectory() as tmpdir:
    print(tmpdir)       # auto-deleted on exit
tmp = tempfile.mkdtemp()    # manual cleanup

# Deleting
os.remove("file.txt")              # single file
os.rmdir("emptydir")               # empty dir only
import shutil
shutil.rmtree("dir_with_contents") # recursive delete

# Copying and Moving
shutil.copy("src.txt", "dst.txt")          # copy file
shutil.copy2("src.txt", "dst.txt")         # copy with metadata
shutil.copytree("srcdir", "dstdir")        # copy entire directory tree

# Moving and Renaming
shutil.move("old.txt", "new.txt")          # move or rename
os.rename("old.txt", "new.txt")            # rename (same filesystem)
Path("old.txt").rename("new.txt")          # pathlib style

# Archiving
shutil.make_archive("backup", "zip", "/var/log")    # create zip
shutil.make_archive("backup", "gztar", "/var/log")  # create .tar.gz
shutil.unpack_archive("backup.zip", "restore/")     # extract

import tarfile
with tarfile.open("archive.tar.gz", "w:gz") as tar:
    tar.add("mydir")

with tarfile.open("archive.tar.gz", "r:gz") as tar:
    tar.extractall("output/")
```

---

*Python for DevOps · Days 1–6 · Quick Reference*
