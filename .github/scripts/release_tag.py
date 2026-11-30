#!/usr/bin/env python3
"""Prints the release tag of the package in pubspec.yaml, or checks a given tag against it.

The tag is the pubspec.yaml version for countly_flutter, and the version with "-np" for
countly_flutter_np. These are the tag patterns pub.dev allows automated publishing from.
The first CHANGELOG.md section must have the same name, as it becomes the GitHub release notes.

Usage: release_tag.py          prints the tag
       release_tag.py <tag>    fails unless <tag> is the tag
"""
import re
import sys

SUFFIXES = {"countly_flutter": "", "countly_flutter_np": "-np"}


def field(text, key):
    """Returns the value of the top level `key:` line of pubspec.yaml."""
    match = re.search(r"^%s:\s*(\S+)" % key, text, re.MULTILINE)
    if not match:
        sys.exit("::error file=pubspec.yaml::pubspec.yaml has no top level %s" % key)
    return match.group(1)


def main(args):
    """Prints the tag, or exits non-zero when the package, the CHANGELOG or the given tag disagree."""
    with open("pubspec.yaml", encoding="utf-8") as handle:
        pubspec = handle.read()
    name = field(pubspec, "name")
    if name not in SUFFIXES:
        sys.exit("::error file=pubspec.yaml::%s is not a package this repository releases" % name)
    tag = field(pubspec, "version") + SUFFIXES[name]

    with open("CHANGELOG.md", encoding="utf-8") as handle:
        heading = next((line.rstrip() for line in handle if line.startswith("## ")), "")
    if heading != "## " + tag:
        sys.exit('::error file=CHANGELOG.md::the first section is "%s", not "## %s"' % (heading, tag))

    if args and args[0] != tag:
        sys.exit("::error::the tag %s does not match %s, which is released with the tag %s" % (args[0], name, tag))
    print(tag)


if __name__ == "__main__":
    main(sys.argv[1:])
