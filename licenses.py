"""Include upstream notices and dependency license texts in the embedded assets."""
import hashlib
import json
import sys
from pathlib import Path

packages = json.loads(Path(sys.argv[1]).read_text())["packages"]
index = {}
with Path("assets/licenses.md").open("w", encoding="utf-8") as output:
    for path in ["LICENSE-GPL", "LICENSE-APACHE", "assets/themes/LICENSES", "assets/icons/LICENSES"]:
        output.write(f"## {path}\n\n" + Path(path).read_text() + "\n\n")
    for package in packages:
        name = package["name"]
        base = Path(package["manifest_path"]).parent
        if name == "ratex-katex-fonts":
            for file in ["LICENSE", "THIRD_PARTY_NOTICES.txt", "licenses/KaTeX-fonts-NOTICE.txt", "licenses/SIL-OFL-1.1.txt"]:
                output.write(f"## RaTeX / {file}\n\n" + (base.parents[1] / file).read_text() + "\n\n")
        if not package["source"]:
            continue
        files = [x for pattern in ("LICENSE*", "LICENCE*", "COPYING*", "NOTICE*", "UNLICENSE*")
                 for x in sorted(base.glob(pattern)) if x.is_file()]
        if package["license_file"]:
            files.append(Path(package["license_file"]))
        if not files:
            output.write(f"- {name} {package['version']} · {package['license']}\n")
        for file in set(files):
            if file.is_file():
                data = file.read_text(errors="replace")
                index.setdefault(hashlib.sha256(data.encode()).digest(), (data, set()))[1].add(name)
    for data, names in sorted(index.values(), key=lambda item: sorted(item[1])):
        output.write("\n\n## " + ", ".join(sorted(names)) + "\n\n" + data + "\n")
