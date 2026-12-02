import base64
from datetime import datetime
import hashlib
import json
from pathlib import Path
import re
import shutil
import subprocess
import sys
from tempfile import TemporaryDirectory
from urllib.parse import urlsplit
from urllib.request import urlopen
from zipfile import BadZipFile, ZipFile


RESOURCE_PAGE = "https://developer.huawei.com/consumer/cn/design/resource/"
CDN_HOST = "alliance-communityfile-drcn.dbankcdn.com"
ARCHIVE_ROOT = "HarmonyOS Sans"
LICENSE_SHA256 = "7d7acf8e3ac928ae7f34aaa9f8e348dd0476dbb52caaa058e402894d4f6efe73"
FONTS = {
    "HarmonyOS_Sans.ttf": ("HarmonyOS Sans", "0"),
    "HarmonyOS_Sans_Italic.ttf": ("HarmonyOS Sans", "100"),
    "HarmonyOS_Sans_SC.ttf": ("HarmonyOS Sans SC", "0"),
    "HarmonyOS_Sans_TC.ttf": ("HarmonyOS Sans TC", "0"),
    "HarmonyOS_Sans_Naskh_Arabic.ttf": ("HarmonyOS Sans Naskh Arabic", "0"),
}


def font_cards(node):
    if isinstance(node, dict):
        title = node.get("cardTitle")
        if isinstance(title, dict) and title.get("value") == "HarmonyOS Sans 字体":
            yield node
        for value in node.values():
            yield from font_cards(value)
    elif isinstance(node, list):
        for value in node:
            yield from font_cards(value)


def discover_archive(page):
    # The design resource page renders its cards from embedded Base64 JSON.
    found_json = False
    urls = set()
    for match in re.finditer(r"""atob\((['"])([A-Za-z0-9+/=]+)\1\)""", page):
        try:
            data = json.loads(base64.b64decode(match[2], validate=True).decode("utf-8"))
        except ValueError:
            continue
        found_json = True
        for card in font_cards(data):
            for item in card["Download"]["rawValue"]:
                urls.add(item["Link"]["href"])
    if not found_json:
        raise ValueError("Huawei design resource page has no embedded card data")
    if len(urls) != 1:
        raise ValueError(f"Expected one HarmonyOS Sans source attachment, found {len(urls)}")

    url = urls.pop()
    parts = urlsplit(url)
    # The CDN can return an empty response when these colons are percent-encoded.
    path = re.sub(r"%3a", ":", parts.path, flags=re.IGNORECASE)
    attachment = re.fullmatch(
        r"/FileServer/getFile/cmtyManage/[0-9/]+\.(\d{14})\.[0-9A-Za-z:_-]+\.zip", path
    )
    if (parts.scheme, parts.netloc) != ("https", CDN_HOST) or not attachment:
        raise ValueError(f"Unexpected Huawei source attachment URL: {url}")
    if parts.fragment or not re.fullmatch(r"[0-9A-Za-z_=&%+.~-]*", parts.query):
        raise ValueError(f"Unexpected Huawei source attachment query: {url}")

    date = datetime.strptime(attachment[1], "%Y%m%d%H%M%S").date().isoformat()
    return parts._replace(path=path).geturl(), f"0-unstable-{date}"


def validate_archive(path):
    with ZipFile(path) as archive, TemporaryDirectory() as scratch:
        if bad_member := archive.testzip():
            raise ValueError(f"ZIP CRC check failed: {bad_member}")
        license_bytes = archive.read(f"{ARCHIVE_ROOT}/LICENSE-update.txt")
        if hashlib.sha256(license_bytes).hexdigest() != LICENSE_SHA256:
            raise ValueError("Huawei font license changed and needs review")

        for filename, (family, slant) in FONTS.items():
            member = f"{ARCHIVE_ROOT}/{filename}"
            if archive.namelist().count(member) != 1:
                raise ValueError(f"Expected exactly one ZIP member named {member}")
            font = Path(scratch) / filename
            font.write_bytes(archive.read(member))
            scan = subprocess.run(
                ["fc-scan", "--format", "%{family[0]}\t%{variable}\t%{slant}\n", font],
                capture_output=True,
                text=True,
            )
            if scan.returncode or f"{family}\tTrue\t{slant}" not in scan.stdout.splitlines():
                raise ValueError(f"Invalid or unexpected variable font: {filename}")


def update(package):
    source = package.read_text(encoding="utf-8")
    with urlopen(RESOURCE_PAGE, timeout=30) as response:
        url, version = discover_archive(response.read().decode("utf-8"))
    print(f"Huawei attachment {version}: {url}", file=sys.stderr)

    with TemporaryDirectory() as scratch:
        archive = Path(scratch) / "HarmonyOS Sans.zip"
        with urlopen(url, timeout=30) as response, archive.open("wb") as output:
            shutil.copyfileobj(response, output)
        with archive.open("rb") as downloaded:
            digest = hashlib.file_digest(downloaded, "sha256").digest()
        sri = "sha256-" + base64.b64encode(digest).decode("ascii")

        candidate = source
        for name, value in {"version": version, "url": url, "hash": sri}.items():
            pattern = rf'^(\s*{name}\s*=\s*)"[^"\n]+";'
            candidate, count = re.subn(
                pattern, lambda match: f'{match[1]}"{value}";', candidate, flags=re.MULTILINE
            )
            if count != 1:
                raise ValueError(f"Expected exactly one {name} field in {package}")
        if candidate == source:
            print(f"HarmonyOS Sans archive unchanged ({sri})", file=sys.stderr)
            return

        validate_archive(archive)

    with TemporaryDirectory(dir=package.parent) as scratch:
        replacement = Path(scratch) / package.name
        replacement.write_text(candidate, encoding="utf-8")
        replacement.chmod(package.stat().st_mode)
        replacement.replace(package)
    print(f"HarmonyOS Sans archive validated ({sri})", file=sys.stderr)


if __name__ == "__main__":
    try:
        update(Path("packages/harmonyos-sans.nix"))
    except (BadZipFile, KeyError, OSError, TypeError, ValueError) as error:
        sys.exit(f"HarmonyOS Sans update failed: {error}")
