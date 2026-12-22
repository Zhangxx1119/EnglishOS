"""Restore the original Qoder ZIP and run the offline checks in a fresh directory."""
from pathlib import Path
import hashlib
import shutil
import subprocess
import sys
import tempfile
import zipfile

HERE = Path(__file__).resolve().parent
NAME = "EnglishOS-5000-Qoder"
DIGEST = "44856bd413330d37af0ba78501afd46a935b959abe7dcd5ea523e5e2710d45a9"


def prepare(tmp):
    archive = tmp / (NAME + ".zip")
    digest = hashlib.sha256()
    with archive.open("xb") as out:
        for i in range(1, 13):
            part = HERE / f"{NAME}.zip.{i:03d}"
            data = part.read_bytes()
            digest.update(data)
            out.write(data)
    if digest.hexdigest() != DIGEST:
        raise ValueError("ZIP 摘要不匹配，请检查 12 个分卷。")
    with zipfile.ZipFile(archive) as package:
        package.extractall(tmp)
    root = tmp / NAME
    if (root / "data/headwords.csv").read_bytes() != (HERE / "EnglishOS-5000.csv").read_bytes():
        raise ValueError("仓库 CSV 与原包不一致，请检查文件及换行符。")
    subprocess.run([sys.executable, "-B", str(root / "tools/verify.py"),
                    "--stage", str(tmp / "trial.sqlite")], stdout=sys.stderr, check=True)
    return root


if __name__ == "__main__":
    work = Path(tempfile.mkdtemp(prefix="englishos-5000-"))
    try:
        result = prepare(work)
    except BaseException:
        shutil.rmtree(work, ignore_errors=True)
        raise
    print(result)
