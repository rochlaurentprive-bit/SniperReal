"""Small local fixtures for the exported resource and desktop pack checks."""
from io import BytesIO
from unittest import TestCase, main
from zipfile import ZipFile

from check_apk import compare_pack, resource_links


def zipped(entries, prefix=""):
    result = BytesIO()
    with ZipFile(result, "w") as archive:
        for path, data in entries.items():
            archive.writestr(prefix + path, data)
    result.seek(0)
    return result


class Assets(TestCase):
    def setUp(self):
        self.files = {
            "main.gd.remap": '[remap]\npath="res://main.gdc"\n',
            "main.gdc": b"script",
            "image.png.import": ('[remap]\npath.etc2="res://.godot/imported/a.ctex"\n'
                                 '[deps]\nsource_file="res://image.png"'),
            ".godot/imported/a.ctex": b"texture",
        }

    def check(self, files, pack=None):
        with ZipFile(zipped(files, "assets/")) as apk:
            names, count = resource_links(apk, set(apk.namelist()))
            if pack is not None:
                compare_pack(apk, names, zipped(pack))
            return count

    def test_complete(self):
        self.assertEqual(self.check(self.files, self.files), 2)

    def test_bad_target(self):
        for target in ["missing.gdc", "image.png.import", "main.gd.remap", ".godot/imported/a.ctex"]:
            with self.subTest(target=target), self.assertRaises(SystemExit):
                self.check(dict(self.files, **{"main.gd.remap": f'[remap]\npath="res://{target}"'}))

    def test_incomplete(self):
        for path in self.files:
            with self.subTest(path=path), self.assertRaises(SystemExit):
                self.check({k: v for k, v in self.files.items() if k != path})

    def test_unsafe_or_empty(self):
        for path in ("../host", "/absolute", "path//file", "main.gdc"):
            with self.subTest(path=path), self.assertRaises(SystemExit):
                self.check({**self.files, path: b""})

    def test_modified_pack(self):
        for pack in ({**self.files, "extra": b"1"}, {**self.files, "main.gdc": b"other"}, {}):
            with self.assertRaises(SystemExit):
                self.check(self.files, pack)


if __name__ == "__main__":
    main()
